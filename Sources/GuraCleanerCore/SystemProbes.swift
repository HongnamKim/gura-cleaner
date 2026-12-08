import Foundation
import Darwin
import SystemConfiguration

public enum CommandRunner {
    /// 실행 파일을 직접 실행한다(셸을 거치지 않는다). 실행 자체가 실패하면 status -1.
    public static func run(_ executable: String, _ arguments: [String]) -> (status: Int32, stdout: String, stderr: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        let out = Pipe(), err = Pipe()
        process.standardOutput = out
        process.standardError = err
        process.standardInput = FileHandle.nullDevice
        do { try process.run() } catch { return (-1, "", "\(error)") }
        // stderr는 별도 스레드에서 읽어 두 파이프가 서로를 막지 않게 한다.
        let errBox = Box2<Data>(Data())
        let group = DispatchGroup()
        group.enter()
        // 전역 큐(DispatchQueue.global)는 group.wait()로 기다리는 호출자들이 스레드를 모두 막으면 이 읽기가 돌지 못해 멈춘다.
        // 전용 직렬 큐는 overcommit 루트 큐를 대상으로 해서 항상 스레드를 받는다.
        DispatchQueue(label: "io.github.hongnamkim.guracleaner.command-runner.stderr").async {
            errBox.value = err.fileHandleForReading.readDataToEndOfFile()
            group.leave()
        }
        let outData = out.fileHandleForReading.readDataToEndOfFile()
        group.wait()
        process.waitUntilExit()
        return (process.terminationStatus,
                String(decoding: outData, as: UTF8.self),
                String(decoding: errBox.value, as: UTF8.self))
    }
}

private final class Box2<T>: @unchecked Sendable {
    var value: T
    init(_ value: T) { self.value = value }
}

public struct LibprocProcessLister: ProcessLister {
    public init() {}

    public func runningProcesses() -> [RunningProcess] {
        // proc_listallpids는 바이트 수가 아니라 PID 개수를 돌려준다. 여유를 두고, 버퍼가 가득 차면 키워서 다시 읽는다.
        var capacity = Int(proc_listallpids(nil, 0)) * 2 + 64
        var pids: [pid_t] = []
        var filled = 0
        while true {
            pids = [pid_t](repeating: 0, count: capacity)
            filled = Int(proc_listallpids(&pids, Int32(capacity * MemoryLayout<pid_t>.size)))
            if filled < capacity { break }
            capacity *= 2
        }
        guard filled > 0 else { return [] }
        var result: [RunningProcess] = []
        var buffer = [CChar](repeating: 0, count: 4 * Int(MAXPATHLEN))
        for pid in pids.prefix(filled) where pid > 0 {
            let n = proc_pidpath(pid, &buffer, UInt32(buffer.count))
            guard n > 0 else { continue }   // 다른 사용자의 프로세스 등
            result.append(RunningProcess(pid: pid, executablePath: String(cString: buffer)))
        }
        return result
    }
}

public struct LaunchctlProbe: LaunchdProbe {
    private let uid: uid_t
    public init(uid: uid_t) { self.uid = uid }

    public func isLoaded(_ service: LaunchdService) -> Bool {
        let target: String
        switch service.domain {
        case .system: target = "system/\(service.label)"
        case .user: target = "gui/\(uid)/\(service.label)"
        }
        return CommandRunner.run("/bin/launchctl", ["print", target]).status == 0
    }
}

public enum SecurityOutputParser {
    public static func pemBlocks(_ text: String) -> [Data] {
        var blocks: [Data] = []
        var current: String?
        for line in text.split(whereSeparator: \.isNewline) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed == "-----BEGIN CERTIFICATE-----" {
                current = ""
            } else if trimmed == "-----END CERTIFICATE-----" {
                if let b64 = current, let der = Data(base64Encoded: b64) { blocks.append(der) }
                current = nil
            } else if current != nil {
                current! += trimmed
            }
        }
        return blocks
    }

    /// 읽을 수 없으면(plist가 아니거나 trustList가 없으면) nil.
    public static func trustedSHA1s(exportedPlist: Data) -> Set<String>? {
        guard let root = try? PropertyListSerialization.propertyList(from: exportedPlist, options: [], format: nil) as? [String: Any],
              let list = root["trustList"] as? [String: Any] else { return nil }
        return Set(list.keys.map { $0.uppercased() })
    }
}

public struct SecurityCLICertificateSource: CertificateSource {
    private let home: String
    public init(home: String) { self.home = home }

