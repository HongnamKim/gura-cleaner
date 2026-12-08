import Foundation
import Testing
@testable import GuraCleanerCore

private func planned(_ index: Int, _ step: RemovalStep) -> PlannedStep {
    PlannedStep(index: index, programID: "t", item: .path("/x"), step: step)
}

/// 스크립트를 임시 파일로 써서 현재 사용자 권한의 /bin/sh로 실행하고 stdout을 돌려준다.
private func runAsUser(_ script: String) throws -> String {
    let file = tempDir() + "/script.sh"
    try script.write(toFile: file, atomically: true, encoding: .utf8)
    return CommandRunner.run("/bin/sh", [file]).stdout
}

private func tempDir() -> String {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("gura-script-\(UUID().uuidString)")
    try! FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url.path
}

@Test func shellQuoteEscapesSingleQuotes() {
    #expect(ScriptBuilder.shellQuote("a'b") == "'a'\\''b'")
    #expect(ScriptBuilder.shellQuote("/Library/Application Support/x") == "'/Library/Application Support/x'")
}
@Test func plannerOrdersStepsPerProgram() throws {
    let cert = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "A", count: 40), adminTrusted: true)
    let r = ScanResult(program: Catalog.programs[0], items: [
        .launchdService(.init(label: "com.astx.firewall.Daemon", domain: .system, plistPath: nil)),
        .launchdService(.init(label: "com.astx.firewall.Agent", domain: .user, plistPath: nil)),
        .process(.init(pid: 87240, executablePath: "/Applications/AhnLab/ASTx/astxd")),
        .path("/Applications/AhnLab"), .certificate(cert)])
    let steps = try RemovalPlanner(home: "/Users/tester", uid: 501, resolveSymlinks: { $0 }).plan([r])
    #expect(steps.map(\.step) == [.bootout(target: "system/com.astx.firewall.Daemon"), .bootout(target: "gui/501/com.astx.firewall.Agent"),
        .killProcess(pid: 87240, executablePath: "/Applications/AhnLab/ASTx/astxd"), .deletePath("/Applications/AhnLab"),
        .removeTrust(der: cert.der, admin: true), .deleteCertificate(sha1: cert.sha1, keychainPath: "/Library/Keychains/System.keychain")])
    #expect(steps.map(\.index) == Array(0...5))
}
@Test func plannerRejectsPathWhoseParentResolvesIntoNPKI() {
    let planner = RemovalPlanner(home: "/Users/tester", uid: 501,
                                 resolveSymlinks: { $0 == "/Applications/Evil" ? "/Users/tester/Library/Preferences/NPKI" : $0 })
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Applications/Evil/yessign")])
    #expect(throws: SafetyViolation.protectedData) { try planner.plan([r]) }
}
@Test func runnerSplit() {
    #expect(RemovalStep.removeTrust(der: Data(), admin: true).runner == .trustSettings)
    #expect(RemovalStep.removeTrust(der: Data(), admin: false).runner == .trustSettings)
    #expect(RemovalStep.deleteCertificate(sha1: "A", keychainPath: "/Users/t/Library/Keychains/login.keychain-db").runner == .userScript)
    #expect(RemovalStep.deleteCertificate(sha1: "A", keychainPath: "/Library/Keychains/System.keychain").runner == .rootScript)
    #expect(RemovalStep.deletePath("/Applications/AhnLab").runner == .rootScript)
}
@Test func scriptHasHeaderQuotedStepsAndExit() throws {
    let s = try ScriptBuilder.script(for: [planned(0, .deletePath("/Library/Application Support/ahnlab"))])
    #expect(s.hasPrefix("#!/bin/sh\nset -u\n")); #expect(s.hasSuffix("exit 0\n"))
    #expect(s.contains("step 0 /bin/rm -rfx -- '/Library/Application Support/ahnlab'\n"))
}
@Test func scriptHasNoTilde() throws {          // Review Focus 3
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Users/tester/Library/Application Support/AhnLab")])
    let steps = try RemovalPlanner(home: "/Users/tester", uid: 501, resolveSymlinks: { $0 }).plan([r])
    #expect(!(try ScriptBuilder.script(for: steps)).contains("~"))
}
@Test func scriptRejectsInvalidValues() {
    #expect(throws: ScriptBuildError.self) { try ScriptBuilder.script(for: [planned(0, .deleteCertificate(sha1: "ABC; rm -rf /", keychainPath: "/Library/Keychains/System.keychain"))]) }
    #expect(throws: ScriptBuildError.self) { try ScriptBuilder.script(for: [planned(0, .bootout(target: "system/a b"))]) }
    #expect(throws: SafetyViolation.self) { try ScriptBuilder.script(for: [planned(0, .deletePath("/"))]) }
    #expect(throws: ScriptBuildError.self) { try ScriptBuilder.script(for: [planned(0, .removeTrust(der: Data(), admin: true))]) }   // 스크립트 단계가 아님
}
@Test func scriptExecutesAgainstTempFiles() throws {   // Review Focus 1, 3
    let dir = tempDir()                                // 실제 /private/var/folders/... 아래
    let odd = dir + "/it's $HOME `x` 공백.txt", link = dir + "/broken.plist", keep = dir + "/keep.txt"
    FileManager.default.createFile(atPath: odd, contents: Data()); FileManager.default.createFile(atPath: keep, contents: Data())
    try FileManager.default.createSymbolicLink(atPath: link, withDestinationPath: "/nonexistent")
    let r = ScanResult(program: Catalog.programs[0], items: [.path(odd), .path(link)])
    let steps = try RemovalPlanner(home: "/Users/tester", uid: getuid()).plan([r])
    let out = try runAsUser(try ScriptBuilder.script(for: steps))
    #expect(ResultParser.parse(out, expected: [0, 1]) == [0: .succeeded, 1: .succeeded])
    #expect(!FileManager.default.fileExists(atPath: odd)); #expect((try? FileManager.default.attributesOfItem(atPath: link)) == nil)
    #expect(FileManager.default.fileExists(atPath: keep))
}
@Test func scriptDeletesDirectoryTreeOnSameVolume() throws {
    // rm -x는 마운트 지점을 넘지 않을 뿐, 같은 볼륨의 폴더는 하위(깨진 심볼릭 링크 포함)까지 지운다.
    let tree = tempDir() + "/tree"
    try FileManager.default.createDirectory(atPath: tree + "/sub", withIntermediateDirectories: true)
    FileManager.default.createFile(atPath: tree + "/sub/file", contents: Data())
    try FileManager.default.createSymbolicLink(atPath: tree + "/sub/broken", withDestinationPath: "/nonexistent")
    let r = ScanResult(program: Catalog.programs[0], items: [.path(tree)])
    let steps = try RemovalPlanner(home: "/Users/tester", uid: getuid()).plan([r])
    let out = try runAsUser(try ScriptBuilder.script(for: steps))
    #expect(ResultParser.parse(out, expected: [0]) == [0: .succeeded])
    #expect(!FileManager.default.fileExists(atPath: tree))
}
@Test func killexactOnlyKillsMatchingExecutable() throws {
    let p = Process(); p.executableURL = URL(fileURLWithPath: "/bin/sleep"); p.arguments = ["30"]; try p.run()
    _ = try runAsUser(try ScriptBuilder.script(for: [planned(0, .killProcess(pid: p.processIdentifier, executablePath: "/bin/not-sleep"))]))
    #expect(p.isRunning)
    _ = try runAsUser(try ScriptBuilder.script(for: [planned(0, .killProcess(pid: p.processIdentifier, executablePath: "/bin/sleep"))]))
    p.waitUntilExit(); #expect(p.terminationReason == .uncaughtSignal)
}
@Test func bootoutOfMissingServiceCountsAsSuccess() throws {
    let out = try runAsUser(try ScriptBuilder.script(for: [planned(0, .bootout(target: "gui/\(getuid())/io.github.hongnamkim.guracleaner.nonexistent"))]))
    #expect(ResultParser.parse(out, expected: [0]) == [0: .succeeded])
}
@Test func parseResults() {
    #expect(ResultParser.parse("RESULT\t0\tok\nnoise\nRESULT\t2\tfail\tPermission denied\n", expected: [0, 1, 2])
            == [0: .succeeded, 1: .failed("실행되지 않음"), 2: .failed("Permission denied")])
}

