import Foundation

/// 단계를 실행하는 주체. 실행 순서도 이 순서다.
public enum StepRunner: Sendable, Hashable { case trustSettings, rootScript, userScript }

public enum RemovalStep: Sendable, Hashable {
    case bootout(target: String)                       // "system/<label>" | "gui/<uid>/<label>"
    case killProcess(pid: Int32, executablePath: String)
    case deletePath(String)
    case removeTrust(der: Data, admin: Bool)           // 스크립트가 아니라 앱 프로세스에서 Security API로 실행한다(Task 8).
    case deleteCertificate(sha1: String, keychainPath: String)
    case forgetReceipt(String)
    case removeFirewallApp(String)                     // macOS 방화벽 앱 예외 제거(정확한 앱 경로)
    case setProxyBypass(service: String, entries: [String])   // 네트워크 서비스의 프록시 예외 목록 전체를 다시 쓴다

    public var runner: StepRunner {
        switch self {
        case .removeTrust:
            return .trustSettings
        case .deleteCertificate(_, let keychainPath) where keychainPath != KeychainLocation.system.path:
            return .userScript
        default:
            return .rootScript
        }
    }
}

public struct PlannedStep: Sendable, Hashable {
    public let index: Int
    public let programID: String
    public let item: FoundItem
    public let step: RemovalStep
    public init(index: Int, programID: String, item: FoundItem, step: RemovalStep) {
        self.index = index; self.programID = programID; self.item = item; self.step = step
    }
}

/// 검사 결과를 제거 단계로 바꾼다. 결과와 항목의 순서를 그대로 따르고, index는 전체에 걸쳐 0부터 매긴다.
/// 프록시 예외만은 네트워크 서비스마다 한 단계로 모아 맨 끝에 둔다. 서비스(데몬)를 내리기 전에 쓰면 다시 넣을 수 있다.
public struct RemovalPlanner: Sendable {
    private let home: String
    private let uid: uid_t
    private let resolveSymlinks: @Sendable (String) -> String

    public init(home: String, uid: uid_t,
                resolveSymlinks: @escaping @Sendable (String) -> String = { URL(fileURLWithPath: $0).resolvingSymlinksInPath().path }) {
        self.home = home; self.uid = uid; self.resolveSymlinks = resolveSymlinks
    }

    public func plan(_ results: [ScanResult]) throws -> [PlannedStep] {
        var planned: [PlannedStep] = []
        var proxyFindings: [(programID: String, item: FoundItem, finding: ProxyBypassFinding)] = []
        for result in results {
            for item in result.items {
                if case .proxyBypass(let finding) = item {
                    proxyFindings.append((result.program.id, item, finding))
                    continue
                }
                for step in try steps(for: item) {
                    planned.append(PlannedStep(index: planned.count, programID: result.program.id, item: item, step: step))
                }
            }
        }
        // 서비스마다: 찾은 때의 목록을 공백에서 나누고(합쳐진 항목 되돌리기), 고른 프로그램들의 내장 값만 뺀다.
        var services: [String] = []
        for f in proxyFindings where !services.contains(f.finding.service) { services.append(f.finding.service) }
        for service in services {
            let findings = proxyFindings.filter { $0.finding.service == service }
            let removing = Set(findings.map(\.finding.entry))
            let entries = Scanner.tokens(findings[0].finding.currentExceptions).filter { !removing.contains($0) }
            planned.append(PlannedStep(index: planned.count, programID: findings[0].programID, item: findings[0].item,
                                       step: .setProxyBypass(service: service, entries: entries)))
        }
        return planned
    }

    private func steps(for item: FoundItem) throws -> [RemovalStep] {
        switch item {
        case .launchdService(let service):
            switch service.domain {
            case .system: return [.bootout(target: "system/\(service.label)")]
            case .user: return [.bootout(target: "gui/\(uid)/\(service.label)")]
            }
        case .process(let process):
            return [.killProcess(pid: process.pid, executablePath: process.executablePath)]
        case .path(let raw), .uncheckedPath(let raw):
            let path = try SafetyGuard.validatedPath(raw, home: home)
            // 부모 폴더가 심볼릭 링크라면 실제로 지워지는 곳은 링크 너머다. 그 위치도 검증한다.
            // 마지막 이름은 풀지 않는다. rm은 링크 자체를 지우고 따라가지 않는다.
            // "/"는 스칼라 단위로 찾는다. Character로 찾으면 "/" 뒤에 결합 문자가 붙을 때 놓친다.
            let scalars = path.unicodeScalars
            let cut = scalars.lastIndex(of: "/")!   // validatedPath의 결과는 항상 "/"로 시작한다.
            let parent = cut == scalars.startIndex ? "/" : String(scalars[..<cut])
            let name = String(scalars[scalars.index(after: cut)...])
            _ = try SafetyGuard.validatedPath(resolveSymlinks(parent) + "/" + name, home: home)
            return [.deletePath(path)]
        case .certificate(let cert):
            var steps: [RemovalStep] = []
            if cert.adminTrusted { steps.append(.removeTrust(der: cert.der, admin: true)) }
            if cert.userTrusted { steps.append(.removeTrust(der: cert.der, admin: false)) }
            steps.append(.deleteCertificate(sha1: cert.sha1, keychainPath: cert.keychain.path))
            return steps
        case .receipt(let id):
            return [.forgetReceipt(id)]
        case .firewallApp(let path):
            return [.removeFirewallApp(path)]
        case .proxyBypass:
            return []   // plan()에서 서비스마다 모은다.
        }
    }
}
