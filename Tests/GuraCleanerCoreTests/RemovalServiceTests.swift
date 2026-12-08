import Foundation
import Security
import Testing
@testable import GuraCleanerCore

/// 받은 스크립트를 기록하고, `step N ` 줄마다 RESULT 줄을 돌려준다.
private final class FakeRunner: ScriptRunner, @unchecked Sendable {
    private let failing: [Int: String]
    private let throwing: ScriptRunnerError?
    private(set) var scripts: [String] = []

    init(failing: [Int: String] = [:], throwing: ScriptRunnerError? = nil) {
        self.failing = failing; self.throwing = throwing
    }

    func run(script: String) async throws -> String {
        scripts.append(script)
        if let throwing { throw throwing }
        let indexes = script.split(separator: "\n").compactMap { line -> Int? in
            guard line.hasPrefix("step ") else { return nil }
            return Int(line.split(separator: " ")[1])
        }
        return indexes.map { n in
            failing[n].map { "RESULT\t\(n)\tfail\t\($0)" } ?? "RESULT\t\(n)\tok"
        }.joined(separator: "\n") + "\n"
    }
}

/// 호출마다 admin 값을 기록한다.
private final class FakeTrustEditor: TrustSettingsEditor, @unchecked Sendable {
    private let throwing: TrustEditError?
    private(set) var calls: [Bool] = []

    init(throwing: TrustEditError? = nil) { self.throwing = throwing }

    func removeTrust(der: Data, admin: Bool) throws {
        calls.append(admin)
        if let throwing { throw throwing }
    }
}

private func service(admin: FakeRunner, user: FakeRunner, trust: FakeTrustEditor = FakeTrustEditor(),
                     rescan: @escaping @Sendable ([SecurityProgram]) -> [ScanResult]) -> RemovalService {
    RemovalService(planner: RemovalPlanner(home: "/Users/tester", uid: 501, resolveSymlinks: { $0 }),
                   rescan: rescan, trustEditor: trust, adminRunner: admin, userRunner: user)
}

private func pathResult(_ p: String) -> ScanResult {
    ScanResult(program: Catalog.programs[0], items: [.path(p)])
}

