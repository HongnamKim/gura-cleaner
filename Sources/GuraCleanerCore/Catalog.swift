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
            receiptIDs: ["com.ahnlab.astxagent.pkg", "com.ahnlab.astxd.pkg", "com.ahnlab.astx.AhnLab.pkg"],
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
            launchdServices: [
                LaunchdService(label: "com.interezen.nwsdaemon", domain: .system,
                               plistPath: "/Library/LaunchDaemons/com.interezen.nwsdaemon.plist"),
            ],
            processPaths: [
                "/Applications/IPinside.app/Contents/MacOS/NWSDaemon",
                "/Applications/IPinside.app/Contents/MacOS/IPinside",
            ],
            paths: [
                "/Applications/IPinside.app",
                "/Library/LaunchDaemons/com.interezen.nwsdaemon.plist",
            ],
            certificates: [
                .selfSignedSubject(DistinguishedName(cn: "INTEREZEN CA", o: "INTEREZEN", ou: "INTEREZEN",
                                                     l: "SEOUL", st: "SEOUL", c: "KR",
                                                     email: "HJKIM@INTEREZEN.CO.KR")),
            ],
            receiptIDs: [],
            // IPinside LWS 포트. 2026-12-06 제거 후에도 개발 맥의 프록시 예외에 남아 있었다(설치 파일은 아직 측정 못 함).
            proxyBypassEntries: [ProxyBypassEntry("127.0.0.1:21300")]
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
    ]
}