// 아래는 브리프 테스트를 보완한다.

@Test func shellQuoteRoundTripsThroughShell() throws {
    // "'" 뒤에 결합 문자가 오면 Swift에서는 한 Character가 된다. 바이트 단위로도 그대로 돌아와야 한다.
    for value in ["a'b", "'\u{301}", "it's $HOME `x` \\ \"q\" $(id) 공백", "-n", ""] {
        let out = try runAsUser("printf '%s' \(ScriptBuilder.shellQuote(value))\n")
        #expect(Array(out.utf8) == Array(value.utf8), "\(value.debugDescription)")
    }
}

@Test func scriptQuotesEveryValue() throws {
    let s = try ScriptBuilder.script(for: [
        planned(0, .bootout(target: "gui/501/com.astx.firewall.Agent")),
        planned(1, .killProcess(pid: 87240, executablePath: "/Applications/AhnLab/ASTx/astxd")),
        planned(2, .deleteCertificate(sha1: String(repeating: "A", count: 40), keychainPath: "/Users/t/Library/Keychains/login.keychain-db")),
        planned(3, .forgetReceipt("com.ahnlab.astx.pkg")),
    ])
    #expect(s.contains("\nstep 0 bootout 'gui/501/com.astx.firewall.Agent'\n"))
    #expect(s.contains("\nstep 1 killexact '87240' '/Applications/AhnLab/ASTx/astxd'\n"))
    #expect(s.contains("\nstep 2 /usr/bin/security delete-certificate -Z '\(String(repeating: "A", count: 40))' '/Users/t/Library/Keychains/login.keychain-db'\n"))
    #expect(s.contains("\nstep 3 /usr/sbin/pkgutil --forget 'com.ahnlab.astx.pkg'\nexit 0\n"))
}
@Test func scriptRejectsOtherInvalidValues() {
    let sha1 = String(repeating: "A", count: 40)
    let bad: [RemovalStep] = [
        .bootout(target: "user/501/a"), .bootout(target: "gui/x/a"), .bootout(target: "system/"),
        .killProcess(pid: 1, executablePath: "/bin/sleep"), .killProcess(pid: 0, executablePath: "/bin/sleep"),
        .killProcess(pid: 500, executablePath: "sleep"),
        .deleteCertificate(sha1: sha1.lowercased(), keychainPath: "/Library/Keychains/System.keychain"),
        .deleteCertificate(sha1: String(repeating: "A", count: 39), keychainPath: "/Library/Keychains/System.keychain"),
        .deleteCertificate(sha1: sha1, keychainPath: "login.keychain-db"),
        .forgetReceipt("a b"), .forgetReceipt(""), .forgetReceipt("a;b"),
        .deletePath("~/Library/Application Support/AhnLab"),   // 정규화되지 않은 경로(계획기를 거치지 않음)
        .deletePath("/Applications/AhnLab/"),
    ]
    for step in bad {
        #expect(throws: ScriptBuildError.self, "\(step)") { try ScriptBuilder.script(for: [planned(0, step)]) }
    }
}
@Test func scriptRejectsControlCharacters() {
    // 줄바꿈이 들어가면 killexact의 grep -xF가 여러 패턴으로 나뉘어 아무 프로세스나 맞는다고 판단한다.
    // NUL이 들어가면 /bin/sh가 스크립트 전체를 실행하지 않는다.
    let bad: [RemovalStep] = [
        .killProcess(pid: 500, executablePath: "/bin/not-sleep\nn/usr/lib/dyld"),
        .deletePath("/Applications/AhnLab\u{0}"),
        .deletePath("/Applications/Ahn\nLab"),
        .deleteCertificate(sha1: String(repeating: "A", count: 40), keychainPath: "/Library/Keychains/System.keychain\r"),
    ]
    for step in bad {
        #expect(throws: ScriptBuildError.self, "\(step)") { try ScriptBuilder.script(for: [planned(0, step)]) }
    }
}
@Test func parseIgnoresMalformedAndUnexpectedLines() {
    let out = "RESULT\t+0\tok\nRESULT\t1\tok\textra\nRESULT\t2\tbogus\nRESULT\t3\tfail\nRESULT\t9\tok\nresult\t4\tok\nRESULT\t5\tok\n"
    #expect(ResultParser.parse(out, expected: [0, 1, 2, 3, 4, 5]) == [
        0: .failed("실행되지 않음"), 1: .failed("실행되지 않음"), 2: .failed("실행되지 않음"),
        3: .failed("실행되지 않음"), 4: .failed("실행되지 않음"), 5: .succeeded,
    ])
}
@Test func scriptRejectsHomeAncestorsOfNPKI() {
    // 스크립트는 home을 모른 채 다시 검증한다. 그래도 NPKI를 품은 상위 폴더는 막혀야 한다.
    for p in ["/Users/tester/Library/Preferences", "/Users/tester", "/Users/tester/Library"] {
        #expect(throws: SafetyViolation.forbiddenLocation, "\(p)") { try ScriptBuilder.script(for: [planned(0, .deletePath(p))]) }
    }
}
@Test func plannerSplitsParentOnScalars() {
    // "/" 뒤에 결합 문자가 와도 부모 폴더는 /Applications/Evil이다. 그 링크를 풀어서 검증해야 한다.
    let planner = RemovalPlanner(home: "/Users/tester", uid: 501,
                                 resolveSymlinks: { $0 == "/Applications/Evil" ? "/Users/tester/Library/Preferences/NPKI" : $0 })
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Applications/Evil/\u{301}x")])
    #expect(throws: SafetyViolation.protectedData) { try planner.plan([r]) }
}

