# ASTx 가상 맥 실측 (2026-12-08 새벽, macOS 27.2 VM, ASTx.pkg 2026-11-26 빌드, SHA-256 ddfa6008…5f2b)

설치 방식: SSH `sudo installer` (GUI 아님). 관리자 신뢰 추가는 "no user interaction" 으로 실패 → 신뢰 설정 미측정.

## 목록과 일치
- launchd: com.astx.firewall.Daemon(system, /Library/LaunchDaemons/com.ahnlab.astxd.plist), com.astx.firewall.Agent(gui, /Library/LaunchAgents/com.ahnlab.astxagent.plist)
- 영수증 3개: com.ahnlab.astx.AhnLab.pkg, com.ahnlab.astxagent.pkg, com.ahnlab.astxd.pkg
- 인증서 ASTxLocalCA: O=AhnLab ASTx, CN=ASTxLocalCA, 자체 서명, CA:TRUE pathlen 0, 설치마다 생성(이번 SHA-1 F0E5CCDF…878F), 10년
- 앱 폴더 /Applications/AhnLab/ASTx (localcert/server.crt = CN=lx.astxsvc.com leaf, 파일로만 존재, 키체인에는 없음)
- ~/Library/Application Support/AhnLab/ASTx/astxcfg.dat (재시동 후 사용자 홈에 생김)

## 목록에 없음 / 다름
1. /Library/Application Support/ahnlab/.{0D02314D-EC55-4D53-95FD-41183118B518}/ (amb.log, common.air, db.air, bak/) — astxd가 만듦. 지금 목록의 "/Library/Application Support/AhnLab/ASTx" 는 이번 설치에 없음. cf98537 이후 이 숨은 폴더는 안 지워짐.
2. 방화벽 예외: socketfilterfw --add /Applications/AhnLab/ASTx/astxAgent.app (postinstall). 제작사 제거 프로그램은 지움(문자열 remove_app_socketfilterfw).
3. 프록시 예외: 모든 네트워크 서비스의 bypass 목록에 lx.astxsvc.com 추가. 메인 맥에도 남아 있음(+ IPinside 의 127.0.0.1:21300).
4. /private/var/root/Library/Application Support/AhnLab/ASTx/astxcfg.dat — SSH 설치로 에이전트가 root로 돈 탓으로 추정(GUI 설치에서 재확인 필요).
5. /tmp/astxd 로 복사해 실행, /tmp/v3init2.log, /tmp/vtmpswq*. 재시동 때 정리되는지 미확인.
6. 백그라운드 항목(BTM)에 AhnLab 개발자 항목·astxAgent·astxd 등록. 제거 후 남는지 확인 필요.
7. astxAgent 가 *:55920 (모든 인터페이스) 에서 대기.
8. postinstall 이 /Applications/AhnLab/ASTx/tmp 를 777 로 만듦.

## 제작사 제거 프로그램
- astxUninstall 을 인자 없이/--remove 로 root 실행 → 아무것도 안 지움. GUI Uninstaller.app 필요 → 사용자와 함께.
- 문자열: delete-certificate -c ASTxLocalCA (이름으로), -Z E6E5C1EB…(ASTxRoot2), remove-trusted-cert -d localca.pem, ahnlab/apcagent·ahnlab/epp 존재 확인, /Users/Shared/.Waterwall/UserConfig/UserConfig.plist, -setProxyBypassDomains.

## 가상 맥
- gg-astx: 설치+재시동 상태(구라청소기 시험용), gg-astx-vendor: 같은 상태(제작사 GUI 제거 시험용)
