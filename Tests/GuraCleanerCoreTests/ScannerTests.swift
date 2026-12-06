import Foundation
import Testing
@testable import GuraCleanerCore

struct FakeProcesses: ProcessLister {
    let list: [RunningProcess]
    init(_ list: [RunningProcess] = []) { self.list = list }
    func runningProcesses() -> [RunningProcess] { list }
}
struct FakeLaunchd: LaunchdProbe {
    let loaded: Set<String>
    init(loaded: Set<String> = []) { self.loaded = loaded }
    func isLoaded(_ service: LaunchdService) -> Bool { loaded.contains(service.label) }
}
struct FakeCerts: CertificateSource {
    let list: [CertificateInfo]
    init(_ list: [CertificateInfo] = []) { self.list = list }
    func certificates() -> [CertificateInfo] { list }
}
struct FakeReceipts: ReceiptSource {
    let ids: Set<String>
    init(_ ids: Set<String> = []) { self.ids = ids }
    func installedReceiptIDs() -> Set<String> { ids }
}

struct ScannerTests {
    let root: String

    init() {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("gura-scan-" + UUID().uuidString).path
        try! FileManager.default.createDirectory(atPath: root, withIntermediateDirectories: true)
    }

    func make(_ relPath: String) {
        try! FileManager.default.createDirectory(atPath: root + relPath, withIntermediateDirectories: true)
    }

    func scanner(processes: FakeProcesses = FakeProcesses(), launchd: FakeLaunchd = FakeLaunchd(),
                 certs: FakeCerts = FakeCerts(), receipts: FakeReceipts = FakeReceipts()) -> GuraCleanerCore.Scanner {
        GuraCleanerCore.Scanner(home: "/Users/tester", fileSystem: LocalFileSystem(root: root), processes: processes,
                launchd: launchd, certificates: certs, receipts: receipts)
    }

    @Test func emptySystemFindsNothing() { #expect(scanner().scan(Catalog.programs).isEmpty) }

    @Test func findsProgramFromPathOnly() {
        make("/Applications/AhnLab/ASTx")
        let r = scanner().scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["ahnlab-astx"])
        #expect(r[0].items == [.path("/Applications/AhnLab/ASTx")])
    }

    // 안랩 상위 폴더는 V3·EPP 등 다른 안랩 제품과 함께 쓴다(ASTx 공식 설치 파일의 실행 파일에 적힌 경로, 2026-12-07 확인).
    // 이 폴더들만 있으면 ASTx로 보지 않고, 지울 대상에도 넣지 않는다.
    @Test func sharedAhnLabFoldersAreNotTakenForASTx() {
        make("/Applications/AhnLab/V3")
        make("/Library/Application Support/ahnlab/v3mac")
        make("/Library/Application Support/ahnlab/.{0D02314D-EC55-4D53-95FD-41183118B518}")
        make("/Users/tester/Library/Application Support/AhnLab/V3")
        #expect(scanner().scan(Catalog.programs).isEmpty)
    }

    @Test func astxSupportFolderInsideSharedFolderIsFound() {
        make("/Library/Application Support/AhnLab/ASTx")
        make("/Library/Application Support/AhnLab/v3mac")
        #expect(scanner().scan(Catalog.programs)[0].items == [.path("/Library/Application Support/AhnLab/ASTx")])
    }

    @Test func brokenSymlinkIsFound() throws {
        make("/Library/LaunchAgents")
        try FileManager.default.createSymbolicLink(
            atPath: root + "/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist",
            withDestinationPath: "/nonexistent/x.plist")
        let items = scanner().scan(Catalog.programs).first { $0.program.id == "initech-crosswebex" }!.items
        #expect(items.contains(.path("/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist")))
        #expect(items.contains { if case .launchdService(let s) = $0 { s.label == "com.initech.INISAFECrossWebEXSvc" } else { false } })
    }

    @Test func tildePathsUseHome() {
        make("/Users/tester/Library/Application Support/AhnLab/ASTx")
        #expect(scanner().scan(Catalog.programs)[0].items == [.path("/Users/tester/Library/Application Support/AhnLab/ASTx")])
    }

    @Test func loadedServiceWithoutPlistIsFound() {
        let r = scanner(launchd: FakeLaunchd(loaded: ["com.ahnlab.astx.astxUpdate"])).scan(Catalog.programs)
        #expect(r[0].items == [.launchdService(LaunchdService(label: "com.ahnlab.astx.astxUpdate", domain: .system, plistPath: nil))])
    }

    @Test func processMatchesExactExecutablePathOnly() {
        let procs = [RunningProcess(pid: 10, executablePath: "/Applications/AhnLab/ASTx/astxd"),
                     RunningProcess(pid: 11, executablePath: "/Applications/AhnLab/ASTx/astxd-other"),
                     RunningProcess(pid: 12, executablePath: "/tmp/astxd")]
        #expect(scanner(processes: FakeProcesses(procs)).scan(Catalog.programs)[0].items == [.process(procs[0])])
    }

    @Test func certificateOnlyProgramListed() {
        let c = info(subject: DistinguishedName(cn: "Softforum Application Root Authority"),
                     issuer: DistinguishedName(cn: "Softforum Application Root Authority"),
                     sha1: "6249E16CCBA1F20770CF86EFC594501240574558")
        let r = scanner(certs: FakeCerts([c])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["softforum-anysign"])
        #expect(r[0].items == [.certificate(c)])
    }

    // 공식 설치 파일(ASTx.pkg)의 하위 패키지 3개가 남기는 설치 기록(2026-12-07 확인).
    @Test func astxReceiptsAreFound() throws {
        let ids: Set = ["com.ahnlab.astxagent.pkg", "com.ahnlab.astxd.pkg", "com.ahnlab.astx.AhnLab.pkg"]
        let r = scanner(receipts: FakeReceipts(ids.union(["com.ahnlab.v3.pkg"]))).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["ahnlab-astx"])
        #expect(Set(try #require(r.first).items) == Set(ids.map { FoundItem.receipt($0) }))
    }

    // 예전 ASTx의 공용 루트. 지금 ASTx 실행 파일이 이 지문으로 지운다(2026-12-07 공식 설치 파일에서 확인).
    @Test func oldSharedASTxRootIsFoundBySHA1() {
        let dn = DistinguishedName(cn: "ASTxRoot2")
        let old = info(subject: dn, issuer: dn, sha1: "E6E5C1EB1E19E4F89A0C37DDCDA50C8B6EDDDD8F")
        let sameNameOtherKey = info(subject: dn, issuer: dn, sha1: String(repeating: "E", count: 40))
        let r = scanner(certs: FakeCerts([old, sameNameOtherKey])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["ahnlab-astx"])
        #expect(r.first?.items == [.certificate(old)])
    }

    @Test func protectedPathInCatalogIsNeverReported() {
        make("/Users/tester/Library/Preferences/NPKI")
        let evil = SecurityProgram(id: "evil", name: "e", vendor: "e", summary: "e", launchdServices: [],
                                   processPaths: [], paths: ["~/Library/Preferences/NPKI"],
                                   certificates: [], receiptIDs: [])
        #expect(scanner().scan([evil]).isEmpty)
    }
}
