import Foundation
import Testing
@testable import GuraCleanerCore

// 2026-12-08 가상 맥 실측으로 목록에 넣은 제품들(docs/notes/2026-12-08-vm-measurement.md 3장).
extension ScannerTests {
    // Veraport G3(공식 설치 파일 veraport-g3.pkg). 홈의 ~/.wizvera는 다른 위즈베라 제품과 함께 쓸 수 있어 파일만 지운다.
    @Test func veraportTracesAreFound() {
        let plist = "/Library/LaunchAgents/com.wizvera.veraport.plist"
        let files = ["/Users/tester/.wizvera/veraport.crt", "/Users/tester/.wizvera/veraport.dat",
                     "/Users/tester/.wizvera/veraport_ca.crt"]
        (["/Applications/Veraport", plist] + files).forEach(make)
        let dn = DistinguishedName(cn: "VERAPORT-CA", o: "WIZVERA", c: "KR")
        let ca = info(subject: dn, issuer: dn, sha1: "4BF45227E8E92BF54AE7156E1A47EBB2118E2A53", adminTrusted: true)
        let process = RunningProcess(pid: 50, executablePath: "/Applications/Veraport/veraport.app/Contents/MacOS/veraport")
        let wifi = NetworkServiceProxy(service: "Wi-Fi", exceptions: ["*.local 169.254/16", "127.0.0.1:16105"])
        let r = scanner(processes: FakeProcesses([process]), certs: FakeCerts([ca]),
                        receipts: FakeReceipts(["com.wizvera.vp20handler"]), proxy: FakeProxy([wifi])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["wizvera-veraport"])
        #expect(r.first?.items == [
            .launchdService(LaunchdService(label: "com.wizvera.veraport", domain: .user, plistPath: plist)),
            .process(process),
            .proxyBypass(ProxyBypassFinding(service: "Wi-Fi", entry: "127.0.0.1:16105", currentExceptions: wifi.exceptions)),
            .path("/Applications/Veraport"), .path(plist),
        ] + files.map { .path($0) } + [.certificate(ca), .receipt("com.wizvera.vp20handler")])
    }

    // Veraport 4.0.1.0(한국투자증권 veraport-g3.pkg, 2025-10 서명)은 CA와 127.0.0.1 인증서 파일을 ~/.wizvera가 아니라
    // /Library/Application Support/wizvera/veraport에 둔다. 상위 wizvera 폴더는 Delfino 등과 함께 쓴다.
    @Test func veraport4CertificateFolderIsFound() {
        let plist = "/Library/LaunchAgents/com.wizvera.veraport.plist"
        let paths = ["/Applications/Veraport", plist, "/Library/Application Support/wizvera/veraport"]
        paths.forEach(make)
        let r = scanner(receipts: FakeReceipts(["com.wizvera.vp20handler"])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["wizvera-veraport"])
        let service = LaunchdService(label: "com.wizvera.veraport", domain: .user, plistPath: plist)
        let expected: [FoundItem] = [.launchdService(service)] + paths.map { .path($0) } + [.receipt("com.wizvera.vp20handler")]
        #expect(r.first?.items == expected)
    }

    // 예전 Veraport(부산은행 NPAPI 플러그인판 위에 하나 기업 G3 2022판). 고정 루트 WIZVERA-CA-SHA2와 그 CA가 발급한
    // 127.0.0.1 인증서를 시스템 키체인에 넣는다. 하나 기업 Delfino 2023판도 같은 둘을 넣지만 Veraport 항목에서만 지운다.
    @Test func oldVeraportTracesAreFound() {
        let plist = "/Library/LaunchAgents/com.wizvera.veraport.plist"
        let paths = ["/Applications/Veraport", plist, "/Library/Internet Plug-Ins/Veraport.plugin"]
        paths.forEach(make)
        let rootDN = DistinguishedName(cn: "WIZVERA-CA-SHA2", o: "WIZVERA", c: "KR")
        let root = info(subject: rootDN, issuer: rootDN, sha1: "9DE8690DAECF18B1A4ACD2B7CEE9B35FBBA2DDC4", adminTrusted: true)
        let local = info(subject: DistinguishedName(cn: "127.0.0.1", o: "WIZVERA", ou: "Security", c: "KR"), issuer: rootDN,
                         sha1: "4B5FC928A208F9FFFBB0367EC8B3D7F60101BEEB", adminTrusted: true)
        let receipts = ["com.wizvera.veraport.veraport.vp20handler.pkg", "com.wizvera.veraport.veraport.Veraport.pkg",
                        "com.wizvera.veraport.veraport.Uninstaller.pkg"]
        let r = scanner(certs: FakeCerts([root, local]), receipts: FakeReceipts(Set(receipts))).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["wizvera-veraport"])
        let service = LaunchdService(label: "com.wizvera.veraport", domain: .user, plistPath: plist)
        let expected: [FoundItem] = [.launchdService(service)] + paths.map { .path($0) }
            + [.certificate(root), .certificate(local)] + receipts.map { .receipt($0) }
        #expect(r.first?.items == expected)
    }

    @Test func otherFilesInWizveraHomeFolderAreNotTouched() {
        make("/Users/tester/.wizvera/keysharpbiz.dat")
        #expect(scanner().scan(Catalog.programs).isEmpty)
    }

    // WizIN-Delfino G3(delfino-g3.pkg). 상위 /Library/Application Support/wizvera는 다른 위즈베라 제품과 함께 쓸 수 있다.
    @Test func delfinoTracesAreFound() {
        let plist = "/Library/LaunchAgents/com.wizvera.delfino.plist"
        let paths = ["/Applications/Delfino", plist, "/Library/Application Support/wizvera/delfino", "/Users/tester/.delfino.conf"]
        paths.forEach(make)
        let dn = DistinguishedName(cn: "DELFINO-CA", o: "WIZVERA", c: "KR")
        let ca = info(subject: dn, issuer: dn, sha1: "9F2A27D58A86835B67C131405728816D8E5492B0", adminTrusted: true)
        let process = RunningProcess(pid: 51, executablePath: "/Applications/Delfino/delfino.app/Contents/MacOS/delfino")
        let r = scanner(processes: FakeProcesses([process]), certs: FakeCerts([ca]),
                        receipts: FakeReceipts(["com.wizvera.delfino"])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["wizvera-delfino"])
        #expect(r.first?.items == [
            .launchdService(LaunchdService(label: "com.wizvera.delfino", domain: .user, plistPath: plist)), .process(process),
        ] + paths.map { .path($0) } + [.certificate(ca), .receipt("com.wizvera.delfino")])
    }

    @Test func sharedWizveraFolderIsNotTakenForDelfino() {
        make("/Library/Application Support/wizvera/keysharpbiz")
        #expect(scanner().scan(Catalog.programs).isEmpty)
    }

    // TouchEn nxKey 설치 파일은 제작사 패키지 셋을 설치하고, 패키지마다 제거 앱이 따로 있다.
    // TouchEn EX(touchenex)와 CrossEX Service(crossex)는 다른 TouchEn nx 제품도 쓸 수 있어 따로 고르게 한다.
    @Test func touchEnNxKeyInstallIsSplitIntoItsThreeVendorPackages() {
        let daemon = "/Library/LaunchDaemons/com.raon.touchen.nxkey.plist"
        let agent = "/Library/LaunchAgents/com.raon.agent.touchen.nxkey.plist"
        let userAgent = "/Library/LaunchAgents/com.raon.touchen.UserAgent.plist"
        let nxKeyPaths = ["/Applications/TouchEn nxKey", "/Library/Application Support/raonsecure/TouchEn nxKey",
                          "/Library/Application Support/iniLINE/CrossEX/touchenex/nxkey.json",
                          "/Library/Extensions/TKVHD.kext", daemon, agent, userAgent]
        let touchEnEXPaths = ["/Applications/CrossEX/touchenex", "/Library/Application Support/iniLINE/CrossEX/touchenex",
                              "/Library/Google/Chrome/NativeMessagingHosts/kr.co.raon.touchenex.json",
                              "/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.raon.touchenex.firefox.json",
                              "/Library/Internet Plug-Ins/npraontouchenex.plugin"]
        let servicePlist = "/Users/tester/Library/LaunchAgents/kr.co.iniline.crossex-service.plist"
        let servicePaths = ["/Applications/CrossEX/crossex", "/Library/Application Support/iniLINE/CrossEX/crossex", servicePlist]
        (nxKeyPaths + touchEnEXPaths + servicePaths).forEach(make)
        let tek = "/Library/Application Support/raonsecure/TouchEn nxKey/TEK_Daemon"
        let processes = [RunningProcess(pid: 60, executablePath: tek), RunningProcess(pid: 61, executablePath: tek),
                         RunningProcess(pid: 62, executablePath: "/Library/Application Support/raonsecure/TouchEn nxKey/TEK_UserAgent.app/Contents/MacOS/TEK_UserAgent"),
                         RunningProcess(pid: 63, executablePath: "/Library/Application Support/iniLINE/CrossEX/crossex/CrossEXService")]
        let dn = DistinguishedName(cn: "iniLINE CrossEXService RootCA", o: "iniLINE Co., Ltd.", l: "Seoul", st: "Seoul", c: "KR")
        let ca = info(subject: dn, issuer: dn, sha1: "81540FCC017E052762DEB3AF6CAF7F0913CE76E8", adminTrusted: true)
        let receipts = ["com.raonsecure.pkg.nxkey", "kr.co.iniline.pkg.CrossEXPackage", "kr.co.iniline.pkg.CrossEXServicePackage"]
        let r = scanner(processes: FakeProcesses(processes), certs: FakeCerts([ca]), receipts: FakeReceipts(Set(receipts)))
            .scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["raon-touchen-nxkey", "raon-touchenex", "iniline-crossex-service"])
        #expect(r.first?.items == [
            .launchdService(LaunchdService(label: "com.raon.touchen.nxkey", domain: .system, plistPath: daemon)),
            .launchdService(LaunchdService(label: "com.raon.agent.touchen.nxkey", domain: .user, plistPath: agent)),
            .launchdService(LaunchdService(label: "com.raon.touchen.UserAgent", domain: .user, plistPath: userAgent)),
            .process(processes[0]), .process(processes[1]), .process(processes[2]),
        ] + nxKeyPaths.map { .path($0) } + [.receipt(receipts[0])])
        #expect(r.dropFirst().first?.items == touchEnEXPaths.map { .path($0) } + [.receipt(receipts[1])])
        #expect(r.last?.items == [
            .launchdService(LaunchdService(label: "kr.co.iniline.crossex-service", domain: .user,
                                           plistPath: "~/Library/LaunchAgents/kr.co.iniline.crossex-service.plist")),
            .process(processes[3]),
        ] + servicePaths.map { .path($0) } + [.certificate(ca), .receipt(receipts[2])])
    }

    // 다른 TouchEn nx 제품만 남은 맥: nxKey로 잡지 않는다.
    @Test func sharedTouchEnComponentsAloneAreNotTakenForNxKey() {
        make("/Library/Application Support/iniLINE/CrossEX/touchenex/config.json")
        make("/Library/Application Support/iniLINE/CrossEX/crossex/CrossEXService")
        #expect(scanner().scan(Catalog.programs).map(\.program.id) == ["raon-touchenex", "iniline-crossex-service"])
    }

    // 예전 CrossEX의 고정 루트. 제작사 CrossEX Service 제거 스크립트가 이 이름을 지운다. 지문은 Palant 표(조사 노트).
    @Test func legacyCrossEXRootIsFoundBySHA1() {
        let dn = DistinguishedName(cn: "iniLINE CrossEX RootCA2", o: "iniLINE Co., Ltd.", l: "Seoul", st: "Some-State", c: "KR")
        let old = info(subject: dn, issuer: dn, sha1: "DC2F16A0E1AF8FAF0D3E93EAC9ACA7315A409C79")
        let r = scanner(certs: FakeCerts([old])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["iniline-crossex-service"])
    }

    // macOS가 iCloud 암호 연결용으로 두는 폴더다. nxKey가 소유자를 바꾸지만 지우지 않는다.
    @Test func googleNativeMessagingFolderIsNeverTaken() {
        make("/Library/Google/Chrome/NativeMessagingHosts/com.apple.passwordmanager.json")
        #expect(scanner().scan(Catalog.programs).isEmpty)
    }

    // nProtect Online Security V1(nProtectOnlineSecurityV1.dmg). G3 인증서는 로그인 키체인에 있고 사용자 신뢰가 걸린다.
    @Test func nProtectTracesAreFound() {
        let daemon = "/Library/LaunchDaemons/com.nprotect.nosintgdmn.plist"
        let agent = "/Library/LaunchAgents/com.nprotect.nosmsgbox.plist"   // 밤사이 설치에서만 생겼다
        let folder = "/Applications/nProtect/nProtect Online Security V1"
        [folder, daemon, agent].forEach(make)
        let dn = DistinguishedName(cn: "INCA Internet Co., Ltd. G3", o: "INCA Internet Co., Ltd.",
                                   ou: "INCA Internet Co., Ltd. - For Authorized use only", c: "KR")
        let g3 = info(subject: dn, issuer: dn, sha1: "210153651D6F13C22A1D2D119E1120DC69DAF677",
                      keychain: .login(path: "/Users/tester/Library/Keychains/login.keychain-db"), userTrusted: true)
        let processes = [RunningProcess(pid: 70, executablePath: folder + "/nosintgdmn"),
                         RunningProcess(pid: 71, executablePath: folder + "/NOS/nosmain.app/Contents/MacOS/nosmain")]
        let receipts = ["com.nprotect.nprotectOnlineSecurityV1.20.pkg", "com.nprotect.nprotectOnlineSecurityV1.ysdmn.ixc.pkg"]
        let r = scanner(processes: FakeProcesses(processes), launchd: FakeLaunchd(loaded: ["com.nprotect.nosintgdmn"]),
                        certs: FakeCerts([g3]), receipts: FakeReceipts(Set(receipts))).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["inca-nprotect"])
        #expect(r.first?.items == [
            .launchdService(LaunchdService(label: "com.nprotect.nosintgdmn", domain: .system, plistPath: daemon)),
            .launchdService(LaunchdService(label: "com.nprotect.nosmsgbox", domain: .user, plistPath: agent)),
            .process(processes[0]), .process(processes[1]), .path(folder), .path(daemon), .path(agent), .certificate(g3),
        ] + receipts.map { .receipt($0) })
    }

    @Test func otherINCAProductsUnderNProtectFolderAreNotTouched() {
        make("/Applications/nProtect/nProtect Netizen")
        #expect(scanner().scan(Catalog.programs).isEmpty)
    }

    // MarkAny MaSafeViewer 1.0.4(건강보험 EDI MaSafeViewer.pkg).
    @Test func maSafeViewerTracesAreFound() {
        make("/Applications/MaSafeViewer.app"); make("/Applications/MDMBroker.app")
        let r = scanner(receipts: FakeReceipts(["com.markany.pkg.MaSafeViewer"])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["markany-masafeviewer"])
        #expect(r.first?.items == [.path("/Applications/MaSafeViewer.app"), .path("/Applications/MDMBroker.app"),
                                   .receipt("com.markany.pkg.MaSafeViewer")])
    }

    // IPinside LWS(홈택스 NWS_IPinsideAgent.pkg, 2025-09 서명, 2026-12-08 실측). 설치 후 스크립트가 프록시 예외 두 값을 넣는다.
    // 설치 전 스크립트가 지우는 예전 데몬, 설치 후 스크립트가 지문으로 지우는 예전 인증서도 IPinside 흔적으로 본다.
    @Test func ipinsideInstallerTracesAreFound() {
        let daemon = "/Library/LaunchDaemons/com.interezen.nwsdaemon.plist"
        let oldDaemon = "/Library/LaunchDaemons/com.nwsdeamond.launchd.plist"
        ["/Applications/IPinside.app", daemon, oldDaemon].forEach(make)
        let eth = NetworkServiceProxy(service: "Ethernet", exceptions: ["*.local", "169.254/16", "127.0.0.1:21300", "127.0.0.1:21400"])
        let oldLeaf = info(subject: DistinguishedName(cn: "127.0.0.1", o: "INTEREZEN"), issuer: DistinguishedName(cn: "INTEREZEN CA"),
                           sha1: "7A852FB3EC54541E4378F3B18DC96BA2FAE08065")
        let r = scanner(certs: FakeCerts([oldLeaf]), receipts: FakeReceipts(["com.interezen.IPinside"]), proxy: FakeProxy([eth]))
            .scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["interezen-ipinside"])
        #expect(r.first?.items == [
            .launchdService(LaunchdService(label: "com.interezen.nwsdaemon", domain: .system, plistPath: daemon)),
            .launchdService(LaunchdService(label: "com.nwsdeamond.launchd", domain: .system, plistPath: oldDaemon)),
            .proxyBypass(ProxyBypassFinding(service: "Ethernet", entry: "127.0.0.1:21300", currentExceptions: eth.exceptions)),
            .proxyBypass(ProxyBypassFinding(service: "Ethernet", entry: "127.0.0.1:21400", currentExceptions: eth.exceptions)),
            .path("/Applications/IPinside.app"), .path(daemon), .path(oldDaemon),
            .certificate(oldLeaf), .receipt("com.interezen.IPinside"),
        ])
    }

    // MagicLine4NX(홈택스 MagicLine4NX.pkg, 2023-12 서명, 2026-12-08 실측). 루트 Dreamsecurity ROOT CA는 고정 인증서다.
    // 설치 전 스크립트가 지우는 예전 홈택스판 NTSMagicLineNP도 MagicLine4NX 흔적으로 본다.
    @Test func magicLine4NXTracesAreFound() {
        let agent = "/Library/LaunchAgents/com.dreamsecurity.MagicLine4NX.plist"
        let oldAgent = "/Library/LaunchAgents/com.dreamsecurity.NTSMagicLineNP.plist"
        let paths = ["/Applications/MagicLine4NX", agent, "/Applications/NTSMagicLineNP.app", oldAgent]
        paths.forEach(make)
        let dn = DistinguishedName(cn: "Dreamsecurity ROOT CA", o: "Dreamsecurity Inc.", c: "KR")
        let root = info(subject: dn, issuer: dn, sha1: "0BAFEC00CC085C92F94FD1F2DECA2374C72EFFDA")
        let process = RunningProcess(pid: 80, executablePath: "/Applications/MagicLine4NX/MagicLine4NX.app/Contents/MacOS/MagicLine4NX")
        let r = scanner(processes: FakeProcesses([process]), certs: FakeCerts([root]),
                        receipts: FakeReceipts(["com.dreamsecurity.MagicLine4NX"])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["dreamsecurity-magicline4nx"])
        #expect(r.first?.items == [
            .launchdService(LaunchdService(label: "com.dreamsecurity.MagicLine4NX", domain: .user, plistPath: agent)),
            .launchdService(LaunchdService(label: "com.dreamsecurity.NTSMagicLineNP", domain: .user, plistPath: oldAgent)),
            .process(process),
        ] + paths.map { .path($0) } + [.certificate(root), .receipt("com.dreamsecurity.MagicLine4NX")])
    }

    // RAON K(홈택스 raonk-2018.pkg, 2017-12 서명, 2026-12-08 실측). 설치 후 스크립트가 프록시 예외 9개 값을 넣는다.
    @Test func raonKTracesAreFound() {
        let agent = "/Library/LaunchAgents/com.raonwiz.raonk.plist"
        ["/Applications/raonk", agent].forEach(make)
        let dn = DistinguishedName(cn: "RAON K CA", o: "RAONWIZ Inc.", ou: "Research and Development Division", c: "KR")
        let root = info(subject: dn, issuer: dn, sha1: "31CB54CD746ADECEEABDBE304FBD7166811C9246")
        let ports = ["47317", "47337", "47139", "47159", "57317", "57337", "57318", "57337", "57419", "57439"]
        let eth = NetworkServiceProxy(service: "Ethernet", exceptions: ["*.local", "169.254/16"] + ports.map { "127.0.0.1:" + $0 })
        let r = scanner(certs: FakeCerts([root]), receipts: FakeReceipts(["com.mygreatcompany.pkg.kuploadrelease"]),
                        proxy: FakeProxy([eth])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["raonwiz-raonk"])
        let distinct = ["47317", "47337", "47139", "47159", "57317", "57337", "57318", "57419", "57439"]
        #expect(r.first?.items == [
            .launchdService(LaunchdService(label: "com.raonwiz.raonk", domain: .user, plistPath: agent)),
        ] + distinct.map { .proxyBypass(ProxyBypassFinding(service: "Ethernet", entry: "127.0.0.1:" + $0, currentExceptions: eth.exceptions)) }
          + [.path("/Applications/raonk"), .path(agent), .certificate(root), .receipt("com.mygreatcompany.pkg.kuploadrelease")])
    }

    // AhnLab Online Security 방화벽(aosfirewall.dmg, 2017-08 서명, 2026-12-08 실측). 상위 AhnLab 폴더는 ASTx와 함께 쓴다.
    // 사용자 홈의 두 경로는 제작사 제거 앱이 지우는 경로다.
    // 에이전트는 설치 후 스크립트가 `sudo -u $USER launchctl load`로 올린다. 명령줄 설치에서는 $USER가 root라
    // 재시동 전까지 시스템 영역에 올라가 있다(2026-12-08 가상 맥 제거 검증에서 확인). 그래서 두 영역에서 모두 내린다.
    @Test func aosFirewallTracesAreFound() {
        let daemon = "/Library/LaunchDaemons/com.aos.firewalld.plist"
        let agent = "/Library/LaunchAgents/com.aos.firewallAgent.plist"
        let paths = ["/Applications/AhnLab/ASP/Firewall", "/Library/Internet Plug-Ins/npaosmgr.plugin", daemon, agent,
                     "/Users/tester/Library/Application Support/AhnLab/ASP/Firewall",
                     "/Users/tester/Library/Preferences/com.ahnlab.firewallStatus.plist",
                     "/private/var/log/aos.log", "/private/var/log/aoserr.log"]
        paths.forEach(make)
        let processes = [RunningProcess(pid: 90, executablePath: "/Applications/AhnLab/ASP/Firewall/ahnlabfwd"),
                         RunningProcess(pid: 91, executablePath: "/Applications/AhnLab/ASP/Firewall/ahnlabfwAgent")]
        let receipts = ["com.ahnlab.firewall.ahnlabFirewall.com.aos.firewallAgent.pkg",
                        "com.ahnlab.firewall.ahnlabFirewall.com.aos.firewalld.pkg",
                        "com.ahnlab.firewall.ahnlabOnlineSecurityFirewall.AhnLab.pkg",
                        "com.ahnlab.firewall.ahnlabOnlineSecurityFirewall.npaosmgr.pkg",
                        "com.ahnlab.firewall.aosFirewall.integrity.pkg"]
        let r = scanner(processes: FakeProcesses(processes), receipts: FakeReceipts(Set(receipts))).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["ahnlab-aos-firewall"])
        #expect(r.first?.items == [
            .launchdService(LaunchdService(label: "com.aos.firewalld", domain: .system, plistPath: daemon)),
            .launchdService(LaunchdService(label: "com.aos.firewallAgent", domain: .user, plistPath: agent)),
            .launchdService(LaunchdService(label: "com.aos.firewallAgent", domain: .system, plistPath: agent)),
        ] + processes.map { .process($0) } + paths.map { .path($0) } + receipts.map { .receipt($0) })
    }

    @Test func astxAndAOSDoNotTakeEachOthersFolders() {
        make("/Applications/AhnLab/ASTx")
        #expect(scanner().scan(Catalog.programs).map(\.program.id) == ["ahnlab-astx"])
    }

    // KSCertRelay nx(하나은행 기업 사이트 KSCertRelay_nx_Installer.pkg, 2023-02 서명, 2026-12-08 실측).
    // 설치 파일이 CrossEX Service를 함께 설치한다. CrossEX Service와 공용 폴더(raonsecure, CrossEX/touchenex)는 이 항목에 넣지 않는다.
    @Test func ksCertRelayTracesAreFound() {
        let paths = ["/Applications/KSCertRelay", "/Library/Application Support/raonsecure/nxwirelesscert",
                     "/Library/Application Support/iniLINE/CrossEX/touchenex/nxwirelesscert.json"]
        paths.forEach(make)
        let process = RunningProcess(pid: 70, executablePath:
            "/Library/Application Support/raonsecure/nxwirelesscert/KSCertRelay.app/Contents/MacOS/KSCertRelay")
        let r = scanner(processes: FakeProcesses([process]), receipts: FakeReceipts(["com.raonsecure.KSCertRelayInstaller"]))
            .scan(Catalog.programs)
        let ks = r.first { $0.program.id == "raon-kscertrelay" }
        #expect(ks?.items == [.process(process)] + paths.map { .path($0) } + [.receipt("com.raonsecure.KSCertRelayInstaller")])
    }

    // 하나은행 개인 사이트판(2024-10 서명)은 TouchEn EX까지 함께 설치한다. 세 항목으로 나뉘고,
    // 예전 공용 루트(iniLINE CrossEX RootCA2)는 CrossEX Service 항목으로 간다.
    @Test func ksCertRelay2024InstallIsSplitIntoThreePrograms() {
        let ksPaths = ["/Applications/KSCertRelay", "/Library/Application Support/raonsecure/nxwirelesscert",
                       "/Library/Application Support/iniLINE/CrossEX/touchenex/nxwirelesscert.json"]
        let touchEnEXPaths = ["/Applications/CrossEX/touchenex", "/Library/Application Support/iniLINE/CrossEX/touchenex",
                              "/Library/Google/Chrome/NativeMessagingHosts/kr.co.raon.touchenex.json",
                              "/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.raon.touchenex.firefox.json",
                              "/Library/Internet Plug-Ins/npraontouchenex.plugin"]
        let servicePaths = ["/Applications/CrossEX/crossex", "/Library/Application Support/iniLINE/CrossEX/crossex",
                            "/Users/tester/Library/LaunchAgents/kr.co.iniline.crossex-service.plist"]
        (ksPaths + touchEnEXPaths + servicePaths).forEach(make)
        let dn = DistinguishedName(cn: "iniLINE CrossEX RootCA2", o: "iniLINE Co., Ltd.", c: "KR")
        let root = info(subject: dn, issuer: dn, sha1: "DC2F16A0E1AF8FAF0D3E93EAC9ACA7315A409C79")
        let receipts = ["com.raonsecure.KSCertRelayInstaller", "kr.co.iniline.pkg.CrossEXPackage", "kr.co.iniline.pkg.CrossEXServicePackage"]
        let r = scanner(certs: FakeCerts([root]), receipts: FakeReceipts(Set(receipts))).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["raon-touchenex", "iniline-crossex-service", "raon-kscertrelay"])
        #expect(r.first?.items == touchEnEXPaths.map { .path($0) } + [.receipt(receipts[1])])
        #expect(r.dropFirst().first?.items.contains(.certificate(root)) == true)
        #expect(r.last?.items == ksPaths.map { .path($0) } + [.receipt(receipts[0])])
    }

    // 쿠콘 iSASService(하나은행 기업 사이트 iSASService_2.7.0.pkg, 2023-09 서명, 2026-12-08 실측). 보안 프로그램은 아니지만
    // 기업뱅킹이 설치를 요구하는 조회 도구다. 실행하면 프로세스 하나가 *:35751에서 대기하고, 새 파일은 만들지 않았다.
    @Test func iSASServiceTracesAreFound() {
        make("/Applications/iSASService.app")
        let process = RunningProcess(pid: 75, executablePath: "/Applications/iSASService.app/Contents/MacOS/iSASService")
        let r = scanner(processes: FakeProcesses([process]), receipts: FakeReceipts(["com.coocon.iSASService"])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["coocon-isasservice"])
        #expect(r.first?.items == [.process(process), .path("/Applications/iSASService.app"), .receipt("com.coocon.iSASService")])
    }

    // SignKorea SKCertService(유안타증권 SKCertServiceSetup.dmg, 설치 앱 2024-02 서명, 2026-12-08 실측). pkg가 아니라 설치 앱이
    // 사용자 권한으로 넣어 설치 기록이 없다. 루트 CA는 설치마다 새로 만들어 로그인 키체인에 넣고 사용자 신뢰를 건다.
    // 127.0.0.1 인증서는 ~/Library/santiago에 파일로만 있다. santiago는 SignKorea 공용 모듈 이름이라 만든 파일만 지운다.
    @Test func skCertServiceTracesAreFound() {
        let paths = ["/Applications/SKCertService.app", "/Users/tester/Library/SKCert",
                     "/Users/tester/Library/SignKorea/SKCertSecurityService",
                     "/Users/tester/Library/santiago/configuration.Santiago",
                     "/Users/tester/Library/santiago/rootCertificate.der",
                     "/Users/tester/Library/santiago/sslCertificate.der"]
        paths.forEach(make)
        let dn = DistinguishedName(cn: "Root", o: "Personal", ou: "SignKorea NA", c: "KR")
        let root = info(subject: dn, issuer: dn, sha1: "EA71776581818CF70BB74D883CD656703F353571",
                        keychain: .login(path: "/Users/tester/Library/Keychains/login.keychain-db"), userTrusted: true)
        let process = RunningProcess(pid: 95, executablePath: "/Applications/SKCertService.app/Contents/MacOS/SKCertService")
        let r = scanner(processes: FakeProcesses([process]), certs: FakeCerts([root])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["signkorea-skcertservice"])
        #expect(r.first?.items == [.process(process)] + paths.map { .path($0) } + [.certificate(root)])
    }

    // 설치 앱이 공동인증서 폴더에 넣는 기관 루트 인증서와 다른 SignKorea 제품의 폴더는 SKCertService로 잡지 않는다.
    // 이름만 Root인 다른 자체 서명 인증서도 잡지 않는다.
    @Test func skCertServiceDoesNotTakeNPKIOrSharedSignKoreaFolders() {
        make("/Users/tester/Library/Preferences/NPKI/SignKorea/279696BEF384DC5901622423E2187BD3418D2D42_4098.der")
        make("/Users/tester/Library/SignKorea/OtherProduct")
        make("/Users/tester/Library/santiago/other.json")
        let dn = DistinguishedName(cn: "Root")
        let other = info(subject: dn, issuer: dn, sha1: "1111111111111111111111111111111111111111")
        #expect(scanner(certs: FakeCerts([other])).scan(Catalog.programs).isEmpty)
    }

    // 우리은행 www.wooribank.com/download/ASTX2/astx.dmg(2022-01 서명, 2026-12-08 실측)는 설치 기록이 하나 더 있고,
    // 에이전트를 `sudo -u $USER launchctl load`로 올린다. 명령줄 설치에서는 재시동 전까지 시스템 영역에 있으므로 두 영역에서 모두 내린다.
    @Test func astxWooriInstallerTracesAreFound() {
        let agent = "/Library/LaunchAgents/com.ahnlab.astxagent.plist"
        ["/Applications/AhnLab/ASTx", agent].forEach(make)
        let r = scanner(receipts: FakeReceipts(["com.ahnlab.astx.integrity.pkg"])).scan(Catalog.programs)
        let items = r.first { $0.program.id == "ahnlab-astx" }?.items ?? []
        #expect(items.contains(.launchdService(LaunchdService(label: "com.astx.firewall.Agent", domain: .user, plistPath: agent))))
        #expect(items.contains(.launchdService(LaunchdService(label: "com.astx.firewall.Agent", domain: .system, plistPath: agent))))
        #expect(items.contains(.receipt("com.ahnlab.astx.integrity.pkg")))
    }

    // 라온시큐어 KeySharp Biz(우리카드 KSbiz_Installer_Mac.pkg 2.2.0.3110 2024-08 서명, 국민연금 EDI 2.1.0.2961 2023-02 서명,
    // 2026-12-09 실측). 앱 폴더 이름에 판 번호가 들어간다. 설치 파일이 TouchEn EX와 CrossEX Service를 함께 설치하고,
    // CrossEX Service가 biz.json을 읽어 bizapp을 띄운다.
    @Test func keySharpBizTracesAreFound() {
        let paths = ["/Applications/KeySharp biz v2.2", "/Applications/KeySharp biz v2.1",
                     "/Library/Application Support/raonsecure/biz", "/Library/Frameworks/KSbizApp.framework",
                     "/Library/Application Support/iniLINE/CrossEX/touchenex/biz.json"]
        paths.forEach(make)
        let process = RunningProcess(pid: 100, executablePath:
            "/Library/Application Support/raonsecure/biz/bizapp.app/Contents/MacOS/bizapp")
        let r = scanner(processes: FakeProcesses([process]), receipts: FakeReceipts(["com.raonsecure.KSbiz"])).scan(Catalog.programs)
        let biz = r.first { $0.program.id == "raon-keysharpbiz" }
        #expect(biz?.items == [.process(process)] + paths.map { .path($0) } + [.receipt("com.raonsecure.KSbiz")])
    }

    // 실제 설치 상태: TouchEn EX·CrossEX Service·KeySharp Biz 세 항목으로 나뉘고, 공용 폴더(raonsecure)는 어느 항목도 잡지 않는다.
    // 예전 공용 루트(iniLINE CrossEX RootCA2)는 CrossEX Service 항목으로 간다.
    @Test func keySharpBizInstallIsSplitIntoThreePrograms() {
        let bizPaths = ["/Applications/KeySharp biz v2.2", "/Library/Application Support/raonsecure/biz",
                        "/Library/Frameworks/KSbizApp.framework", "/Library/Application Support/iniLINE/CrossEX/touchenex/biz.json"]
        let touchEnEXPaths = ["/Applications/CrossEX/touchenex", "/Library/Application Support/iniLINE/CrossEX/touchenex",
                              "/Library/Google/Chrome/NativeMessagingHosts/kr.co.raon.touchenex.json",
                              "/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.raon.touchenex.firefox.json",
                              "/Library/Internet Plug-Ins/npraontouchenex.plugin"]
        let servicePaths = ["/Applications/CrossEX/crossex", "/Library/Application Support/iniLINE/CrossEX/crossex",
                            "/Users/tester/Library/LaunchAgents/kr.co.iniline.crossex-service.plist"]
        (bizPaths + touchEnEXPaths + servicePaths).forEach(make)
        let dn = DistinguishedName(cn: "iniLINE CrossEX RootCA2", o: "iniLINE Co., Ltd.", c: "KR")
        let root = info(subject: dn, issuer: dn, sha1: "DC2F16A0E1AF8FAF0D3E93EAC9ACA7315A409C79")
        let r = scanner(certs: FakeCerts([root]), receipts: FakeReceipts(["com.raonsecure.KSbiz"])).scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["raon-touchenex", "iniline-crossex-service", "raon-keysharpbiz"])
        #expect(r.first?.items == touchEnEXPaths.map { .path($0) })
        #expect(r.dropFirst().first?.items.contains(.certificate(root)) == true)
        #expect(r.last?.items == bizPaths.map { .path($0) } + [.receipt("com.raonsecure.KSbiz")])
    }

    // 라온시큐어 TouchEn nxFirewall(우체국예금 TEFW_Installer.pkg 1.0.0.1, Zeroday Security 2020-11 서명·공증 없음, 2026-12-09 실측).
    // 인텔 전용 커널 확장을 /Library/Extensions에 복사하고 LaunchDaemon이 kextload를 부르지만, Apple 실리콘에서는 적재되지 않는다.
    // 제작사 제거 패키지는 앱 폴더만 지우고 LaunchDaemon·커널 확장·nxfirewall 폴더·설치 기록을 남기며, 자기 설치 기록을 하나 더 남긴다.
    @Test func touchEnNxFirewallTracesAreFound() {
        let plist = "/Library/LaunchDaemons/com.osxkernel.TEFWNet.plist"
        let paths = ["/Applications/raonsecure/TouchEnnxFirewall", "/Library/Extensions/TEFWNet.kext", plist,
                     "/Library/Application Support/iniLINE/CrossEX/touchenex/nxfirewall",
                     "/Library/Application Support/iniLINE/CrossEX/touchenex/nxfirewall.json"]
        paths.forEach(make)
        let receipts = ["com.raonsecure.TouchEn-nxFirewall", "com.mygreatcompany.pkg.TEFWUninstaller"]
        let r = scanner(receipts: FakeReceipts(Set(receipts))).scan(Catalog.programs)
        let fw = r.first { $0.program.id == "raon-touchen-nxfirewall" }
        #expect(fw?.items == [.launchdService(LaunchdService(label: "com.osxkernel.TEFWNet", domain: .system, plistPath: plist))]
            + paths.map { .path($0) } + receipts.map { .receipt($0) })
    }

    // 제작사 제거 패키지를 돌린 뒤 남는 것만으로도 찾는다. 공용 폴더 /Applications/raonsecure는 잡지 않는다.
    @Test func touchEnNxFirewallLeftoversAfterVendorUninstallAreFound() {
        make("/Applications/raonsecure/TouchEnnxWeb")
        ["/Library/Extensions/TEFWNet.kext", "/Library/LaunchDaemons/com.osxkernel.TEFWNet.plist"].forEach(make)
        let r = scanner().scan(Catalog.programs)
        #expect(r.map(\.program.id) == ["raon-touchen-nxfirewall"])
        #expect(r.first?.items.contains(.path("/Applications/raonsecure/TouchEnnxWeb")) == false)
    }
}
