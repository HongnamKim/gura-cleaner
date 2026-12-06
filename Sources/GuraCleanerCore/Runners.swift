import Foundation
import Security

public protocol ScriptRunner: Sendable { func run(script: String) async throws -> String }

public enum ScriptRunnerError: Error, Equatable { case cancelled, failed(String) }

/// 현재 사용자 권한의 `/bin/sh`로 실행한다.
public struct UserShellRunner: ScriptRunner {
    public init() {}

    public func run(script: String) async throws -> String {
        try await Task.detached {
            try withScriptFile(script) { file in
                let result = CommandRunner.run("/bin/sh", [file])
                guard result.status == 0 else { throw ScriptRunnerError.failed(result.stderr) }
                return result.stdout
            }
        }.value
    }
}

/// osascript의 `with administrator privileges`로 root 권한에서 실행한다. macOS 비밀번호 창이 한 번 뜬다.
public struct AdminAppleScriptRunner: ScriptRunner {
    public init() {}

    public func run(script: String) async throws -> String {
        try await Task.detached {
            try withScriptFile(script) { file in
                let result = CommandRunner.run("/usr/bin/osascript", [
                    "-e", "on run argv",
                    "-e", #"do shell script "/bin/sh " & quoted form of (item 1 of argv) with administrator privileges without altering line endings"#,
                    "-e", "end run",
                    file,
                ])
                guard result.status == 0 else { throw Self.error(status: result.status, stderr: result.stderr) }
                return result.stdout
            }
        }.value
    }

    /// 취소 메시지는 시스템 언어로 바뀌므로 오류 번호 `(-128)`로만 판별한다.
    static func error(status: Int32, stderr: String) -> ScriptRunnerError {
        stderr.contains("(-128)") ? .cancelled : .failed(stderr)
    }
}

/// 스크립트를 `임시폴더/gura-cleaner-<UUID>/run.sh`에 쓰고(폴더 권한 0700) 그 경로로 body를 실행한다. 끝나면 폴더를 지운다.
private func withScriptFile<T>(_ script: String, _ body: (String) throws -> T) throws -> T {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent("gura-cleaner-\(UUID().uuidString)", isDirectory: true)
    let file = dir.appendingPathComponent("run.sh")
    do {
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
    } catch {
        throw ScriptRunnerError.failed(error.localizedDescription)
    }
    defer { try? FileManager.default.removeItem(at: dir) }
    do {
        try script.write(to: file, atomically: false, encoding: .utf8)
    } catch {
        throw ScriptRunnerError.failed(error.localizedDescription)
    }
    return try body(file.path)
}

/// 신뢰 설정을 지운다. TrustEditError를 던진다.
public protocol TrustSettingsEditor: Sendable { func removeTrust(der: Data, admin: Bool) throws }

public enum TrustEditError: Error, Equatable { case cancelled, failed(String) }

/// 앱 프로세스에서 Security API로 신뢰 설정을 지운다.
/// macOS가 자체 확인 창을 띄우고 답할 때까지 막히는 호출이다. 단위 테스트에서 실제로 부르지 않는다.
public struct SecurityTrustSettingsEditor: TrustSettingsEditor {
    public init() {}

    public func removeTrust(der: Data, admin: Bool) throws {
        guard let certificate = SecCertificateCreateWithData(nil, der as CFData) else {
            throw TrustEditError.failed("인증서 형식 오류")
        }
        let status = SecTrustSettingsRemoveTrustSettings(certificate, admin ? .admin : .user)
        if let error = Self.error(for: status) { throw error }
    }

    /// 이미 없는 신뢰(errSecItemNotFound)는 지운 것으로 본다.
    static func error(for status: OSStatus) -> TrustEditError? {
        switch status {
        case errSecSuccess, errSecItemNotFound:
            return nil
        case OSStatus(errAuthorizationCanceled):
            return .cancelled
        default:
            return .failed(SecCopyErrorMessageString(status, nil) as String? ?? "OSStatus \(status)")
        }
    }
}