@Test func cancelledPasswordDeletesNothing() async {      // Review Focus 4
    let user = FakeRunner()
    let svc = service(admin: FakeRunner(throwing: .cancelled), user: user, rescan: { _ in [] })
    await #expect(throws: ScriptRunnerError.cancelled) { try await svc.remove([pathResult("/Applications/AhnLab")]) }
    #expect(user.scripts.isEmpty)
}
@Test func cancelledTrustDialogDeletesNothing() async {   // Review Focus 4
    let admin = FakeRunner(), user = FakeRunner()
    let cert = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "A", count: 40), adminTrusted: true)
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Applications/AhnLab"), .certificate(cert)])
    let svc = service(admin: admin, user: user, trust: FakeTrustEditor(throwing: .cancelled), rescan: { _ in [] })
    await #expect(throws: ScriptRunnerError.cancelled) { try await svc.remove([r]) }
    #expect(admin.scripts.isEmpty); #expect(user.scripts.isEmpty)
}
@Test func allStepsSucceedAndCleanRescanGivesRemoved() async throws {
    let cert = info(subject: caDN, issuer: caDN, sha1: String(repeating: "B", count: 40),
                    keychain: .login(path: "/Users/tester/Library/Keychains/login.keychain-db"), userTrusted: true)
    let user = FakeRunner(), trust = FakeTrustEditor()
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Applications/AhnLab"), .certificate(cert)])
    let report = try await service(admin: FakeRunner(), user: user, trust: trust, rescan: { _ in [] }).remove([r])
    #expect(report.programs[0].removed == r.items); #expect(report.programs[0].failed.isEmpty)
    #expect(trust.calls == [false]); #expect(user.scripts.count == 1); #expect(user.scripts[0].contains("delete-certificate -Z '"))
}
@Test func failedStepIsReportedWithMessage() async throws {
    let report = try await service(admin: FakeRunner(failing: [0: "Operation not permitted"]), user: FakeRunner(), rescan: { _ in [] })
        .remove([pathResult("/Applications/AhnLab")])
    #expect(report.programs[0].failed == [FailedItem(item: .path("/Applications/AhnLab"), reason: "Operation not permitted")])
    #expect(report.programs[0].removed.isEmpty)
}
@Test func stillPresentAfterRemoval() async throws {       // Review Focus 5
    let respawned = FoundItem.process(RunningProcess(pid: 999, executablePath: "/Applications/AhnLab/ASTx/astxd"))
    let r = pathResult("/Applications/AhnLab")
    let report = try await service(admin: FakeRunner(), user: FakeRunner(),
        rescan: { _ in [ScanResult(program: r.program, items: [.path("/Applications/AhnLab"), respawned])] }).remove([r])
    #expect(Set(report.programs[0].failed) == [FailedItem(item: .path("/Applications/AhnLab"), reason: "삭제 후에도 남아 있음"),
                                               FailedItem(item: respawned, reason: "삭제 후에도 남아 있음")])
    #expect(report.programs[0].removed.isEmpty)
}
@Test func failedTrustRemovalKeepsCertificate() async throws {   // 숨은 신뢰 항목이 남지 않게
    let cert = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "C", count: 40), adminTrusted: true)
    let admin = FakeRunner()
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Applications/AhnLab"), .certificate(cert)])
    let report = try await service(admin: admin, user: FakeRunner(), trust: FakeTrustEditor(throwing: .failed("거부됨")),
        rescan: { _ in [ScanResult(program: r.program, items: [.certificate(cert)])] }).remove([r])
    #expect(!admin.scripts[0].contains("delete-certificate"))
    #expect(report.programs[0].failed == [FailedItem(item: .certificate(cert), reason: "거부됨")])
    #expect(report.programs[0].removed == [.path("/Applications/AhnLab")])
}
@Test func trustEditorMapsStatus() {
    #expect(SecurityTrustSettingsEditor.error(for: errSecSuccess) == nil)
    #expect(SecurityTrustSettingsEditor.error(for: errSecItemNotFound) == nil)
    #expect(SecurityTrustSettingsEditor.error(for: OSStatus(errAuthorizationCanceled)) == .cancelled)
    guard case .failed = SecurityTrustSettingsEditor.error(for: errSecAuthFailed) else { Issue.record("expected .failed"); return }
}
@Test func adminRunnerMapsCancel() {
    #expect(AdminAppleScriptRunner.error(status: 1, stderr: "7:133: execution error: 사용자가 취소함. (-128)") == .cancelled)
    #expect(AdminAppleScriptRunner.error(status: 1, stderr: "0:94: execution error: User canceled. (-128)") == .cancelled)
    #expect(AdminAppleScriptRunner.error(status: 1, stderr: "boom") == .failed("boom"))
}
@Test func userShellRunnerReturnsStdout() async throws { #expect(try await UserShellRunner().run(script: "echo hi") == "hi\n") }

// 아래는 브리프의 공통 규칙과 컨트롤러 결정을 확인하는 추가 테스트다.

@Test func userShellRunnerFailsWithStderr() async {
    await #expect(throws: ScriptRunnerError.failed("oops\n")) { try await UserShellRunner().run(script: "echo oops >&2; exit 3") }
}
@Test func scriptFileLivesInPrivateFolderRemovedAfterRun() async throws {
    let out = try await UserShellRunner().run(script: #"d=$(/usr/bin/dirname "$0"); /usr/bin/stat -f %Lp "$d"; echo "$d"; /usr/bin/basename "$0""#)
    let lines = out.split(separator: "\n").map(String.init)
    #expect(lines.count == 3)
    #expect(lines[0] == "700")
    #expect(lines[1].hasPrefix(FileManager.default.temporaryDirectory.appendingPathComponent("gura-cleaner-").path))
    #expect(lines[2] == "run.sh")
    #expect(!FileManager.default.fileExists(atPath: lines[1]))
}
@Test func emptyFailureMessageBecomesUnknownError() async throws {
    let report = try await service(admin: FakeRunner(failing: [0: ""]), user: FakeRunner(), rescan: { _ in [] })
        .remove([pathResult("/Applications/AhnLab")])
    #expect(report.programs[0].failed == [FailedItem(item: .path("/Applications/AhnLab"), reason: "알 수 없는 오류")])
}
@Test func failedUserScriptFailsAllUserSteps() async throws {
    let cert = info(subject: caDN, issuer: caDN, sha1: String(repeating: "B", count: 40),
                    keychain: .login(path: "/Users/tester/Library/Keychains/login.keychain-db"))
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Applications/AhnLab"), .certificate(cert)])
    let report = try await service(admin: FakeRunner(), user: FakeRunner(throwing: .failed("키체인 잠김")), rescan: { _ in [] }).remove([r])
    #expect(report.programs[0].failed == [FailedItem(item: .certificate(cert), reason: "키체인 잠김")])
    #expect(report.programs[0].removed == [.path("/Applications/AhnLab")])
}
@Test func noScriptStepsLeftSkipsRunners() async throws {   // 지울 것이 없으면 비밀번호 창을 띄우지 않는다
    let cert = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "C", count: 40), adminTrusted: true)
    let admin = FakeRunner(), user = FakeRunner()
    let r = ScanResult(program: Catalog.programs[0], items: [.certificate(cert)])
    let report = try await service(admin: admin, user: user, trust: FakeTrustEditor(throwing: .failed("거부됨")),
        rescan: { _ in [r] }).remove([r])
    #expect(admin.scripts.isEmpty); #expect(user.scripts.isEmpty)
    #expect(report.programs[0].failed == [FailedItem(item: .certificate(cert), reason: "거부됨")])
}
@Test func invalidScriptValueStopsBeforeTrustDialog() async {
    let cert = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "A", count: 40), adminTrusted: true)
    let admin = FakeRunner(), trust = FakeTrustEditor()
    let r = ScanResult(program: Catalog.programs[0], items: [.certificate(cert), .process(RunningProcess(pid: 1, executablePath: "/sbin/launchd"))])
    await #expect(throws: ScriptBuildError.self) {
        try await service(admin: admin, user: FakeRunner(), trust: trust, rescan: { _ in [] }).remove([r])
    }
    #expect(trust.calls.isEmpty); #expect(admin.scripts.isEmpty)
}
@Test func certificateLeftWithoutTrustIsNotReportedRemoved() async throws {   // 신뢰를 지우면 다시 검사한 인증서의 신뢰 값이 바뀐다
    let cert = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "E", count: 40), adminTrusted: true)
    let untrusted = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "E", count: 40))
    let r = ScanResult(program: Catalog.programs[0], items: [.certificate(cert)])
    let report = try await service(admin: FakeRunner(), user: FakeRunner(),
        rescan: { _ in [ScanResult(program: r.program, items: [.certificate(untrusted)])] }).remove([r])
    #expect(report.programs[0].removed.isEmpty)
    #expect(report.programs[0].failed == [FailedItem(item: .certificate(untrusted), reason: "삭제 후에도 남아 있음")])
}
@Test func respawnedPlannedProcessIsNotReportedRemoved() async throws {   // Review Focus 5: 다시 실행되면 PID가 바뀐다
    let original = FoundItem.process(RunningProcess(pid: 100, executablePath: "/Applications/AhnLab/ASTx/astxd"))
    let respawned = FoundItem.process(RunningProcess(pid: 999, executablePath: "/Applications/AhnLab/ASTx/astxd"))
    let r = ScanResult(program: Catalog.programs[0], items: [original])
    let report = try await service(admin: FakeRunner(), user: FakeRunner(),
        rescan: { _ in [ScanResult(program: r.program, items: [respawned])] }).remove([r])
    #expect(report.programs[0].removed.isEmpty)
    #expect(report.programs[0].failed == [FailedItem(item: respawned, reason: "삭제 후에도 남아 있음")])
}
@Test func plannedProcessesSharingAPathAreEachReportedOnce() async throws {
    let p100 = FoundItem.process(RunningProcess(pid: 100, executablePath: "/Applications/AhnLab/ASTx/astxd"))
    let p101 = FoundItem.process(RunningProcess(pid: 101, executablePath: "/Applications/AhnLab/ASTx/astxd"))
    let p999 = FoundItem.process(RunningProcess(pid: 999, executablePath: "/Applications/AhnLab/ASTx/astxd"))
    let r = ScanResult(program: Catalog.programs[0], items: [p100, p101])
    // 둘 다 사라졌고 101의 단계만 실패: 100은 removed, 101은 단계 메시지로 failed
    let gone = try await service(admin: FakeRunner(failing: [1: "x"]), user: FakeRunner(), rescan: { _ in [] }).remove([r])
    #expect(gone.programs[0].removed == [p100]); #expect(gone.programs[0].failed == [FailedItem(item: p101, reason: "x")])
    // 다시 뜬 프로세스 하나와 둘 다 맞으면: removed는 비고, 다시 뜬 프로세스가 한 번만 나온다
    let back = try await service(admin: FakeRunner(failing: [1: "x"]), user: FakeRunner(),
        rescan: { _ in [ScanResult(program: r.program, items: [p999])] }).remove([r])
    #expect(back.programs[0].removed.isEmpty); #expect(back.programs[0].failed.map(\.item) == [p999])
}

