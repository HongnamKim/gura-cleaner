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
            receiptIDs: ["com.ahnlab.astxagent.pkg", "com.ahnlab.astxd.pkg", "com.ahnlab.astx.AhnLab.pkg"]
        ),
        SecurityProgram(
            id: "initech-crosswebex",
            name: "INISAFE CrossWeb EX",
            vendor: "이니텍",
            summary: "공동인증서 로그인·전자서명",
            launchdServices: [
                // 추정: plist가 깨진 심볼릭 링크라 Label을 읽지 못했다. 파일 이름에서 짐작한 값이다.
                LaunchdService(label: "com.initech.INISAFECrossWebEXSvc", domain: .user,
                               plistPath: "/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist"),
            ],
            processPaths: [
                // 추정: 파일 이름에서 짐작한 경로다.
                "/Applications/CrossWebEX/INISAFECrossWebEXSvc.app/Contents/MacOS/INISAFECrossWebEXSvc",
            ],
            paths: [
                "/Applications/CrossWebEX",
                "/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist",
                "/Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin",
                "/Library/Internet Plug-Ins/npinilinecrosswebex.plugin",
            ],
            certificates: [
                .sha1("D7E9ECDCDD8092E44009BB94639BACAF59BB2F45"),
            ],
            receiptIDs: []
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
            receiptIDs: []
        ),
        SecurityProgram(
            id: "softforum-anysign",
            name: "SoftForum (AnySign)",
            vendor: "한컴위드(구 소프트포럼)",
            summary: "전자서명·키보드 보안",
            launchdServices: [],
            processPaths: [],
            paths: [
                "/Applications/SoftForum",
            ],
            certificates: [
                .sha1("6249E16CCBA1F20770CF86EFC594501240574558"),
                .sha1("057B9535B8C2D165D65051D01228CACA4E35BC36"),
            ],
            receiptIDs: []
        ),
    ]
}
