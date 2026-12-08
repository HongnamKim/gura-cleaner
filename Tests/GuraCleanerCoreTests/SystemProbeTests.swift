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

// 2026-12-08 가상 맥의 `socketfilterfw --listapps` 출력(경로 뒤에 공백이 붙는다).
@Test func firewallListParsesAppPaths() {
    let output = """
    Firewall is disabled. (State = 0)
    Total number of apps = 2 
    1 : /usr/libexec/remoted 
                 (Allow incoming connections)
    2 : /Applications/AhnLab/ASTx/astxAgent.app 
                 (Allow incoming connections)
    """
    #expect(FirewallOutputParser.apps(output) == ["/usr/libexec/remoted", "/Applications/AhnLab/ASTx/astxAgent.app"])
}

// 2026-12-08 macOS 13.7.4 가상 맥의 출력. 머리글이 다르고, 번호 뒤 콜론 다음에 공백이 두 칸이며, 앱 사이에 빈 줄이 있다.
@Test func firewallListParsesMacOS13Output() {
    let output = "ALF: total number of apps = 2 \n\n1 :  /usr/libexec/remoted \n \t ( Allow incoming connections ) \n\n"
        + "2 :  /Applications/AhnLab/ASTx/astxAgent.app \n \t ( Allow incoming connections ) \n\n"
    #expect(FirewallOutputParser.apps(output) == ["/usr/libexec/remoted", "/Applications/AhnLab/ASTx/astxAgent.app"])
}
// 이 맥의 현재 네트워크 위치를 읽기만 한다. 보안 프로그램과 구라청소기가 쓰는 networksetup과 같은 이름·목록이어야 한다.
// networksetup -listallnetworkservices는 Thunderbolt 브리지 소속 "Ethernet Adapter (enN)" 같은 서비스를 숨기지만,
// 이름으로는 읽고 쓸 수 있다(2026-12-08 확인). 그래서 목록에 보이는 서비스가 모두 들어 있는지만 본다.
@Test func proxySourceMatchesNetworksetup() {
    let listed = CommandRunner.run("/usr/sbin/networksetup", ["-listallnetworkservices"]).stdout
        .split(separator: "\n").dropFirst().map { $0.hasPrefix("*") ? String($0.dropFirst()) : String($0) }
    let services = SystemConfigurationProxySource().services()
    #expect(Set(listed).isSubset(of: Set(services.map(\.service))))
    for s in services {
        let out = CommandRunner.run("/usr/sbin/networksetup", ["-getproxybypassdomains", s.service]).stdout
        let expected = out.hasPrefix("There aren't any") ? [] : out.split(separator: "\n").map(String.init)
        #expect(s.exceptions == expected, "\(s.service)")
    }
}
