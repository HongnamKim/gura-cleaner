import Testing
import Foundation
@testable import GuraCleanerCore

private let resA = ScanResult(program: Catalog.programs[0], items: [.path("/a")])
private let resB = ScanResult(program: Catalog.programs[2], items: [.path("/b")])
private let reportA = RemovalReport(programs: [ProgramReport(program: Catalog.programs[0], removed: [.path("/a")], failed: [])])
private let emptyReport = RemovalReport(programs: [])

@Test @MainActor func rescanSelectsEverythingFound() async {
    let m = AppModel(scan: { [resA, resB] }, remove: { _ in emptyReport }); await m.rescan()
    #expect(m.phase == .ready); #expect(m.selectedIDs == [resA.id, resB.id])
}
@Test @MainActor func emptyScanCannotRemove() async {
    let m = AppModel(scan: { [] }, remove: { _ in emptyReport }); await m.rescan()
    #expect(m.results.isEmpty); #expect(!m.canRemove); m.requestRemoval(); #expect(m.phase == .ready)
}
@Test @MainActor func confirmRemovesOnlySelected() async {
    let got = Box<[ScanResult]>()
    let m = AppModel(scan: { [resA, resB] }, remove: { got.value = $0; return reportA })
    await m.rescan(); m.selectedIDs = [resB.id]; m.requestRemoval(); #expect(m.phase == .confirming)
    await m.confirmRemoval(); #expect(got.value == [resB]); #expect(m.phase == .finished(reportA))
}
@Test @MainActor func cancelledPasswordReturnsToReady() async {
    let count = Box(0)
    let m = AppModel(scan: { count.value += 1; return [resA] }, remove: { _ in throw ScriptRunnerError.cancelled })
    await m.rescan(); m.requestRemoval(); await m.confirmRemoval(); #expect(m.phase == .ready); #expect(count.value == 2)
}
@Test @MainActor func trustPromptCountCountsSelectedTrustSettings() async {
    let both = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "D", count: 40), adminTrusted: true, userTrusted: true)
    let r = ScanResult(program: Catalog.programs[0], items: [.certificate(both)])
    let m = AppModel(scan: { [r, resB] }, remove: { _ in emptyReport }); await m.rescan()
    #expect(m.trustPromptCount == 2); m.selectedIDs = [resB.id]; #expect(m.trustPromptCount == 0)
}
@Test @MainActor func otherErrorShowsFailed() async {
    let m = AppModel(scan: { [resA] }, remove: { _ in throw ScriptRunnerError.failed("x") })
    await m.rescan(); m.requestRemoval(); await m.confirmRemoval()
    guard case .failed(let msg) = m.phase else { Issue.record("not failed"); return }; #expect(msg.contains("x"))
}
@Test @MainActor func finishAndRescanRefreshes() async {
    let count = Box(0)
    let m = AppModel(scan: { count.value += 1; return [] }, remove: { _ in reportA })
    await m.rescan(); await m.finishAndRescan(); #expect(count.value == 2); #expect(m.phase == .ready)
}
@Test @MainActor func cannotQuitWhileRemoving() async {
    // 제거 중에 앱이 끝나면 관리자 암호 창의 osascript가 남아, 암호를 넣는 순간 root 스크립트가 실행된다.
    let model = Box<AppModel?>(nil), quitDuringRemoval = Box<Bool?>(nil)
    let m = AppModel(scan: { [resA] }, remove: { _ in quitDuringRemoval.value = await model.value?.canQuit; return reportA })
    model.value = m
    #expect(m.canQuit); await m.rescan(); #expect(m.canQuit)
    m.requestRemoval(); #expect(m.canQuit)
    await m.confirmRemoval(); #expect(quitDuringRemoval.value == false); #expect(m.canQuit)
}
