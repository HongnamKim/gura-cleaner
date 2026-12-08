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
}
