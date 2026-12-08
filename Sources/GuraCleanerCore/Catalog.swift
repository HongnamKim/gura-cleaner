/// 내장 제거 목록. 지울 대상은 여기에 적힌 정확한 값으로만 정한다.
public enum Catalog {
    public static let programs: [SecurityProgram] = [
        SecurityProgram(
            id: "ahnlab-astx",
            name: "AhnLab Safe Transaction",
            vendor: "안랩",
            summary: "키보드·화면 해킹 방지, 개인 방화벽",
            launchdServices: [
                LaunchdService(label: "com.astx.firewall.Daemon", domain: .system,
                               plistPath: "/Library/LaunchDaemons/com.ahnlab.astxd.plist"),
                LaunchdService(label: "com.astx.firewall.Agent", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.ahnlab.astxagent.plist"),
                // 설치 후 스크립트가 `sudo -u $USER launchctl load`로 올린다. 명령줄 설치에서는 $USER가 root라
                // 재시동 전까지 시스템 영역에 있다(2026-12-08 우리은행 astx.dmg 실측). 그래서 시스템 영역에서도 내린다.
                LaunchdService(label: "com.astx.firewall.Agent", domain: .system,
                               plistPath: "/Library/LaunchAgents/com.ahnlab.astxagent.plist"),
                LaunchdService(label: "com.ahnlab.astx.astxUpdate", domain: .system, plistPath: nil),
            ],
            processPaths: [
                "/Applications/AhnLab/ASTx/astxd",
                "/Applications/AhnLab/ASTx/astxAgent.app/Contents/MacOS/astxAgent",
            ],
            // 상위 AhnLab 폴더는 V3·EPP 등 다른 안랩 제품과 함께 쓰므로 ASTx 하위 폴더만 지운다.
            paths: [
                "/Applications/AhnLab/ASTx",
                "/Library/LaunchDaemons/com.ahnlab.astxd.plist",
                "/Library/LaunchAgents/com.ahnlab.astxagent.plist",
                "/Library/Application Support/AhnLab/ASTx",
                "~/Library/Application Support/AhnLab/ASTx",
            ],
            certificates: [
                .selfSignedSubject(DistinguishedName(cn: "ASTxLocalCA", o: "AhnLab ASTx")),
                // 예전 ASTx의 공용 루트 ASTxRoot2. 지금 ASTx 실행 파일도 이 지문으로 지운다.
                .sha1("E6E5C1EB1E19E4F89A0C37DDCDA50C8B6EDDDD8F"),
            ],
            // 공식 설치 파일 ASTx.pkg의 하위 패키지 ID(2026-12-07 확인).
            // integrity는 우리은행 astx.dmg(2022-01 서명)에만 있었다.
            receiptIDs: ["com.ahnlab.astxagent.pkg", "com.ahnlab.astxd.pkg", "com.ahnlab.astx.AhnLab.pkg",
                         "com.ahnlab.astx.integrity.pkg"],
            // 설치 후 스크립트가 방화벽 예외를 넣고(socketfilterfw --add), 모든 네트워크 서비스의 프록시 예외에 값을 넣는다.
            // 제작사 제거 앱도 둘 다 지운다(2026-12-08 가상 맥 실측).
            firewallApps: ["/Applications/AhnLab/ASTx/astxAgent.app"],
            proxyBypassEntries: [ProxyBypassEntry("lx.astxsvc.com")]
        ),
        SecurityProgram(
            id: "initech-crosswebex",
            name: "INISAFE CrossWeb EX",
            vendor: "이니텍",
            summary: "공동인증서 로그인·전자서명",
            // Label과 프로세스 경로는 2026-12-08 가상 맥 실측으로 확인했다.
            launchdServices: [
                LaunchdService(label: "com.initech.INISAFECrossWebEXSvc", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist"),
            ],
            processPaths: [
                "/Applications/CrossWebEX/INISAFECrossWebEXSvc.app/Contents/MacOS/INISAFECrossWebEXSvc",
            ],
            // iniLINE/CrossEX 상위 폴더는 TouchEn nxKey의 CrossEX와 함께 쓰므로 하위 crosswebex만 지운다.
            paths: [
                "/Applications/CrossWebEX",
                "/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist",
                "/Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin",
                "/Library/Internet Plug-Ins/npinilinecrosswebex.plugin",
                "/Library/Application Support/iniLINE/CrossWebEX",
                "/Library/Application Support/iniLINE/CrossEX/crosswebex",
                "/Library/Frameworks/CrossWebEXFramework.framework",
                "/Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json",
                "/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json",
                // root로 도는 서비스의 설정 파일. 사용자 권한으로는 보이지 않아 다른 흔적이 있을 때만 지운다.
                "/private/var/root/Library/Preferences/initech.INISAFECrossWebEXSvc.plist",
            ],
            // 루트 CA는 설치할 때마다 CertGen이 새로 만든다(2026-12-08 가상 맥 두 대에서 지문이 달랐다).
            // 이 CA가 발급한 localhost 인증서는 발급 인증서 규칙으로 함께 찾는다.
            certificates: [
                .selfSignedSubject(DistinguishedName(cn: "Initech Root Authority - CrossWeb EX", o: "INITECH",
                                                     ou: "PKI_DEV", c: "kr")),
            ],
            receiptIDs: ["kr.co.initech.pkg.CrossWebEX"]
        ),
        SecurityProgram(
            id: "interezen-ipinside",
            name: "IPinside",
            vendor: "인터리젠",
            summary: "접속 단말 정보 수집(부정 거래 방지)",
            // 설치 파일(홈택스 NWS_IPinsideAgent.pkg)은 2026-12-08 가상 맥에서 실측했다.
            // com.nwsdeamond.launchd는 예전 데몬이다. 설치 전 스크립트가 이 이름으로 내리고 지운다.
            launchdServices: [
                LaunchdService(label: "com.interezen.nwsdaemon", domain: .system,
                               plistPath: "/Library/LaunchDaemons/com.interezen.nwsdaemon.plist"),
                LaunchdService(label: "com.nwsdeamond.launchd", domain: .system,
                               plistPath: "/Library/LaunchDaemons/com.nwsdeamond.launchd.plist"),
            ],
            processPaths: [
                "/Applications/IPinside.app/Contents/MacOS/NWSDaemon",
                "/Applications/IPinside.app/Contents/MacOS/IPinside",
            ],
            paths: [
                "/Applications/IPinside.app",
                "/Library/LaunchDaemons/com.interezen.nwsdaemon.plist",
                "/Library/LaunchDaemons/com.nwsdeamond.launchd.plist",
            ],
            certificates: [
                // 설치 후 스크립트가 openssl로 새로 만든다(825일).
                .selfSignedSubject(DistinguishedName(cn: "INTEREZEN CA", o: "INTEREZEN", ou: "INTEREZEN",
                                                     l: "SEOUL", st: "SEOUL", c: "KR",
                                                     email: "HJKIM@INTEREZEN.CO.KR")),
                // 설치 후 스크립트가 지문으로 지우는 예전 인증서: 127.0.0.1 인증서와 3.0.0.19의 CA.
                .sha1("7A852FB3EC54541E4378F3B18DC96BA2FAE08065"),
                .sha1("5EB9DDE604DDAC82CE7E1EB55099FE7C3FC7737D"),
            ],
            receiptIDs: ["com.interezen.IPinside"],
            // 설치 후 스크립트가 모든 네트워크 서비스에 두 값을 넣는다.
            proxyBypassEntries: [ProxyBypassEntry("127.0.0.1:21300"), ProxyBypassEntry("127.0.0.1:21400")]
        ),
        SecurityProgram(
            id: "softforum-anysign",
            name: "SoftForum (AnySign)",
            vendor: "한컴위드(구 소프트포럼)",
            summary: "전자서명·키보드 보안",
            // 데몬·새 루트·설치 기록은 2026-12-08 가상 맥 실측(AnySign4PC 1.1.5.3)으로 확인했다.
            launchdServices: [
                LaunchdService(label: "com.softforum.anysign", domain: .system,
                               plistPath: "/Library/LaunchDaemons/com.softforum.anysign.plist"),
            ],
            processPaths: [
                "/Applications/SoftForum/AnySign4PC.app/Contents/MacOS/AnySign.ex",
            ],
            paths: [
                "/Applications/SoftForum",
                "/Library/LaunchDaemons/com.softforum.anysign.plist",
                // root로 도는 데몬의 설정. 사용자 권한으로는 보이지 않아 다른 흔적이 있을 때만 지운다.
                // 같은 root 홈의 .softforum/certstorage에는 인증서와 개인키가 있어 지우지 않는다(2026-12-08 소유자 결정).
                "/private/var/root/.AnySign4PC",
                "/private/var/root/.npki_pkcs11.cnf",
            ],
            certificates: [
                .sha1("6249E16CCBA1F20770CF86EFC594501240574558"),
                .sha1("057B9535B8C2D165D65051D01228CACA4E35BC36"),
                // Hancom With Root Authority. 설치 두 번 모두 같은 지문이라 고정 인증서다.
                .sha1("D4E067B2944B7E098A5A7B4ABCADE95B4705435A"),
            ],
            receiptIDs: ["com.softforum.anysign4pc"],
            // 사용자가 직접 넣었을 수도 있는 값이라 AnySign의 다른 흔적이 있을 때만 뺀다(2026-12-08 소유자 결정).
            proxyBypassEntries: [ProxyBypassEntry("localhost", onlyWithOtherTraces: true)]
        ),
        // 아래 제품은 2026-12-08 가상 맥 실측(docs/notes/2026-12-08-vm-measurement.md 3장)으로 넣었다.
        SecurityProgram(
            id: "wizvera-veraport",
            name: "Veraport G3",
            vendor: "위즈베라",
            summary: "보안 프로그램 통합 설치",
            // plist는 앱 안의 plist를 가리키는 심볼릭 링크다.
            launchdServices: [
                LaunchdService(label: "com.wizvera.veraport", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.wizvera.veraport.plist"),
            ],
            processPaths: ["/Applications/Veraport/veraport.app/Contents/MacOS/veraport"],
            // ~/.wizvera는 다른 위즈베라 제품도 쓸 수 있어 Veraport가 만든 파일만 지운다.
            // Veraport.plugin은 예전 NPAPI 플러그인판이 넣은 번들이거나, G3 2022판이 touch로 만든 빈 파일이다.
            // 4.0.1.0(2025-10)은 인증서 파일을 wizvera/veraport에 둔다. 상위 wizvera는 Delfino 등과 함께 쓴다.
            paths: [
                "/Applications/Veraport",
                "/Library/LaunchAgents/com.wizvera.veraport.plist",
                "/Library/Internet Plug-Ins/Veraport.plugin",
                "/Library/Application Support/wizvera/veraport",
                "~/.wizvera/veraport.crt",
                "~/.wizvera/veraport.dat",
                "~/.wizvera/veraport_ca.crt",
            ],
            // 지금 판의 CA는 설치마다 새로 만든다. 이 CA가 발급한 127.0.0.1 인증서는 발급 인증서 규칙으로 함께 찾는다.
            // 예전 판(G3 2022, 하나 기업 2026-12-08 배포본)은 모든 맥에 같은 루트 WIZVERA-CA-SHA2와 127.0.0.1 인증서를
            // 시스템 키체인에 넣는다. 지금 판 설치 스크립트는 이 둘을 지우지 못한다. Delfino 2023판도 같은 둘을 넣지만
            // 한 항목에서만 지운다(CrossEX RootCA2와 같은 방식).
            certificates: [
                .selfSignedSubject(DistinguishedName(cn: "VERAPORT-CA", o: "WIZVERA", c: "KR")),
                .sha1("9DE8690DAECF18B1A4ACD2B7CEE9B35FBBA2DDC4"),
                .sha1("4B5FC928A208F9FFFBB0367EC8B3D7F60101BEEB"),
            ],
            // 뒤의 셋은 예전 판: G3 2022판, NPAPI 플러그인판(플러그인·제거 앱).
            receiptIDs: [
                "com.wizvera.vp20handler",
                "com.wizvera.veraport.veraport.vp20handler.pkg",
                "com.wizvera.veraport.veraport.Veraport.pkg",
                "com.wizvera.veraport.veraport.Uninstaller.pkg",
            ],
            // 이 값을 넣을 때 기존 예외를 한 문자열로 합친다. 합친 문자열은 나눠서 이 값만 뺀다.
            proxyBypassEntries: [ProxyBypassEntry("127.0.0.1:16105")]
        ),
        SecurityProgram(
            id: "wizvera-delfino",
            name: "WizIN-Delfino G3",
            vendor: "위즈베라",
            summary: "공동인증서 로그인·전자서명",
            launchdServices: [
                LaunchdService(label: "com.wizvera.delfino", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.wizvera.delfino.plist"),
            ],
            processPaths: ["/Applications/Delfino/delfino.app/Contents/MacOS/delfino"],
            // 상위 wizvera 폴더는 다른 위즈베라 제품도 쓸 수 있어 delfino 하위 폴더만 지운다.
            paths: [
                "/Applications/Delfino",
                "/Library/LaunchAgents/com.wizvera.delfino.plist",
                "/Library/Application Support/wizvera/delfino",
                "~/.delfino.conf",
            ],
            certificates: [.selfSignedSubject(DistinguishedName(cn: "DELFINO-CA", o: "WIZVERA", c: "KR"))],
            receiptIDs: ["com.wizvera.delfino"]
        ),
        // TouchEn nxKey 설치 파일은 제작사 패키지 셋(nxKey, TouchEn EX, CrossEX Service)을 설치하고,
        // 패키지마다 제거 앱이 따로 있다. 뒤의 둘은 다른 TouchEn nx 제품도 쓰므로 따로 고르게 한다.
        SecurityProgram(
            id: "raon-touchen-nxkey",
            name: "TouchEn nxKey",
            vendor: "라온시큐어",
            summary: "키보드 보안",
            launchdServices: [
                LaunchdService(label: "com.raon.touchen.nxkey", domain: .system,
                               plistPath: "/Library/LaunchDaemons/com.raon.touchen.nxkey.plist"),
                LaunchdService(label: "com.raon.agent.touchen.nxkey", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.raon.agent.touchen.nxkey.plist"),
                LaunchdService(label: "com.raon.touchen.UserAgent", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.raon.touchen.UserAgent.plist"),
            ],
            processPaths: [
                "/Library/Application Support/raonsecure/TouchEn nxKey/TEK_Daemon",
                "/Library/Application Support/raonsecure/TouchEn nxKey/TEK_UserAgent.app/Contents/MacOS/TEK_UserAgent",
            ],
            // 상위 raonsecure 폴더는 다른 라온시큐어 제품도 쓸 수 있다. nxkey.json은 nxKey가 TouchEn EX 폴더에 넣는 설정이다.
            paths: [
                "/Applications/TouchEn nxKey",
                "/Library/Application Support/raonsecure/TouchEn nxKey",
                "/Library/Application Support/iniLINE/CrossEX/touchenex/nxkey.json",
                "/Library/Extensions/TKVHD.kext",
                "/Library/LaunchDaemons/com.raon.touchen.nxkey.plist",
                "/Library/LaunchAgents/com.raon.agent.touchen.nxkey.plist",
                "/Library/LaunchAgents/com.raon.touchen.UserAgent.plist",
            ],
            certificates: [],
            receiptIDs: ["com.raonsecure.pkg.nxkey"],
            notice: "설치할 때 /Library/Google 아래 모든 파일의 소유자를 755번 사용자로 바꿉니다(설치 스크립트 버그). "
                + "파일을 지워서는 되돌릴 수 없어 구라청소기는 이 변경을 그대로 둡니다."
        ),
        SecurityProgram(
            id: "raon-touchenex",
            name: "TouchEn EX",
            vendor: "라온시큐어(iniLINE CrossEX)",
            summary: "TouchEn nx 제품의 브라우저 연결",
            launchdServices: [],
            processPaths: [],
            // 상위 CrossEX 폴더는 CrossEX Service, CrossWeb EX와 함께 쓴다.
            paths: [
                "/Applications/CrossEX/touchenex",
                "/Library/Application Support/iniLINE/CrossEX/touchenex",
                "/Library/Google/Chrome/NativeMessagingHosts/kr.co.raon.touchenex.json",
                "/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.raon.touchenex.firefox.json",
                "/Library/Internet Plug-Ins/npraontouchenex.plugin",
            ],
            certificates: [],
            receiptIDs: ["kr.co.iniline.pkg.CrossEXPackage"]
        ),
        SecurityProgram(
            id: "iniline-crossex-service",
            name: "CrossEX Service",
            vendor: "iniLINE",
            summary: "TouchEn nx 제품의 로컬 연결 서비스",
            launchdServices: [
                LaunchdService(label: "kr.co.iniline.crossex-service", domain: .user,
                               plistPath: "~/Library/LaunchAgents/kr.co.iniline.crossex-service.plist"),
            ],
            processPaths: ["/Library/Application Support/iniLINE/CrossEX/crossex/CrossEXService"],
            paths: [
                "/Applications/CrossEX/crossex",
                "/Library/Application Support/iniLINE/CrossEX/crossex",
                "~/Library/LaunchAgents/kr.co.iniline.crossex-service.plist",
            ],
            certificates: [
                // 설치마다 새로 만드는 루트.
                .selfSignedSubject(DistinguishedName(cn: "iniLINE CrossEXService RootCA", o: "iniLINE Co., Ltd.",
                                                     l: "Seoul", st: "Seoul", c: "KR")),
                // 예전 CrossEX의 고정 루트 iniLINE CrossEX RootCA2. 제작사 제거 스크립트도 이 인증서를 지운다.
                .sha1("DC2F16A0E1AF8FAF0D3E93EAC9ACA7315A409C79"),
            ],
            receiptIDs: ["kr.co.iniline.pkg.CrossEXServicePackage"]
        ),
        SecurityProgram(
            id: "inca-nprotect",
            name: "nProtect Online Security V1",
            vendor: "잉카인터넷",
            summary: "키보드 보안·개인 방화벽",
            launchdServices: [
                LaunchdService(label: "com.nprotect.nosintgdmn", domain: .system,
                               plistPath: "/Library/LaunchDaemons/com.nprotect.nosintgdmn.plist"),
                LaunchdService(label: "com.nprotect.nosmsgbox", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.nprotect.nosmsgbox.plist"),
            ],
            processPaths: [
                "/Applications/nProtect/nProtect Online Security V1/nosintgdmn",
                "/Applications/nProtect/nProtect Online Security V1/NOS/nosmain.app/Contents/MacOS/nosmain",
                "/Applications/nProtect/nProtect Online Security V1/nosmsgbox.app/Contents/MacOS/nosmsgbox",
            ],
            // 상위 nProtect 폴더는 다른 잉카인터넷 제품도 쓸 수 있다.
            paths: [
                "/Applications/nProtect/nProtect Online Security V1",
                "/Library/LaunchDaemons/com.nprotect.nosintgdmn.plist",
                "/Library/LaunchAgents/com.nprotect.nosmsgbox.plist",
            ],
            // 로그인 키체인에 1년짜리로 만들고, 신뢰가 없으면 재시동 때 새로 만든다.
            certificates: [
                .selfSignedSubject(DistinguishedName(cn: "INCA Internet Co., Ltd. G3", o: "INCA Internet Co., Ltd.",
                                                     ou: "INCA Internet Co., Ltd. - For Authorized use only", c: "KR")),
            ],
            // 하위 패키지 32개(nprotect-receipt-ids.txt). 파일 목록은 /tmp 경로라 쓰지 않는다.
            receiptIDs: [
                "com.nprotect.nprotectOnlineSecurityV1.20.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.cert.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.com.nprotect.kext.nProtectFW.plist.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.com.nprotect.nosintgdmn.plist.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.customer.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.install.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.ixc.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.kcdmn.dylib.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.kernel.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.libnpcf_osx_u.dylib.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.libnpcf_osx_u.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.LICENSE.txt.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.noscert.ixt.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.noscertcompare.ixt.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosdmn.dylib.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosinfo.ixc.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosintgdmn.ixc.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosintgdmn.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.noskccnnt.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosmain.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosmsgbox.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosudt.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosuiagt.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosuninst.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosvkpdec.dylib.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nosyessign.dylib.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nplogcollector.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nProtectFWConnect.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.nss_3.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.slmdmn.dylib.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.ysdmn.dylib.pkg",
                "com.nprotect.nprotectOnlineSecurityV1.ysdmn.ixc.pkg",
            ],
            notice: "보호를 시작하면 시스템 확장(com.nprotect.nosfw)을 켤 수 있습니다. 구라청소기는 시스템 확장을 끄지 않습니다. "
                + "지운 뒤에도 시스템 설정의 확장 프로그램 목록에 남아 있으면 거기서 끄세요."
        ),
        SecurityProgram(
            id: "markany-masafeviewer",
            name: "MaSafeViewer",
            vendor: "마크애니",
            summary: "문서 보안 뷰어(건강보험 EDI)",
            launchdServices: [],
            processPaths: [],
            paths: ["/Applications/MaSafeViewer.app", "/Applications/MDMBroker.app"],
            certificates: [],
            receiptIDs: ["com.markany.pkg.MaSafeViewer"],
            notice: "설치할 때 기본 앱 설정 파일(~/Library/Preferences/com.apple.LaunchServices/"
                + "com.apple.launchservices.secure.plist)에 .mdm2 파일을 여는 앱을 넣고, 이 파일 권한을 777(누구나 쓰기)로 바꿉니다. "
                + "보통 권한은 644입니다. 사용자 설정 파일이라 구라청소기는 손대지 않습니다."
        ),
        SecurityProgram(
            id: "dreamsecurity-magicline4nx",
            name: "MagicLine4NX",
            vendor: "드림시큐리티",
            summary: "공동인증서 로그인·전자서명(홈택스·나라장터)",
            // 설치 파일(홈택스 MagicLine4NX.pkg)은 2026-12-08 가상 맥에서 실측했다. plist는 앱 안의 plist를 가리키는 심볼릭 링크다.
            // NTSMagicLineNP는 예전 홈택스판이다. 설치 전 스크립트가 이 앱과 plist를 지운다.
            launchdServices: [
                LaunchdService(label: "com.dreamsecurity.MagicLine4NX", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.dreamsecurity.MagicLine4NX.plist"),
                LaunchdService(label: "com.dreamsecurity.NTSMagicLineNP", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.dreamsecurity.NTSMagicLineNP.plist"),
            ],
            processPaths: ["/Applications/MagicLine4NX/MagicLine4NX.app/Contents/MacOS/MagicLine4NX"],
            paths: [
                "/Applications/MagicLine4NX",
                "/Library/LaunchAgents/com.dreamsecurity.MagicLine4NX.plist",
                "/Applications/NTSMagicLineNP.app",
                "/Library/LaunchAgents/com.dreamsecurity.NTSMagicLineNP.plist",
            ],
            // Dreamsecurity ROOT CA. 설치 파일에 든 고정 인증서다.
            certificates: [.sha1("0BAFEC00CC085C92F94FD1F2DECA2374C72EFFDA")],
            receiptIDs: ["com.dreamsecurity.MagicLine4NX"]
        ),
        SecurityProgram(
            id: "raonwiz-raonk",
            name: "RAON K",
            vendor: "라온위즈",
            summary: "대용량 파일 올리기(홈택스·나라장터)",
            // 설치 파일(홈택스 raonk-2018.pkg)은 2026-12-08 가상 맥에서 실측했다. plist는 앱 안의 plist를 가리키는 심볼릭 링크다.
            launchdServices: [
                LaunchdService(label: "com.raonwiz.raonk", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.raonwiz.raonk.plist"),
            ],
            processPaths: ["/Applications/raonk/raonk.app/Contents/MacOS/raonk"],
            paths: ["/Applications/raonk", "/Library/LaunchAgents/com.raonwiz.raonk.plist"],
            // RAON K CA. 앱 안의 raonca.crt를 그대로 넣는 고정 인증서다(2017-07-11 ~ 2027-07-09).
            certificates: [.sha1("31CB54CD746ADECEEABDBE304FBD7166811C9246")],
            // 설치 파일 도구의 예시 ID를 그대로 쓴 것이지만, 이 제품의 예전 이름(K Upload)이 붙어 있다.
            receiptIDs: ["com.mygreatcompany.pkg.kuploadrelease"],
            // 설치 후 스크립트가 이더넷 주소가 있는 네트워크 서비스마다 넣는 값(스크립트에는 57337이 두 번 들어 있다).
            proxyBypassEntries: ["127.0.0.1:47317", "127.0.0.1:47337", "127.0.0.1:47139", "127.0.0.1:47159",
                                 "127.0.0.1:57317", "127.0.0.1:57337", "127.0.0.1:57318", "127.0.0.1:57419",
                                 "127.0.0.1:57439"].map { ProxyBypassEntry($0) }
        ),
        SecurityProgram(
            id: "ahnlab-aos-firewall",
            name: "AhnLab Online Security 방화벽",
            vendor: "안랩",
            summary: "개인 방화벽(예전 증권·보험 사이트)",
            // 설치 파일(aosfirewall.dmg, 2017-08 서명)은 2026-12-08 가상 맥에서 실측했다.
            launchdServices: [
                LaunchdService(label: "com.aos.firewalld", domain: .system,
                               plistPath: "/Library/LaunchDaemons/com.aos.firewalld.plist"),
                LaunchdService(label: "com.aos.firewallAgent", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.aos.firewallAgent.plist"),
                // 설치 후 스크립트가 `sudo -u $USER launchctl load`로 올린다. 명령줄 설치에서는 $USER가 root라
                // 재시동 전까지 시스템 영역에 올라가 있다(가상 맥 제거 검증에서 확인). 그래서 시스템 영역에서도 내린다.
                LaunchdService(label: "com.aos.firewallAgent", domain: .system,
                               plistPath: "/Library/LaunchAgents/com.aos.firewallAgent.plist"),
            ],
            processPaths: [
                "/Applications/AhnLab/ASP/Firewall/ahnlabfwd",
                "/Applications/AhnLab/ASP/Firewall/ahnlabfwAgent",
            ],
            // 상위 AhnLab·ASP 폴더는 남긴다(제작사 제거 앱과 같다). 사용자 홈의 두 경로는 제작사 제거 앱이 지우는 경로다.
            // 로그 두 파일은 데몬 plist의 표준 출력·오류 경로다.
            paths: [
                "/Applications/AhnLab/ASP/Firewall",
                "/Library/Internet Plug-Ins/npaosmgr.plugin",
                "/Library/LaunchDaemons/com.aos.firewalld.plist",
                "/Library/LaunchAgents/com.aos.firewallAgent.plist",
                "~/Library/Application Support/AhnLab/ASP/Firewall",
                "~/Library/Preferences/com.ahnlab.firewallStatus.plist",
                "/private/var/log/aos.log",
                "/private/var/log/aoserr.log",
            ],
            certificates: [],
            receiptIDs: [
                "com.ahnlab.firewall.ahnlabFirewall.com.aos.firewallAgent.pkg",
                "com.ahnlab.firewall.ahnlabFirewall.com.aos.firewalld.pkg",
                "com.ahnlab.firewall.ahnlabOnlineSecurityFirewall.AhnLab.pkg",
                "com.ahnlab.firewall.ahnlabOnlineSecurityFirewall.npaosmgr.pkg",
                "com.ahnlab.firewall.aosFirewall.integrity.pkg",
            ]
        ),
        SecurityProgram(
            id: "raon-kscertrelay",
            name: "KSCertRelay nx",
            vendor: "라온시큐어",
            summary: "공동인증서 복사(PC↔스마트폰)",
            // 설치 파일(하나은행 기업 사이트 KSCertRelay_nx_Installer.pkg)은 2026-12-08 가상 맥에서 실측했다.
            // CrossEX Service를 함께 설치하고, 그 서비스가 nxwirelesscert.json을 읽어 이 앱을 띄운다.
            // CrossEX Service와 공용 폴더(raonsecure, CrossEX/touchenex)는 따로 항목이 있거나 다른 제품도 쓴다.
            launchdServices: [],
            processPaths: [
                "/Library/Application Support/raonsecure/nxwirelesscert/KSCertRelay.app/Contents/MacOS/KSCertRelay",
                "/Library/Application Support/raonsecure/nxwirelesscert/KSCertRelayQr.app/Contents/MacOS/KSCertRelayQr",
            ],
            paths: [
                "/Applications/KSCertRelay",
                "/Library/Application Support/raonsecure/nxwirelesscert",
                "/Library/Application Support/iniLINE/CrossEX/touchenex/nxwirelesscert.json",
            ],
            certificates: [],
            receiptIDs: ["com.raonsecure.KSCertRelayInstaller"]
        ),
        SecurityProgram(
            id: "coocon-isasservice",
            name: "iSASService",
            vendor: "쿠콘",
            summary: "기업뱅킹 계좌 조회(스크래핑)",
            // 설치 파일(하나은행 기업 사이트 iSASService_2.7.0.pkg)은 2026-12-08 가상 맥에서 실측했다.
            // 실행하면 이 프로세스가 *:35751에서 대기한다. 실행해도 새 파일은 만들지 않았다.
            launchdServices: [],
            processPaths: ["/Applications/iSASService.app/Contents/MacOS/iSASService"],
            paths: ["/Applications/iSASService.app"],
            certificates: [],
            receiptIDs: ["com.coocon.iSASService"],
            // 설치 후 스크립트가 osascript로 로그인 항목을 넣는다. 로그인 항목은 파일을 지워서 뺄 수 없다.
            notice: "설치할 때 로그인 항목에 iSASService를 넣습니다. 구라청소기는 로그인 항목을 고치지 않습니다. "
                + "지운 뒤에도 시스템 설정 > 일반 > 로그인 항목에 남아 있으면 거기서 빼 주세요."
        ),
        SecurityProgram(
            id: "signkorea-skcertservice",
            name: "SKCertService",
            vendor: "코스콤(SignKorea)",
            summary: "공동인증서 로그인·전자서명(증권사)",
            // 설치 파일(유안타증권 SKCertServiceSetup.dmg, 설치 앱 2024-02 서명)은 2026-12-08 가상 맥에서 실측했다.
            // pkg가 아니라 설치 앱이 사용자 권한으로 넣어 설치 기록이 없다. 실행하면 127.0.0.1:14098에서 대기한다.
            launchdServices: [],
            processPaths: ["/Applications/SKCertService.app/Contents/MacOS/SKCertService"],
            // ~/Library/SignKorea와 ~/Library/santiago(SignKorea 공용 모듈 이름)는 다른 SignKorea 제품도 쓸 수 있어
            // 이 제품이 만든 하위 폴더와 파일만 지운다.
            paths: [
                "/Applications/SKCertService.app",
                "~/Library/SKCert",
                "~/Library/SignKorea/SKCertSecurityService",
                "~/Library/santiago/configuration.Santiago",
                "~/Library/santiago/rootCertificate.der",
                "~/Library/santiago/sslCertificate.der",
            ],
            // 루트 CA는 설치마다 새로 만들어 로그인 키체인에 넣고 사용자 신뢰를 건다. 이 CA가 발급한 127.0.0.1 인증서는
            // ~/Library/santiago에 파일로만 있다.
            certificates: [
                .selfSignedSubject(DistinguishedName(cn: "Root", o: "Personal", ou: "SignKorea NA", c: "KR")),
            ],
            receiptIDs: [],
            notice: "설치할 때 로그인 항목에 SKCertService를 넣습니다. 구라청소기는 로그인 항목을 고치지 않습니다. "
                + "지운 뒤에도 시스템 설정 > 일반 > 로그인 항목에 남아 있으면 거기서 빼 주세요."
        ),
        SecurityProgram(
            id: "raon-keysharpbiz",
            name: "KeySharp Biz",
            vendor: "라온시큐어",
            summary: "공동인증서 전자서명",
            // 설치 파일(우리카드 KSbiz_Installer_Mac.pkg 2.2.0.3110, 국민연금 EDI 2.1.0.2961)은 2026-12-09 가상 맥에서 실측했다.
            // 앱 폴더 이름에 판 번호가 들어간다. TouchEn EX와 CrossEX Service를 함께 설치하고(따로 항목이 있다),
            // CrossEX Service가 biz.json을 읽어 bizapp을 띄운다. 공용 폴더 raonsecure는 다른 라온시큐어 제품도 쓴다.
            launchdServices: [],
            processPaths: ["/Library/Application Support/raonsecure/biz/bizapp.app/Contents/MacOS/bizapp"],
            paths: [
                "/Applications/KeySharp biz v2.2",
                "/Applications/KeySharp biz v2.1",
                "/Library/Application Support/raonsecure/biz",
                "/Library/Frameworks/KSbizApp.framework",
                "/Library/Application Support/iniLINE/CrossEX/touchenex/biz.json",
            ],
            certificates: [],
            receiptIDs: ["com.raonsecure.KSbiz"]
        ),
        SecurityProgram(
            id: "raon-touchen-nxfirewall",
            name: "TouchEn nxFirewall",
            vendor: "라온시큐어",
            summary: "개인 방화벽",
            // 설치 파일(우체국예금 TEFW_Installer.pkg 1.0.0.1, 2020-11 서명, 공증 없음)은 2026-12-09 가상 맥에서 실측했다.
            // 인텔 전용 커널 확장을 /Library/Extensions에 복사하고 LaunchDaemon이 kextload를 부르지만 Apple 실리콘에서는 적재되지 않아,
            // TouchEn nxKey처럼 파일로 지운다. TouchEn EX와 CrossEX Service를 함께 설치한다(따로 항목이 있다).
            // 상위 /Applications/raonsecure는 다른 라온시큐어 제품(TouchEn nxWeb)도 쓴다.
            launchdServices: [
                LaunchdService(label: "com.osxkernel.TEFWNet", domain: .system,
                               plistPath: "/Library/LaunchDaemons/com.osxkernel.TEFWNet.plist"),
            ],
            processPaths: ["/Applications/raonsecure/TouchEnnxFirewall/TouchEn_nxFirewall.app/Contents/MacOS/TouchEn_nxFirewall"],
            paths: [
                "/Applications/raonsecure/TouchEnnxFirewall",
                "/Library/Extensions/TEFWNet.kext",
                "/Library/LaunchDaemons/com.osxkernel.TEFWNet.plist",
                "/Library/Application Support/iniLINE/CrossEX/touchenex/nxfirewall",
                "/Library/Application Support/iniLINE/CrossEX/touchenex/nxfirewall.json",
            ],
            certificates: [],
            // 제작사 제거 패키지(TEFW_Uninstaller.pkg)를 돌리면 그 설치 기록이 하나 더 남는다.
            receiptIDs: ["com.raonsecure.TouchEn-nxFirewall", "com.mygreatcompany.pkg.TEFWUninstaller"]
        ),
    ]
}