// root 홈처럼 사용자 권한으로 볼 수 없는 위치는 다시 검사해도 판단할 수 없으므로, 그 단계의 결과로만 판단한다.
@Test func uncheckedPathIsJudgedByItsStepOnly() async throws {
    let unchecked = FoundItem.uncheckedPath("/private/var/root/.AnySign4PC")
    let program = Catalog.programs[3]
    let r = ScanResult(program: program, items: [.path("/Applications/SoftForum"), unchecked])
    let svc = service(admin: FakeRunner(), user: FakeRunner(),
                      rescan: { _ in [ScanResult(program: program, items: [.path("/Applications/SoftForum"), unchecked])] })
    let report = try await svc.remove([r])
    #expect(report.programs[0].removed == [unchecked])
    #expect(report.programs[0].failed.map(\.item) == [.path("/Applications/SoftForum")])
}
// 프록시 항목은 다시 검사하면 목록 전체(currentExceptions)가 바뀌어 있다. 서비스와 값으로 같은 항목인지 본다.
@Test func remainingProxyEntryIsReportedOnceAsFailed() async throws {
    let before = FoundItem.proxyBypass(ProxyBypassFinding(service: "Wi-Fi", entry: "lx.astxsvc.com", currentExceptions: ["lx.astxsvc.com"]))
    let after = FoundItem.proxyBypass(ProxyBypassFinding(service: "Wi-Fi", entry: "lx.astxsvc.com", currentExceptions: ["*.local", "lx.astxsvc.com"]))
    let program = Catalog.programs[0]
    let svc = service(admin: FakeRunner(), user: FakeRunner(), rescan: { _ in [ScanResult(program: program, items: [after])] })
    let report = try await svc.remove([ScanResult(program: program, items: [before])])
    #expect(report.programs[0].removed.isEmpty)
    #expect(report.programs[0].failed.map(\.item) == [after])
}
