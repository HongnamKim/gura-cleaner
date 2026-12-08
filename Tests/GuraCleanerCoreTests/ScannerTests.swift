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
struct FakeFirewall: FirewallSource {
    let apps: [String]
    init(_ apps: [String] = []) { self.apps = apps }
    func allowedApps() -> [String] { apps }
}
struct FakeProxy: ProxySource {
    let list: [NetworkServiceProxy]
    init(_ list: [NetworkServiceProxy] = []) { self.list = list }
    func services() -> [NetworkServiceProxy] { list }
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
                 certs: FakeCerts = FakeCerts(), receipts: FakeReceipts = FakeReceipts(),
                 firewall: FakeFirewall = FakeFirewall(), proxy: FakeProxy = FakeProxy()) -> GuraCleanerCore.Scanner {
        GuraCleanerCore.Scanner(home: "/Users/tester", fileSystem: LocalFileSystem(root: root), processes: processes,
                launchd: launchd, certificates: certs, receipts: receipts, firewall: firewall, proxy: proxy)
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

    // CrossWeb EX 루트 CA는 설치할 때마다 CertGen이 새로 만든다(2026-12-08 가상 맥 두 대에서 지문이 서로 달랐다).
    // 그래서 지문이 아니라 DN 전체 일치 + 자체 서명으로 찾아야 다른 맥에서도 잡힌다.
    @Test func crossWebEXRootIsFoundByFullDNOnAnyMac() {
        let dn = DistinguishedName(cn: "Initech Root Authority - CrossWeb EX", o: "INITECH", ou: "PKI_DEV", c: "kr")
        let generated = info(subject: dn, issuer: dn, sha1: "1195A004725FB0B2EBCF1BDCB3D488F98731622D")
        let r = scanner(certs: FakeCerts([generated])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["initech-crosswebex"])
        #expect(r.first?.items == [.certificate(generated)])
    }

    // 2026-12-08 가상 맥에 공식 설치 파일(CrossWebEX_3.3.3.3.pkg)로 설치했을 때 생긴 흔적.
    @Test func crossWebEXInstallLeftoversAreFound() {
        let paths = ["/Library/Application Support/iniLINE/CrossWebEX",
                     "/Library/Application Support/iniLINE/CrossEX/crosswebex",
                     "/Library/Frameworks/CrossWebEXFramework.framework",
                     "/Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json",
                     "/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json"]
        paths.forEach(make)
        let r = scanner(receipts: FakeReceipts(["kr.co.initech.pkg.CrossWebEX"])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["initech-crosswebex"])
        #expect(r.first?.items == paths.map { .path($0) } + [.receipt("kr.co.initech.pkg.CrossWebEX")])
    }

    // iniLINE/CrossEX 상위 폴더는 TouchEn nxKey가 설치하는 CrossEX와 함께 쓴다. CrossWeb EX 것은 하위 crosswebex뿐이다.
    @Test func sharedCrossEXFoldersAreNotTakenForCrossWebEX() {
        make("/Library/Application Support/iniLINE/CrossEX/crossex")
        make("/Library/Application Support/iniLINE/CrossEX/touchenex")
        #expect(scanner().scan(Catalog.programs).map(\.program.id) == ["raon-touchenex", "iniline-crossex-service"])
    }

    // CrossWeb EX는 설치할 때 KISA 루트 인증서를 공동인증서 폴더에 복사한다(2026-12-08 실측). 그래도 그 폴더는 지우지 않는다.
    @Test func npkiFolderFilledByCrossWebEXIsNotTouched() {
        make("/Users/tester/Library/Preferences/NPKI/KISA")
        #expect(scanner().scan(Catalog.programs).isEmpty)
    }

    // 2026-12-08 가상 맥에 공식 설치 파일(anysign4pc_mac_universal.pkg 1.1.5.3)로 설치했을 때 생긴 흔적.
    // 새 루트 Hancom With Root Authority는 설치 두 번 모두 같은 지문이라 고정 인증서다.
    @Test func anySignDaemonNewRootAndReceiptAreFound() {
        let plist = "/Library/LaunchDaemons/com.softforum.anysign.plist"
        make("/Applications/SoftForum"); make(plist)
        let dn = DistinguishedName(cn: "Hancom With Root Authority", o: "Hancom With Inc.",
                                   ou: "Research and development office", c: "KR")
        let root = info(subject: dn, issuer: dn, sha1: "D4E067B2944B7E098A5A7B4ABCADE95B4705435A")
        let daemon = RunningProcess(pid: 40, executablePath: "/Applications/SoftForum/AnySign4PC.app/Contents/MacOS/AnySign.ex")
        let r = scanner(processes: FakeProcesses([daemon]), certs: FakeCerts([root]),
                        receipts: FakeReceipts(["com.softforum.anysign4pc"])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["softforum-anysign"])
        #expect(r.first?.items == [
            .launchdService(LaunchdService(label: "com.softforum.anysign", domain: .system, plistPath: plist)),
            .process(daemon), .path("/Applications/SoftForum"), .path(plist),
            .certificate(root), .receipt("com.softforum.anysign4pc"),
        ])
    }

    // ASTx는 설치할 때 macOS 방화벽에 astxAgent.app 예외를 넣고, 모든 네트워크 서비스의 프록시 예외에 lx.astxsvc.com을 넣는다
    // (2026-12-08 가상 맥 실측). Veraport가 나중에 깔리면 기존 항목을 공백으로 이어 한 항목으로 합친다.
    @Test func astxFirewallAndProxyExceptionsAreFound() {
        let agent = "/Applications/AhnLab/ASTx/astxAgent.app"
        let wifi = NetworkServiceProxy(service: "Wi-Fi", exceptions: ["*.local", "169.254/16", "lx.astxsvc.com"])
        let lan = NetworkServiceProxy(service: "USB 10/100/1000 LAN", exceptions: ["*.local 169.254/16 lx.astxsvc.com", "127.0.0.1:16105"])
        let bridge = NetworkServiceProxy(service: "Thunderbolt Bridge", exceptions: ["*.local", "169.254/16"])
        let r = scanner(firewall: FakeFirewall(["/usr/libexec/remoted", agent]), proxy: FakeProxy([wifi, lan, bridge])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["ahnlab-astx", "wizvera-veraport"])
        #expect(r.first?.items == [
            .firewallApp(agent),
            .proxyBypass(ProxyBypassFinding(service: "Wi-Fi", entry: "lx.astxsvc.com", currentExceptions: wifi.exceptions)),
            .proxyBypass(ProxyBypassFinding(service: "USB 10/100/1000 LAN", entry: "lx.astxsvc.com", currentExceptions: lan.exceptions)),
        ])
    }

    // localhost는 사용자가 직접 넣었을 수도 있어서, AnySign의 다른 흔적이 함께 있을 때만 AnySign 흔적으로 본다(2026-12-08 소유자 결정).
    @Test func anySignLocalhostProxyNeedsOtherTraces() {
        let wifi = NetworkServiceProxy(service: "Wi-Fi", exceptions: ["*.local", "localhost"])
        #expect(scanner(proxy: FakeProxy([wifi])).scan(Catalog.programs).isEmpty)
        make("/Applications/SoftForum")
        #expect(scanner(proxy: FakeProxy([wifi])).scan(Catalog.programs).first?.items == [
            .proxyBypass(ProxyBypassFinding(service: "Wi-Fi", entry: "localhost", currentExceptions: wifi.exceptions)),
            .path("/Applications/SoftForum"),
        ])
    }

    // 앱은 사용자 권한으로 검사하므로 root 홈(/var/root, 권한 750) 안을 볼 수 없다. 그런 위치의 흔적은
    // 같은 프로그램의 다른 흔적이 있을 때만 "확인할 수 없음, 있으면 지움"으로 넣는다(2026-12-08 소유자 결정: 설정만 지움).
    @Test func unreadableRootHomeLeftoversNeedOtherTraces() throws {
        make("/private/var/root/.AnySign4PC")
        let rootHome = root + "/private/var/root"
        try FileManager.default.setAttributes([.posixPermissions: 0o000], ofItemAtPath: rootHome)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: rootHome) }
        #expect(scanner().scan(Catalog.programs).isEmpty)
        make("/Applications/SoftForum")
        let anySign = scanner().scan(Catalog.programs).first { $0.program.id == "softforum-anysign" }
        #expect(anySign?.items == [.path("/Applications/SoftForum"),
                                   .uncheckedPath("/private/var/root/.AnySign4PC"),
                                   .uncheckedPath("/private/var/root/.npki_pkcs11.cnf")])
    }

    // 읽을 수 있는 위치라면 다른 흔적과 똑같이 실제로 있는 것만 넣는다.
    @Test func readableRootHomeLeftoversAreCheckedNormally() {
        make("/private/var/root/.AnySign4PC")
        #expect(scanner().scan(Catalog.programs).first?.items == [.path("/private/var/root/.AnySign4PC")])
    }

    // AnySign 인증서 저장소에는 인증서와 개인키가 있다. 사용자 인증서일 수 있어 지우지 않는다(2026-12-08 소유자 결정).
    @Test func anySignCertificateStoreIsNotTouched() {
        make("/private/var/root/.softforum/certstorage/user")
        #expect(scanner().scan(Catalog.programs).isEmpty)
    }
}
