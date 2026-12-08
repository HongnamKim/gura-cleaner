import Testing
import Foundation
@testable import GuraCleanerCore

private let astxCert = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "A", count: 40),
                            adminTrusted: true, notBefore: Date(timeIntervalSince1970: 1796200566))

@Test func pathShowsTildeForHome() {
    #expect(FoundItem.path("/Users/tester/Library/Application Support/AhnLab").displayText(home: "/Users/tester") == "~/Library/Application Support/AhnLab")
}
@Test func certificateShowsNameDateAndTrust() {
    #expect(FoundItem.certificate(astxCert).displayText(home: "/Users/tester", timeZone: TimeZone(identifier: "UTC")!)
            == "인증서 ASTxLocalCA · 발급일 2026-12-02 · 시스템 신뢰됨")
}
@Test func serviceProcessReceiptTexts() {
    #expect(FoundItem.launchdService(.init(label: "com.astx.firewall.Daemon", domain: .system, plistPath: nil)).displayText(home: "/h") == "백그라운드 서비스 com.astx.firewall.Daemon")
    #expect(FoundItem.process(.init(pid: 7, executablePath: "/a/b")).displayText(home: "/h") == "실행 중인 프로그램 /a/b (PID 7)")
    #expect(FoundItem.receipt("com.x.pkg").displayText(home: "/h") == "설치 기록 com.x.pkg")
}
@Test func firewallProxyAndUncheckedTexts() {
    #expect(FoundItem.firewallApp("/Applications/AhnLab/ASTx/astxAgent.app").displayText(home: "/h")
            == "방화벽 예외 /Applications/AhnLab/ASTx/astxAgent.app")
    #expect(FoundItem.proxyBypass(ProxyBypassFinding(service: "Wi-Fi", entry: "lx.astxsvc.com", currentExceptions: [])).displayText(home: "/h")
            == "프록시 예외 lx.astxsvc.com (Wi-Fi)")
    #expect(FoundItem.uncheckedPath("/private/var/root/.AnySign4PC").displayText(home: "/h")
            == "/private/var/root/.AnySign4PC (관리자 전용 위치라 미리 확인할 수 없음, 있으면 지움)")
}
