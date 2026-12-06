import Testing
@testable import GuraCleanerCore

let home = "/Users/tester"

@Test func expandsTildeAndStripsTrailingSlash() throws {
    #expect(try SafetyGuard.validatedPath("~/Library/Application Support/AhnLab", home: home)
            == "/Users/tester/Library/Application Support/AhnLab")
    #expect(try SafetyGuard.validatedPath("/Applications/IPinside.app/", home: home) == "/Applications/IPinside.app")
}
@Test func rejectsNPKIAndEverythingInside() {
    for p in ["~/Library/Preferences/NPKI", "~/Library/Preferences/NPKI/yessign", "/Users/tester/Library/Preferences/npki"] {
        #expect(throws: SafetyViolation.protectedData) { try SafetyGuard.validatedPath(p, home: home) }
    }
}
@Test func rejectsNPKIUnderAnyHome() {
    for p in ["/Users/other/Library/Preferences/NPKI", "/Users/other/Library/Preferences/NPKI/x", "/Users/Other/library/preferences/npki/"] {
        #expect(throws: SafetyViolation.protectedData) { try SafetyGuard.validatedPath(p, home: "/nonexistent-home") }
    }
}
@Test func doesNotTreatNPKIPrefixSiblingAsProtected() throws {
    #expect(try SafetyGuard.validatedPath("/Users/x/Library/Preferences/NPKIfoo", home: home)
            == "/Users/x/Library/Preferences/NPKIfoo")
}
@Test func rejectsAncestorsOfProtectedData() {
    for p in ["~/Library/Preferences", "~/Library", "~", "/Users", "/"] {
        #expect(throws: (any Error).self) { try SafetyGuard.validatedPath(p, home: home) }
    }
}
@Test func rejectsForbiddenExactLocationsCaseInsensitively() {
    for p in ["/Applications", "/applications/", "/Library", "/Library/LaunchDaemons", "/Library/LaunchAgents",
              "/Library/Application Support", "/Library/Internet Plug-Ins", "/System", "/tmp", "/private/tmp",
              "/usr", "~/Library/Application Support", "~/Library/LaunchAgents"] {
        #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath(p, home: home) }
    }
}
@Test func rejectsSystemAndKeychainTrees() {
    #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath("/System/Library/Foo", home: home) }
    #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath("/Library/Keychains/System.keychain", home: home) }
}
@Test func rejectsRelativeGlobAndDotComponents() {
    #expect(throws: SafetyViolation.notAbsolute) { try SafetyGuard.validatedPath("Applications/AhnLab", home: home) }
    #expect(throws: SafetyViolation.containsGlob) { try SafetyGuard.validatedPath("/Applications/*", home: home) }
    #expect(throws: SafetyViolation.containsParentReference) { try SafetyGuard.validatedPath("/Applications/AhnLab/../..", home: home) }
    #expect(throws: SafetyViolation.containsParentReference) { try SafetyGuard.validatedPath("/Applications/./AhnLab", home: home) }
}
@Test func allowsCatalogStylePaths() throws {
    for p in ["/Applications/AhnLab", "/Library/LaunchDaemons/com.ahnlab.astxd.plist",
              "/Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin", "/tmp/astxd"] {
        #expect(try SafetyGuard.validatedPath(p, home: home) == p)
    }
}
@Test func collapsesRepeatedSlashesBeforeChecking() {
    #expect(throws: SafetyViolation.protectedData) { try SafetyGuard.validatedPath("~/Library//Preferences/NPKI", home: home) }
    #expect(throws: SafetyViolation.protectedData) { try SafetyGuard.validatedPath("/Users/other/Library//Preferences//NPKI", home: "/nonexistent-home") }
    #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath("//Applications", home: home) }
    #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath("/Library//LaunchDaemons", home: home) }
    #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath("//System/Library/Foo", home: home) }
    #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath("/Library//Keychains/System.keychain", home: home) }
    #expect(throws: (any Error).self) { try SafetyGuard.validatedPath("/Users/tester/Library//Preferences", home: home) }
    #expect(throws: (any Error).self) { try SafetyGuard.validatedPath("/Users/tester//Library", home: home) }
}
@Test func returnsCollapsedPathKeepingCase() throws {
    #expect(try SafetyGuard.validatedPath("/Applications//AhnLab//", home: home) == "/Applications/AhnLab")
}
@Test func rejectsHomeLikeDirectoriesOfAnyUser() {
    // home이 무엇이든 /Users/<이름>, /var/root, /private/var/root 아래의 홈 상위 경로와 키체인 폴더는 막는다.
    for p in ["/Users/other/Library/Preferences", "/var/root/Library", "/Users/other", "/Users/other/Library",
              "/Users/other/Library/Keychains", "/Users/other/Library/Keychains/login.keychain-db",
              "/users/OTHER/library/preferences/", "/var/root", "/var/root/Library/Preferences",
              "/var/root/Library/Keychains/x", "/private/var/root", "/private/var/root/Library",
              "/private/var/root/Library/Preferences", "/private/var/root/Library/Keychains"] {
        #expect(throws: SafetyViolation.forbiddenLocation, "\(p)") { try SafetyGuard.validatedPath(p, home: home) }
        #expect(throws: SafetyViolation.forbiddenLocation, "\(p)") { try SafetyGuard.validatedPath(p, home: "/nonexistent-home") }
    }
}
@Test func splitsComponentsOnUnicodeScalars() {
    // "/" 뒤에 결합 문자가 오면 Swift에서는 한 Character가 된다. 커널은 바이트 0x2F에서 나누므로 구분자로 봐야 한다.
    #expect(throws: SafetyViolation.containsParentReference) { try SafetyGuard.validatedPath("/Applications/AhnLab/../\u{301}x", home: home) }
    #expect(throws: SafetyViolation.protectedData) { try SafetyGuard.validatedPath("/Users/tester/Library/Preferences/NPKI/\u{301}x", home: home) }
    #expect(throws: SafetyViolation.protectedData) { try SafetyGuard.validatedPath("/Users/other/Library/Preferences/NPKI/\u{301}x", home: "/nonexistent-home") }
    #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath("/System/\u{301}x", home: home) }
}
@Test func allowsCatalogStylePathUnderHomeWithAnyHome() throws {
    let p = "/Users/tester/Library/Application Support/AhnLab"
    #expect(try SafetyGuard.validatedPath(p, home: home) == p)
    #expect(try SafetyGuard.validatedPath(p, home: "/nonexistent-home") == p)
}
@Test func foldsCaseLikeAPFS() {
    // 이 맥의 APFS는 `ſ`(U+017F)를 `s`로, `ﬆ`(U+FB06)를 `st`로 접어서 같은 이름으로 연다. lowercased()로는 놓친다.
    let cases: [(tricky: String, ascii: String, violation: SafetyViolation)] = [
        ("/Users/tester/Library/Preferenceſ/NPKI", "/Users/tester/Library/Preferences/NPKI", .protectedData),
        ("/Users/tester/Library/Preferenceſ", "/Users/tester/Library/Preferences", .forbiddenLocation),
        ("/Applicationſ", "/Applications", .forbiddenLocation),
        ("/ſystem/Library/Foo", "/System/Library/Foo", .forbiddenLocation),
        ("/Uſers/other/Library/Preferences", "/Users/other/Library/Preferences", .forbiddenLocation),
        ("/Sy\u{FB06}em/Library/Foo", "/System/Library/Foo", .forbiddenLocation),
        ("/Users/tester/Library/Preferences/NP\u{212A}I", "/Users/tester/Library/Preferences/NPKI", .protectedData),
        ("/Library/\u{212A}eychains/System.keychain", "/Library/Keychains/System.keychain", .forbiddenLocation),
    ]
    for c in cases {
        #expect(throws: c.violation, "\(c.ascii)") { try SafetyGuard.validatedPath(c.ascii, home: home) }
        #expect(throws: c.violation, "\(c.tricky.debugDescription)") { try SafetyGuard.validatedPath(c.tricky, home: home) }
    }
}
@Test func foldsHomeComponentsToo() {
    // home이 /Users 밖에 있으면 home으로만 막는 경로가 있다. path와 home을 같은 방식으로 접어야 한다.
    #expect(throws: SafetyViolation.forbiddenLocation) {
        try SafetyGuard.validatedPath("/opt/homes/teſter/Library/Application Support", home: "/opt/homes/tester")
    }
    #expect(throws: SafetyViolation.forbiddenLocation) {
        try SafetyGuard.validatedPath("/opt/homes/tester/Library/Application Support", home: "/opt/homes/teſter")
    }
}
@Test func findsGlobCharacterFollowedByCombiningMark() {
    // `*` 뒤에 결합 문자가 오면 Swift에서는 한 Character가 된다. 스칼라 단위로 찾아야 한다.
    #expect(throws: SafetyViolation.containsGlob) { try SafetyGuard.validatedPath("/Applications/Ahn*\u{301}Lab", home: home) }
}
@Test func rejectsVolumesAndOtherSystemFolders() {
    // rm -rf로 마운트 지점을 지우면 마운트된 볼륨 안까지 내려간다. /Volumes 아래는 모두 막는다.
    for p in ["/Volumes", "/Volumes/Macintosh HD", "/volumes/Backup/Applications/AhnLab", "/Volumeſ/x",
              "/Library/Preferences", "/Library/Extensions", "/Library/Frameworks", "/Library/PrivilegedHelperTools",
              "/private/etc", "/private/var/db", "/cores", "/dev", "/Network",
              "/library/privilegedhelpertools/", "/PRIVATE/VAR/DB", "/Library/Preferenceſ"] {
        #expect(throws: SafetyViolation.forbiddenLocation, "\(p.debugDescription)") { try SafetyGuard.validatedPath(p, home: home) }
    }
}
@Test func rejectsPathsWithFewerThanTwoComponents() {
    for p in ["/", "//", "/foo", "/AhnLab", "/IPinside.app"] {
        #expect(throws: SafetyViolation.forbiddenLocation, "\(p)") { try SafetyGuard.validatedPath(p, home: home) }
    }
}