// 프록시 예외는 네트워크 서비스마다 목록 전체를 다시 쓴다. 여러 프로그램이 같은 서비스를 건드려도 한 번만 쓰고,
// 모든 서비스 내리기·프로세스 종료 뒤(맨 끝)에 쓴다. 서비스가 살아 있으면 자기 항목을 다시 넣을 수 있기 때문이다.
// 공백으로 합쳐진 항목(Veraport 버그)은 나눠서 되돌리고, 내장 목록 값만 뺀다(2026-12-08 소유자 결정).
@Test func plannerRewritesEachProxyServiceOnceAtTheEnd() throws {
    let current = ["*.local 169.254/16 lx.astxsvc.com", "127.0.0.1:21300", "localhost", "lx.astxsvc.com"]
    let astx = ScanResult(program: Catalog.programs[0], items: [
        .launchdService(.init(label: "com.astx.firewall.Daemon", domain: .system, plistPath: nil)),
        .firewallApp("/Applications/AhnLab/ASTx/astxAgent.app"),
        .proxyBypass(ProxyBypassFinding(service: "Wi-Fi", entry: "lx.astxsvc.com", currentExceptions: current)),
        .path("/Applications/AhnLab/ASTx")])
    let ipinside = ScanResult(program: Catalog.programs[2], items: [
        .proxyBypass(ProxyBypassFinding(service: "Wi-Fi", entry: "127.0.0.1:21300", currentExceptions: current)),
        .path("/Applications/IPinside.app")])
    let steps = try RemovalPlanner(home: "/Users/tester", uid: 501, resolveSymlinks: { $0 }).plan([astx, ipinside])
    #expect(steps.map(\.step) == [
        .bootout(target: "system/com.astx.firewall.Daemon"),
        .removeFirewallApp("/Applications/AhnLab/ASTx/astxAgent.app"),
        .deletePath("/Applications/AhnLab/ASTx"),
        .deletePath("/Applications/IPinside.app"),
        .setProxyBypass(service: "Wi-Fi", entries: ["*.local", "169.254/16", "localhost"]),
    ])
    #expect(steps.map(\.index) == Array(0...4))
}
@Test func plannerClearsProxyListWhenNothingElseRemains() throws {
    let r = ScanResult(program: Catalog.programs[0], items: [
        .proxyBypass(ProxyBypassFinding(service: "Wi-Fi", entry: "lx.astxsvc.com", currentExceptions: ["lx.astxsvc.com"]))])
    let steps = try RemovalPlanner(home: "/Users/tester", uid: 501, resolveSymlinks: { $0 }).plan([r])
    #expect(steps.map(\.step) == [.setProxyBypass(service: "Wi-Fi", entries: [])])
}
@Test func plannerDeletesUncheckedPathLikeAnyPath() throws {
    let r = ScanResult(program: Catalog.programs[3], items: [.uncheckedPath("/private/var/root/.AnySign4PC")])
    let steps = try RemovalPlanner(home: "/Users/tester", uid: 501, resolveSymlinks: { $0 }).plan([r])
    #expect(steps.map(\.step) == [.deletePath("/private/var/root/.AnySign4PC")])
}
@Test func plannerRejectsUncheckedPathInProtectedLocation() {
    let r = ScanResult(program: Catalog.programs[3], items: [.uncheckedPath("/private/var/root/Library/Preferences/NPKI")])
    #expect(throws: SafetyViolation.self) { try RemovalPlanner(home: "/Users/tester", uid: 501, resolveSymlinks: { $0 }).plan([r]) }
}
@Test func scriptCommandsForFirewallAndProxy() throws {
    let s = try ScriptBuilder.script(for: [
        planned(0, .removeFirewallApp("/Applications/AhnLab/ASTx/astxAgent.app")),
        planned(1, .setProxyBypass(service: "USB 10/100/1000 LAN", entries: ["*.local", "169.254/16"])),
        planned(2, .setProxyBypass(service: "Wi-Fi", entries: [])),
    ])
    #expect(s.contains("step 0 /usr/libexec/ApplicationFirewall/socketfilterfw --remove '/Applications/AhnLab/ASTx/astxAgent.app'\n"))
    #expect(s.contains("step 1 /usr/sbin/networksetup -setproxybypassdomains 'USB 10/100/1000 LAN' '*.local' '169.254/16'\n"))
    #expect(s.contains("step 2 /usr/sbin/networksetup -setproxybypassdomains 'Wi-Fi' Empty\n"))
}
// networksetup은 인자 하나를 항목 하나로 쓰고, "Empty"는 목록 비우기로, "-"로 시작하는 값은 옵션으로 읽을 수 있다.
@Test func scriptRejectsUnsafeProxyAndFirewallValues() {
    for entries in [["-x"], ["a b"], [""], ["Empty"], ["empty"], ["a\tb"]] {
        #expect(throws: ScriptBuildError.self) { try ScriptBuilder.script(for: [planned(0, .setProxyBypass(service: "Wi-Fi", entries: entries))]) }
    }
    for service in ["", "-setairportpower"] {
        #expect(throws: ScriptBuildError.self) { try ScriptBuilder.script(for: [planned(0, .setProxyBypass(service: service, entries: ["a"]))]) }
    }
    #expect(throws: ScriptBuildError.self) { try ScriptBuilder.script(for: [planned(0, .removeFirewallApp("Applications/x.app"))]) }
}
