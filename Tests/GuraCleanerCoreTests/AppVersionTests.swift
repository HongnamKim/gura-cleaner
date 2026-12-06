import Testing
@testable import GuraCleanerCore

@Test func versionOrdering() {
    #expect(AppVersion("0.10.0")! > AppVersion("0.9.0")!)
    #expect(AppVersion("v0.2.0") == AppVersion("0.2.0"))
    #expect(AppVersion("0.2") == AppVersion("0.2.0"))
    #expect(Set([AppVersion("0.2")!, AppVersion("0.2.0")!]).count == 1)
    #expect(AppVersion("0.2.0")!.description == "0.2.0")
}

@Test func rejectsPrereleaseTag() {
    for s in ["0.2.0-beta", "", "a.b", "1..2", "-1.0", "1.2.3.4.5"] {
        #expect(AppVersion(s) == nil, "\(s)")
    }
}
