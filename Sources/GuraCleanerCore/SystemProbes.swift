import Foundation
import Darwin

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
        DispatchQueue.global().async {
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

    public static func trustedSHA1s(exportedPlist: Data) -> Set<String> {
        guard let root = try? PropertyListSerialization.propertyList(from: exportedPlist, options: [], format: nil) as? [String: Any],
              let list = root["trustList"] as? [String: Any] else { return [] }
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
                // sha1은 DER에서 계산되므로, 신뢰 여부를 알기 위해 먼저 한 번 파싱한다.
                guard let plain = try? CertificateInfo.parse(der: der, keychain: location),
                      let cert = try? CertificateInfo.parse(der: der, keychain: location,
                                                            adminTrusted: admin.contains(plain.sha1),
                                                            userTrusted: user.contains(plain.sha1)) else { continue }
                result.append(cert)
            }
        }
        return result
    }

    private func trustSets() -> (admin: Set<String>, user: Set<String>) {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        guard (try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)) != nil else { return ([], []) }
        defer { try? FileManager.default.removeItem(at: dir) }
        func export(_ args: [String], _ name: String) -> Set<String> {
            let file = dir.appendingPathComponent(name).path
            guard CommandRunner.run("/usr/bin/security", ["trust-settings-export"] + args + [file]).status == 0,
                  let data = FileManager.default.contents(atPath: file) else { return [] }
            return SecurityOutputParser.trustedSHA1s(exportedPlist: data)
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
