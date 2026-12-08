import Foundation

public enum ScriptBuildError: Error, Equatable { case invalidValue(String) }

/// 제거 단계를 셸 스크립트로 만든다. 이 스크립트는 root로 실행될 수 있으므로
/// 모든 값은 먼저 검증하고, 그다음 작은따옴표로 감싸서 넣는다.
public enum ScriptBuilder {
    /// bootout 메시지 패턴은 위험 실험(docs/notes/2026-12-06-risk-spike.md)에서 확인했다.
    static let header = #"""
    #!/bin/sh
    set -u
    step() { idx=$1; shift; if out=$("$@" 2>&1); then printf 'RESULT\t%s\tok\n' "$idx"; else printf 'RESULT\t%s\tfail\t%s\n' "$idx" "$(printf '%s' "$out" | /usr/bin/tr '\t\n' '  ')"; fi; }
    killexact() { /usr/sbin/lsof -a -p "$1" -d txt -Fn 2>/dev/null | /usr/bin/grep -qxF "n$2" || return 0; /bin/kill -TERM "$1" 2>/dev/null; /bin/sleep 1; /bin/kill -0 "$1" 2>/dev/null && /bin/kill -KILL "$1" 2>/dev/null; return 0; }
    bootout() { out=$(/bin/launchctl bootout "$1" 2>&1) && return 0; case "$out" in *"No such process"*|*"Could not find"*|*"not find specified service"*) return 0;; esac; printf '%s' "$out"; return 1; }
    """#

    /// 작은따옴표로 감싼다. 안의 `'`는 `'\''`로 바꾼다.
    /// Character가 아니라 유니코드 스칼라 단위로 바꾼다. `'` 뒤에 결합 문자가 오면 한 Character가 되어 놓치기 때문이다.
    public static func shellQuote(_ value: String) -> String {
        var quoted = "'"
        for scalar in value.unicodeScalars {
            if scalar == "'" { quoted += #"'\''"# } else { quoted.unicodeScalars.append(scalar) }
        }
        return quoted + "'"
    }

    public static func script(for steps: [PlannedStep]) throws -> String {
        var lines = [header]
        for planned in steps {
            lines.append("step \(planned.index) " + (try command(for: planned.step)))
        }
        lines.append("exit 0")
        return lines.joined(separator: "\n") + "\n"
    }

    private static func command(for step: RemovalStep) throws -> String {
        switch step {
        case .bootout(let target):
            guard isBootoutTarget(target) else { throw invalid("bootout 대상", target) }
            return "bootout \(try arg(target))"
        case .killProcess(let pid, let executablePath):
            guard pid > 1, executablePath.hasPrefix("/") else { throw invalid("프로세스", "\(pid) \(executablePath)") }
            return "killexact \(try arg(String(pid))) \(try arg(executablePath))"
        case .deletePath(let path):
            // home을 모르는 상태로 다시 검증한다. home과 무관하게 막히는 것은 NPKI와 그 하위, 그리고
            // /Users/<이름>, /var/root, /private/var/root 자리의 홈·Library·Library/Preferences·Library/Keychains(와 그 하위)다.
            // 다른 곳에 있는 홈의 상위 경로는 실제 home으로 검증하는 계획기에 기댄다.
            let validated = try SafetyGuard.validatedPath(path, home: "/nonexistent-home")
            // 계획기는 정규화된 경로만 만든다. 다르면(`~`, 중복 `/` 등) 고쳐 쓰지 않고 거부한다.
            guard validated == path else { throw invalid("정규화되지 않은 경로", path) }
            // -x: 마운트 지점을 넘어 다른 볼륨으로 내려가지 않는다.
            return "/bin/rm -rfx -- \(try arg(path))"
        case .removeTrust:
            throw ScriptBuildError.invalidValue("신뢰 설정 제거는 스크립트 단계가 아니다")
        case .deleteCertificate(let sha1, let keychainPath):
            guard sha1.utf8.count == 40, consists(sha1.utf8, of: upperHex), keychainPath.hasPrefix("/") else {
                throw invalid("인증서", "\(sha1) \(keychainPath)")
            }
            return "/usr/bin/security delete-certificate -Z \(try arg(sha1)) \(try arg(keychainPath))"
        case .forgetReceipt(let id):
            guard consists(id.utf8, of: labelChars) else { throw invalid("설치 기록", id) }
            return "/usr/sbin/pkgutil --forget \(try arg(id))"
        case .removeFirewallApp(let path):
            guard path.hasPrefix("/") else { throw invalid("방화벽 앱", path) }
            return "/usr/libexec/ApplicationFirewall/socketfilterfw --remove \(try arg(path))"
        case .setProxyBypass(let service, let entries):
            // networksetup은 인자 하나를 항목 하나로 쓴다. "Empty"는 목록 비우기이고, "-"로 시작하면 옵션으로 읽힐 수 있다.
            guard !service.isEmpty, !service.hasPrefix("-") else { throw invalid("네트워크 서비스", service) }
            for entry in entries {
                guard !entry.isEmpty, !entry.hasPrefix("-"), entry.lowercased() != "empty",
                      !entry.unicodeScalars.contains(where: { $0.properties.isWhitespace }) else {
                    throw invalid("프록시 예외", entry)
                }
            }
            let list = entries.isEmpty ? "Empty" : try entries.map(arg).joined(separator: " ")
            return "/usr/sbin/networksetup -setproxybypassdomains \(try arg(service)) \(list)"
        }
    }

    /// 검증을 마친 값을 셸 인자로 만든다. 제어 문자는 거부한다.
    /// (줄바꿈은 killexact의 `grep -xF`를 여러 패턴으로 나누고, NUL은 sh가 스크립트 전체를 거부하게 만든다.)
    private static func arg(_ value: String) throws -> String {
        guard !value.unicodeScalars.contains(where: { $0.value < 0x20 || $0.value == 0x7F }) else {
            throw invalid("제어 문자가 들어 있는 값", value)
        }
        return shellQuote(value)
    }

    /// `^(system|gui/[0-9]+)/[A-Za-z0-9._-]+$`
    private static func isBootoutTarget(_ target: String) -> Bool {
        let parts = target.utf8.split(separator: UInt8(ascii: "/"), omittingEmptySubsequences: false)
        switch parts.count {
        case 2: return parts[0].elementsEqual("system".utf8) && consists(parts[1], of: labelChars)
        case 3: return parts[0].elementsEqual("gui".utf8) && consists(parts[1], of: digits) && consists(parts[2], of: labelChars)
        default: return false
        }
    }

    private static func invalid(_ what: String, _ value: String) -> ScriptBuildError {
        .invalidValue("\(what): \(value.debugDescription)")
    }
}

public enum StepOutcome: Sendable, Hashable { case succeeded, failed(String) }

public enum ResultParser {
    /// `RESULT\t<n>\tok`, `RESULT\t<n>\tfail\t<msg>` 줄만 읽는다. 모양이 다른 줄과 expected에 없는 번호는 무시한다.
    /// expected 중 출력에 없는 번호는 `.failed("실행되지 않음")`으로 채운다.
    /// 머리말의 printf가 쓴 `\n`과 `\t`에서만 나뉘도록 바이트 단위로 자른다.
    public static func parse(_ output: String, expected: [Int]) -> [Int: StepOutcome] {
        let wanted = Set(expected)
        var outcomes: [Int: StepOutcome] = [:]
        for line in output.utf8.split(separator: UInt8(ascii: "\n")) {
            let fields = line.split(separator: UInt8(ascii: "\t"), maxSplits: 3, omittingEmptySubsequences: false)
            guard fields.count >= 3, fields[0].elementsEqual("RESULT".utf8), consists(fields[1], of: digits),
                  let index = Int(String(decoding: fields[1], as: UTF8.self)), wanted.contains(index) else { continue }
            if fields.count == 3, fields[2].elementsEqual("ok".utf8) {
                outcomes[index] = .succeeded
            } else if fields.count == 4, fields[2].elementsEqual("fail".utf8) {
                outcomes[index] = .failed(String(decoding: fields[3], as: UTF8.self))
            }
        }
        for index in expected where outcomes[index] == nil { outcomes[index] = .failed("실행되지 않음") }
        return outcomes
    }
}

private let digits = Set("0123456789".utf8)
private let upperHex = Set("0123456789ABCDEF".utf8)
private let labelChars = Set("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-".utf8)

private func consists<C: Collection<UInt8>>(_ bytes: C, of allowed: Set<UInt8>) -> Bool {
    !bytes.isEmpty && bytes.allSatisfy(allowed.contains)
}
