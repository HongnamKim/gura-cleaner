import Testing
import Foundation
@testable import GuraCleanerCore

@Test func pemBlocksIgnoresHashLines() throws {
    let text = "SHA-256 hash: 00\nSHA-1 hash: 11\n" + pem(fixture("test-ca")) + "SHA-1 hash: 22\n" + pem(fixture("test-leaf"))
    #expect(SecurityOutputParser.pemBlocks(text) == [fixture("test-ca"), fixture("test-leaf")])
}
@Test func trustedSHA1sReadsTrustListKeysUppercased() throws {
    let plist = try PropertyListSerialization.data(fromPropertyList: ["trustList": ["86f6117f7fb9db79b7e05530b3a9eee70b872d93": [String: Any]()], "trustVersion": 1], format: .xml, options: 0)
    #expect(SecurityOutputParser.trustedSHA1s(exportedPlist: plist) == ["86F6117F7FB9DB79B7E05530B3A9EEE70B872D93"])
}
@Test func trustedSHA1sEmptyOnGarbage() { #expect(SecurityOutputParser.trustedSHA1s(exportedPlist: Data("x".utf8)).isEmpty) }
@Test func libprocListsOwnProcess() {
    #expect(LibprocProcessLister().runningProcesses().contains { $0.pid == getpid() && !$0.executablePath.isEmpty })
}
@Test func launchctlProbeFalseForUnknownLabel() {
    #expect(!LaunchctlProbe(uid: getuid()).isLoaded(LaunchdService(label: "io.github.hongnamkim.guracleaner.nonexistent", domain: .system, plistPath: nil)))
}
@Test func libprocListsFreshChildProcess() throws {
    let child = Process()
    child.executableURL = URL(fileURLWithPath: "/bin/sleep")
    child.arguments = ["30"]
    try child.run()
    defer { child.terminate(); child.waitUntilExit() }
    #expect(LibprocProcessLister().runningProcesses().contains(RunningProcess(pid: child.processIdentifier, executablePath: "/bin/sleep")))
}
