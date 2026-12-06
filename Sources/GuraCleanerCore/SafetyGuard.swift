import Foundation

public enum SafetyViolation: Error, Equatable {
    case notAbsolute, containsGlob, containsParentReference, forbiddenLocation, protectedData
}

/// 삭제 대상 경로의 최종 관문. root 권한으로 지우기 전에 반드시 통과시킨다.
public enum SafetyGuard {
    /// 어떤 home 아래에 있든 막는 공동인증서 경로 조각(접은 값).
    private static let npkiComponents = ["library", "preferences", "npki"].map(fold)

    /// 경로를 검증해 정규화한 값(`~` 확장, 끝의 `/` 제거)을 돌려준다. 위반이면 던진다.
    /// 비교는 대소문자를 접은 값으로 하고(APFS 기본 대소문자 무시), 반환 경로의 대소문자는 바꾸지 않는다.
    public static func validatedPath(_ raw: String, home: String) throws -> String {
        var path = raw
        if path == "~" {
            path = home
        } else if path.hasPrefix("~/") {
            path = home + String(path.dropFirst(1))
        }

        guard path.hasPrefix("/") else { throw SafetyViolation.notAbsolute }
        // 스칼라 단위로 찾는다. `*` 뒤에 결합 문자가 오면 한 Character가 되어 놓치기 때문이다.
        if path.unicodeScalars.contains(where: { "*?[]".unicodeScalars.contains($0) }) { throw SafetyViolation.containsGlob }
        let components = pathComponents(path)
        if components.contains(where: { $0 == "." || $0 == ".." }) {
            throw SafetyViolation.containsParentReference
        }

        // 커널은 `a//b`를 `a/b`로 본다. 중복 `/`와 끝의 `/`를 없앤 경로를 돌려준다.
        path = "/" + components.joined(separator: "/")

        // 비교는 모두 접은 경로 조각 단위로 한다. 문자열 접두사 비교는 "/" 뒤에 결합 문자가 붙으면 경계를 놓친다.
        let lower = components.map(fold)
        let homeLower = pathComponents(home).map(fold)

        // home과 무관하게 NPKI 경로 자체와 그 하위를 막는다.
        if lower.indices.contains(where: { lower[$0...].starts(with: npkiComponents) }) {
            throw SafetyViolation.protectedData
        }

        let protected = homeLower + npkiComponents
        if lower.starts(with: protected) { throw SafetyViolation.protectedData }
        // 상위 경로를 지우면 NPKI도 같이 사라진다.
        if protected.starts(with: lower) { throw SafetyViolation.forbiddenLocation }
        // 최상위 폴더(`/` 바로 아래)는 지우지 않는다. 내장 목록에는 이런 경로가 없다.
        if lower.count < 2 { throw SafetyViolation.forbiddenLocation }

        // home과 무관하게 사용자 홈 자리(/Users/<이름>, /var/root, /private/var/root)의
        // NPKI 상위 경로와 키체인 폴더를 막는다. 스크립트는 home을 모른 채 다시 검증하기 때문이다.
        let homeLength: Int? = lower.count >= 2 && lower[0] == fold("users") ? 2
            : lower.starts(with: ["var", "root"].map(fold)) ? 2
            : lower.starts(with: ["private", "var", "root"].map(fold)) ? 3
            : nil
        if let homeLength {
            let rest = Array(lower.dropFirst(homeLength))
            if rest.isEmpty || rest == ["library"].map(fold) || rest == ["library", "preferences"].map(fold)
                || rest.starts(with: ["library", "keychains"].map(fold)) {
                throw SafetyViolation.forbiddenLocation
            }
        }

        let homePath = "/" + homeLower.joined(separator: "/")
        let forbiddenExact = Set([
            "/", "/applications", "/library", "/library/launchdaemons", "/library/launchagents",
            "/library/application support", "/library/internet plug-ins", "/library/keychains",
            "/system", "/users", "/usr", "/bin", "/sbin", "/etc", "/var", "/tmp",
            "/private", "/private/tmp", "/private/var", "/opt",
            "/volumes", "/library/preferences", "/library/extensions", "/library/frameworks",
            "/library/privilegedhelpertools", "/private/etc", "/private/var/db", "/cores", "/dev", "/network",
            homePath, homePath + "/library", homePath + "/library/application support",
            homePath + "/library/launchagents", homePath + "/library/preferences",
            homePath + "/library/keychains",
        ].map(fold))
        if forbiddenExact.contains("/" + lower.joined(separator: "/")) { throw SafetyViolation.forbiddenLocation }

        // rm -rf로 마운트 지점을 지우면 마운트된 볼륨 안까지 내려가므로 /Volumes 아래는 모두 막는다.
        for prefix in [["system"], ["volumes"], ["library", "keychains"], homeLower + ["library", "keychains"]].map({ $0.map(fold) })
        where lower.starts(with: prefix) {
            throw SafetyViolation.forbiddenLocation
        }

        return path
    }

    /// APFS처럼 대소문자를 접는다. lowercased()는 `ſ`(U+017F)처럼 APFS가 `s`로 보는 문자를 그대로 둔다.
    private static func fold(_ value: String) -> String {
        value.folding(options: [.caseInsensitive], locale: nil)
    }

    /// 커널처럼 "/" 스칼라에서 나눈다. Character로 나누면 "/" 뒤에 결합 문자가 붙을 때 구분자를 놓친다.
    private static func pathComponents(_ path: String) -> [String] {
        path.unicodeScalars.split(separator: "/").map { String($0) }
    }
}
