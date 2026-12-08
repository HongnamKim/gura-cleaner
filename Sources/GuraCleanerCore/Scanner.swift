import Foundation

public enum PathPresence: Sendable, Hashable { case present, absent, unknown }
public protocol FileSystemProbe: Sendable { func presence(atPath path: String) -> PathPresence }   // lstat 기준: 깨진 링크도 present
public protocol ProcessLister: Sendable { func runningProcesses() -> [RunningProcess] }
public protocol LaunchdProbe: Sendable { func isLoaded(_ service: LaunchdService) -> Bool }
public protocol CertificateSource: Sendable { func certificates() -> [CertificateInfo] }
public protocol ReceiptSource: Sendable { func installedReceiptIDs() -> Set<String> }
public protocol FirewallSource: Sendable { func allowedApps() -> [String] }
public protocol ProxySource: Sendable { func services() -> [NetworkServiceProxy] }

public struct LocalFileSystem: FileSystemProbe {
    private let root: String
    public init(root: String = "/") { self.root = root }

    public func presence(atPath path: String) -> PathPresence {
        let full = root == "/" ? path : root + path
        // lstat은 마지막 링크를 따라가지 않는다. 상위 폴더를 읽을 권한이 없으면(EACCES) 있는지 알 수 없다.
        var info = stat()
        if lstat(full, &info) == 0 { return .present }
        return errno == ENOENT || errno == ENOTDIR ? .absent : .unknown
    }
}

/// 읽기 전용 탐지기. SafetyGuard를 통과한 내장 목록의 정확한 경로만 보고한다.
public struct Scanner: Sendable {
    private let home: String
    private let fileSystem: any FileSystemProbe
    private let processes: any ProcessLister
    private let launchd: any LaunchdProbe
    private let certificates: any CertificateSource
    private let receipts: any ReceiptSource
    private let firewall: any FirewallSource
    private let proxy: any ProxySource

    public init(home: String, fileSystem: any FileSystemProbe, processes: any ProcessLister,
                launchd: any LaunchdProbe, certificates: any CertificateSource, receipts: any ReceiptSource,
                firewall: any FirewallSource, proxy: any ProxySource) {
        self.home = home; self.fileSystem = fileSystem; self.processes = processes
        self.launchd = launchd; self.certificates = certificates; self.receipts = receipts
        self.firewall = firewall; self.proxy = proxy
    }

    public func scan(_ programs: [SecurityProgram]) -> [ScanResult] {
        let allCerts = certificates.certificates()
        let running = processes.runningProcesses()
        let receiptIDs = receipts.installedReceiptIDs()
        let firewallApps = Set(firewall.allowedApps())
        let proxyServices = proxy.services()

        return programs.compactMap { program in
            var services: [FoundItem] = [], processItems: [FoundItem] = []
            var proxyItems: [FoundItem] = [], weakProxyItems: [FoundItem] = []
            var paths: [FoundItem] = [], uncheckedPaths: [FoundItem] = []

            for service in program.launchdServices {
                let plistExists = service.plistPath
                    .flatMap { try? SafetyGuard.validatedPath($0, home: home) }
                    .map { fileSystem.presence(atPath: $0) == .present } ?? false
                if plistExists || launchd.isLoaded(service) { services.append(.launchdService(service)) }
            }
            for path in program.processPaths {
                processItems += running.filter { $0.executablePath == path }.map { .process($0) }
            }
            let firewallItems = program.firewallApps.filter(firewallApps.contains).map { FoundItem.firewallApp($0) }
            for entry in program.proxyBypassEntries {
                for service in proxyServices where Self.tokens(service.exceptions).contains(entry.value) {
                    let item = FoundItem.proxyBypass(ProxyBypassFinding(service: service.service, entry: entry.value,
                                                                        currentExceptions: service.exceptions))
                    if entry.onlyWithOtherTraces { weakProxyItems.append(item) } else { proxyItems.append(item) }
                }
            }
            for raw in program.paths {
                guard let path = try? SafetyGuard.validatedPath(raw, home: home) else { continue }
                switch fileSystem.presence(atPath: path) {
                case .present: paths.append(.path(path))
                case .unknown: uncheckedPaths.append(.uncheckedPath(path))
                case .absent: break
                }
            }
            let certs = CertificateMatching.findMatches(in: allCerts, matchers: program.certificates).map { FoundItem.certificate($0) }
            let receiptItems = program.receiptIDs.filter { receiptIDs.contains($0) }.map { FoundItem.receipt($0) }

            // 확실히 있는 흔적이 하나도 없으면, 다른 흔적이 있어야 넣는 항목만으로는 찾은 것으로 보지 않는다.
            let confirmed = services + processItems + firewallItems + proxyItems + paths + certs + receiptItems
            guard !confirmed.isEmpty else { return nil }
            let items = services + processItems + firewallItems + proxyItems + weakProxyItems
                + paths + uncheckedPaths + certs + receiptItems
            return ScanResult(program: program, items: items)
        }
    }

    /// 프록시 예외 목록의 항목들. 공백으로 합쳐진 항목(Veraport 설치 버그)은 나눈다.
    static func tokens(_ exceptions: [String]) -> [String] {
        exceptions.flatMap { $0.split(whereSeparator: \.isWhitespace).map(String.init) }
    }
}