    public func certificates() -> [CertificateInfo] {
        let (admin, user) = trustSets()
        let loginPath = home + "/Library/Keychains/login.keychain-db"
        let sources: [(String, KeychainLocation)] = [
            ("/Library/Keychains/System.keychain", .system),
            (loginPath, .login(path: loginPath)),
        ]
        var result: [CertificateInfo] = []
        for (path, location) in sources {
            let out = CommandRunner.run("/usr/bin/security", ["find-certificate", "-a", "-p", path])
            guard out.status == 0 else { continue }
            for der in SecurityOutputParser.pemBlocks(out.stdout) {
                guard let cert = Self.certificate(der: der, keychain: location,
                                                  adminTrustList: admin, userTrustList: user) else { continue }
                result.append(cert)
            }
        }
        return result
    }

    /// 신뢰 목록을 읽지 못한 영역(nil)에서는 모든 인증서를 신뢰된 것으로 본다. 모른 채 인증서만 지우면
    /// 신뢰 설정이 숨은 채 남기 때문이다. 없는 신뢰 설정을 지우는 것은 확인 창 없이 성공으로 끝난다.
    static func certificate(der: Data, keychain: KeychainLocation,
                            adminTrustList: Set<String>?, userTrustList: Set<String>?) -> CertificateInfo? {
        // sha1은 DER에서 계산되므로, 신뢰 여부를 알기 위해 먼저 한 번 파싱한다.
        guard let plain = try? CertificateInfo.parse(der: der, keychain: keychain) else { return nil }
        return try? CertificateInfo.parse(der: der, keychain: keychain,
                                          adminTrusted: adminTrustList?.contains(plain.sha1) ?? true,
                                          userTrusted: userTrustList?.contains(plain.sha1) ?? true)
    }

    /// `security trust-settings-export` 한 번의 결과에서 신뢰 목록을 읽는다. 실패했거나 읽을 수 없으면 nil.
    static func trustList(exportStatus: Int32, exported: Data?) -> Set<String>? {
        guard exportStatus == 0, let exported else { return nil }
        return SecurityOutputParser.trustedSHA1s(exportedPlist: exported)
    }

    /// 관리자·사용자 영역의 신뢰 목록. 읽지 못한 영역은 nil이다.
    private func trustSets() -> (admin: Set<String>?, user: Set<String>?) {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        guard (try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)) != nil else { return (nil, nil) }
        defer { try? FileManager.default.removeItem(at: dir) }
        func export(_ args: [String], _ name: String) -> Set<String>? {
            let file = dir.appendingPathComponent(name).path
            let status = CommandRunner.run("/usr/bin/security", ["trust-settings-export"] + args + [file]).status
            return Self.trustList(exportStatus: status, exported: FileManager.default.contents(atPath: file))
        }
        return (export(["-d"], "admin.plist"), export([], "user.plist"))
    }
}

public struct PkgutilReceiptSource: ReceiptSource {
    public init() {}

    public func installedReceiptIDs() -> Set<String> {
        let out = CommandRunner.run("/usr/sbin/pkgutil", ["--pkgs"])
        guard out.status == 0 else { return [] }
        return Set(out.stdout.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty })
    }
}

public enum FirewallOutputParser {
    /// `socketfilterfw --listapps` 출력에서 `<번호> : <경로> ` 줄의 경로만 꺼낸다(끝의 공백은 뗀다).
    /// 콜론 뒤 공백은 macOS 27에서 한 칸, macOS 13에서 두 칸이다.
    public static func apps(_ output: String) -> [String] {
        output.split(whereSeparator: \.isNewline).compactMap { line in
            guard let match = line.wholeMatch(of: #/\s*\d+ :\s+(.+?)\s*/#) else { return nil }
            return String(match.1)
        }
    }
}

/// macOS 방화벽에 예외로 등록된 앱 목록. 관리자 권한 없이 읽을 수 있다.
public struct SocketFilterFirewallSource: FirewallSource {
    public init() {}

    public func allowedApps() -> [String] {
        let out = CommandRunner.run("/usr/libexec/ApplicationFirewall/socketfilterfw", ["--listapps"])
        guard out.status == 0 else { return [] }
        return FirewallOutputParser.apps(out.stdout)
    }
}

/// 현재 네트워크 위치의 서비스별 프록시 예외 목록. networksetup이 바꾸는 것과 같은 설정이다.
public struct SystemConfigurationProxySource: ProxySource {
    public init() {}

    public func services() -> [NetworkServiceProxy] {
        guard let prefs = SCPreferencesCreate(nil, "GuraCleaner" as CFString, nil),
              let set = SCNetworkSetCopyCurrent(prefs),
              let services = SCNetworkSetCopyServices(set) as? [SCNetworkService] else { return [] }
        return services.compactMap { service in
            guard let name = SCNetworkServiceGetName(service) as String? else { return nil }
            let config = SCNetworkServiceCopyProtocol(service, kSCNetworkProtocolTypeProxies)
                .flatMap(SCNetworkProtocolGetConfiguration) as? [String: Any]
            let exceptions = config?[kSCPropNetProxiesExceptionsList as String] as? [String] ?? []
            return NetworkServiceProxy(service: name, exceptions: exceptions)
        }
    }
}
