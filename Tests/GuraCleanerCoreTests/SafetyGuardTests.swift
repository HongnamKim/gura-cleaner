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
