import Foundation

public enum SafetyViolation: Error, Equatable {
    case notAbsolute, containsGlob, containsParentReference, forbiddenLocation, protectedData
}

/// 삭제 대상 경로의 최종 관문. root 권한으로 지우기 전에 반드시 통과시킨다.
public enum SafetyGuard {
    /// 어떤 home 아래에 있든 막는 공동인증서 경로 조각(소문자).
    private static let npkiComponents = "/library/preferences/npki"

    /// 경로를 검증해 정규화한 값(`~` 확장, 끝의 `/` 제거)을 돌려준다. 위반이면 던진다.
    /// 비교는 소문자로 하고(APFS 기본 대소문자 무시), 반환 경로의 대소문자는 바꾸지 않는다.
    public static func validatedPath(_ raw: String, home: String) throws -> String {
        var path = raw
        if path == "~" {
            path = home
        } else if path.hasPrefix("~/") {
            path = home + String(path.dropFirst(1))
        }

        guard path.hasPrefix("/") else { throw SafetyViolation.notAbsolute }
        if path.contains(where: { "*?[]".contains($0) }) { throw SafetyViolation.containsGlob }
        let components = path.split(separator: "/", omittingEmptySubsequences: true)
        if components.contains(where: { $0 == "." || $0 == ".." }) {
            throw SafetyViolation.containsParentReference
        }

        // 커널은 `a//b`를 `a/b`로 본다. 중복 `/`와 끝의 `/`를 없앤 경로로 모든 비교를 한다.
        path = "/" + components.joined(separator: "/")

        let lower = path.lowercased()
        let homeLower = home.lowercased()

        // home과 무관하게 NPKI 경로 자체와 그 하위를 막는다.
        if lower.hasSuffix(npkiComponents) || lower.contains(npkiComponents + "/") {
            throw SafetyViolation.protectedData
        }

        let protected = homeLower + "/library/preferences/npki"
        if lower == protected || lower.hasPrefix(protected + "/") { throw SafetyViolation.protectedData }
        // 상위 경로를 지우면 NPKI도 같이 사라진다.
        if protected.hasPrefix(lower == "/" ? "/" : lower + "/") { throw SafetyViolation.forbiddenLocation }

        let forbiddenExact: Set<String> = [
            "/", "/applications", "/library", "/library/launchdaemons", "/library/launchagents",
            "/library/application support", "/library/internet plug-ins", "/library/keychains",
            "/system", "/users", "/usr", "/bin", "/sbin", "/etc", "/var", "/tmp",
            "/private", "/private/tmp", "/private/var", "/opt",
            homeLower, homeLower + "/library", homeLower + "/library/application support",
            homeLower + "/library/launchagents", homeLower + "/library/preferences",
            homeLower + "/library/keychains",
        ]
        if forbiddenExact.contains(lower) { throw SafetyViolation.forbiddenLocation }

        for prefix in ["/system/", "/library/keychains/", homeLower + "/library/keychains/"]
        where lower.hasPrefix(prefix) {
            throw SafetyViolation.forbiddenLocation
        }

        return path
    }
}
