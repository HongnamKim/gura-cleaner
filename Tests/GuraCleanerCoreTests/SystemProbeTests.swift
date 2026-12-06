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
@Test func trustedSHA1sNilOnGarbage() throws {
    #expect(SecurityOutputParser.trustedSHA1s(exportedPlist: Data("x".utf8)) == nil)
    let noList = try PropertyListSerialization.data(fromPropertyList: ["trustVersion": 1], format: .xml, options: 0)
    #expect(SecurityOutputParser.trustedSHA1s(exportedPlist: noList) == nil)
}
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

private func exportedTrustList(_ sha1s: [String]) throws -> Data {
    let list = Dictionary(uniqueKeysWithValues: sha1s.map { ($0, [String: Any]()) })
    return try PropertyListSerialization.data(fromPropertyList: ["trustList": list, "trustVersion": 1], format: .xml, options: 0)
}

@Test func failedTrustExportMarksEveryCertificateTrustedInThatDomain() throws {
    // 신뢰 목록을 읽지 못한 영역에서는 모든 인증서를 신뢰된 것으로 본다. 모른 채 인증서만 지우면 신뢰 설정이 숨은 채 남는다.
    let empty = try exportedTrustList([])
    let known = SecurityCLICertificateSource.trustList(exportStatus: 0, exported: empty)
    let failures = [
        SecurityCLICertificateSource.trustList(exportStatus: 1, exported: empty),        // 내보내기 실패
        SecurityCLICertificateSource.trustList(exportStatus: 0, exported: nil),          // 파일이 없음
        SecurityCLICertificateSource.trustList(exportStatus: 0, exported: Data("x".utf8)), // plist가 아님
    ]
    for failed in failures {
        #expect(failed == nil)
        let admin = SecurityCLICertificateSource.certificate(der: fixture("test-leaf"), keychain: .system,
                                                             adminTrustList: failed, userTrustList: known)
        #expect(admin?.adminTrusted == true); #expect(admin?.userTrusted == false)
        let user = SecurityCLICertificateSource.certificate(der: fixture("test-leaf"), keychain: .system,
                                                            adminTrustList: known, userTrustList: failed)
        #expect(user?.adminTrusted == false); #expect(user?.userTrusted == true)
    }
}

@Test func successfulTrustExportMarksOnlyListedCertificates() throws {
    let caSHA1 = try ca().sha1
    #expect(SecurityCLICertificateSource.trustList(exportStatus: 0, exported: try exportedTrustList([])) == [])
    let list = SecurityCLICertificateSource.trustList(exportStatus: 0, exported: try exportedTrustList([caSHA1.lowercased()]))
    #expect(list == [caSHA1])
    let caCert = SecurityCLICertificateSource.certificate(der: fixture("test-ca"), keychain: .system,
                                                          adminTrustList: list, userTrustList: list)
    let leafCert = SecurityCLICertificateSource.certificate(der: fixture("test-leaf"), keychain: .system,
                                                            adminTrustList: list, userTrustList: list)
    #expect(caCert?.adminTrusted == true); #expect(caCert?.userTrusted == true)
    #expect(leafCert?.adminTrusted == false); #expect(leafCert?.userTrusted == false)
}
