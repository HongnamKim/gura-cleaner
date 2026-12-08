# 하∗은행 설치 파일 실측 (묶음 11·12, 2026-12-08 오후, macOS 27.2 VM)

설치 파일 주소: 하∗은행 기업 사이트 `https://biz.keb∗∗∗a.com/common/installSecurityModule.jsp`와 개인 사이트 `https://www.keb∗∗∗a.com/common/installSecurityModule.jsp`의 다운로드 함수(맥 분기).
설치 방식: SSH `sudo installer`(묶음 8과 같음, 신뢰 설정은 사용자 상호작용이 없어 실패). 가상 맥은 gg-base 복제본.

## KSC∗∗∗∗elay nx, 기업 사이트판 (`https://biz.keb∗∗∗a.com/sw/r∗∗n/To∗∗∗En/n∗∗R/module/KSC∗∗∗∗elay_nx_Installer.pkg`)
- SHA-256 b1307ac9…baeb, Developer ID Installer: R∗∗nSecure Co., Ltd. (9TKT2BJHQF), 공증, 서명 2023-02-28. pkg-ref `com.r∗∗nsecure.KSC∗∗∗∗elayInstaller` 1.0.0.1
- 설치 전·후 스크립트는 셸 스크립트가 아니라 실행 파일(x86_64)이다. 후 스크립트가 안에 든 Cro∗∗∗X Service 패키지를 설치한다
- 이 제품의 것: `/Applications/KSC∗∗∗∗elay/UnInstallKSC∗∗∗∗elay.app`, `/Library/Application Support/r∗∗nsecure/nx∗∗∗ele∗scert/{KSC∗∗∗∗elay.app, KSC∗∗∗∗elayMain.dylib, KSC∗∗∗∗elayQr.app}`,
  `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/nx∗∗∗ele∗scert.json`(Cro∗∗∗X Service가 읽는 설정. Path가 KSC∗∗∗∗elayMain.dylib), 영수증 `com.r∗∗nsecure.KSC∗∗∗∗elayInstaller`
- 함께 설치되는 Cro∗∗∗X Service: `/Applications/Cro∗∗∗X/cro∗∗∗x`, `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/cro∗∗∗x`, `~/Library/LaunchAgents/kr.co.i∗il∗∗e.cro∗∗∗x-service.plist`(gui `kr.co.i∗il∗∗e.cro∗∗∗x-service`),
  영수증 `kr.co.i∗il∗∗e.pkg.Cro∗∗∗XServicePackage`, 시스템 키체인 `DC2F16A0E1AF8FAF0D3E93EAC9ACA7315A409C79`(i∗iL∗∗E Cro∗∗∗X RootCA2, 고정. 목록의 Cro∗∗∗X Service 항목 값)
- 빈 폴더 `/Applications/Cro∗∗∗X/to∗∗∗enex`도 생긴다. 재시동 뒤 실행 중인 것은 Cro∗∗∗XService 두 개뿐(KSC∗∗∗∗elay 앱은 필요할 때 뜬다)
- 프록시·방화벽 예외, 시스템 확장 변경 없음

## KSC∗∗∗∗elay nx, 개인 사이트판 (`https://www.keb∗∗∗a.com/r∗∗n_n∗∗r/module/KSC∗∗∗∗elay_nx_Installer.pkg`)
- SHA-256 7e9569d2…2eed, 같은 서명자, 공증, 서명 2024-10-16. pkg-ref 같음
- 이 제품의 파일과 Cro∗∗∗X Service는 기업 사이트판과 같다. 여기에 **To∗∗∗En EX 전체**를 더 설치한다:
  `/Applications/Cro∗∗∗X/to∗∗∗enex/UnInstallCro∗∗∗X.app`, `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/{config.json, Cro∗∗∗xChrome.app, libCro∗∗∗xFirefox.dylib, libr∗∗nto∗∗∗enexFirefox.dylib, npCro∗∗∗xPlugin.plugin}`,
  `/Library/Google/Chrome/NativeMessagingHosts/kr.co.r∗∗n.to∗∗∗enex.json`, `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.r∗∗n.to∗∗∗enex.firefox.json`, `/Library/Internet Plug-Ins/npr∗∗nto∗∗∗enex.plugin`, 영수증 `kr.co.i∗il∗∗e.pkg.Cro∗∗∗XPackage`
  → 목록의 To∗∗∗En EX 항목 값과 같다. `/Library/Google` 소유자는 바뀌지 않았다(n∗K∗y 설치 파일과 다름)

## IPin∗∗∗e LWS 예전판 3.0.0.19 (`https://biz.keb∗∗∗a.com/sw/i∗∗∗re∗en/agent/np_v6/macOS_ipin∗∗∗e_3.0.0.19.dmg`)
- SHA-256 bf3c01f1…89b9, i∗∗∗re∗en co., Ltd. (BQNTQCRV77), 공증, 서명 2024-02-07. 개인 사이트의 `N∗S_IPin∗∗∗eAgent.dmg`와 크기가 같다
- `/Applications/IPin∗∗∗e.app`, `/Library/LaunchDaemons/com.i∗∗∗re∗en.n∗∗daemon.plist`(system), 영수증 `com.i∗∗∗re∗en.IPin∗∗∗e`, 프록시 예외 `127.0.0.1:21300`(21400은 없음),
  I∗∗∗RE∗EN CA `03FF25EE…`(설치 때 생성, subject DN이 목록 값과 같음)
- 모두 지금 목록으로 잡힌다. 목록을 고치지 않았다

## 쿠∗ i∗∗SService 2.7.0 (`https://biz.keb∗∗∗a.com/sw/coo∗∗n/bin/i∗∗SService_2.7.0.pkg`)
- SHA-256 ee081841…c580, COO∗∗N Co., Ltd. (MWJH5B6B99), 공증, 서명 2023-09-06. pkg-ref `com.coo∗∗n.i∗∗SService`(JRE 포함)
- `/Applications/i∗∗SService.app`, 영수증 `com.coo∗∗n.i∗∗SService`뿐. 인증서·프록시·launchd 변경 없음
- 설치 후 스크립트가 `osascript`로 로그인 항목을 추가하고 앱을 연다. SSH 설치라 둘 다 동작하지 않아 측정하지 못했다
- 보안 프로그램이 아니라 기업뱅킹 조회(스크래핑) 도구다. 소유자가 범위를 "금융·공공기관 사이트가 필수로 설치하게 하는 프로그램"으로 넓혀(2026-12-08) 목록에 넣었다
- 설치 상태를 복제한 가상 맥에서 사용자 세션으로 앱을 열어 봤다: 프로세스 `/Applications/i∗∗SService.app/Contents/MacOS/i∗∗SService`(admin)가 `*:35751`에서 대기. 새 파일·launchd·인증서 변화 없음(gui에 `application.com.coo∗∗n.i∗∗SService…` 앱 레이블만 생김)
- 로그인 항목은 파일로 뺄 수 없어 화면 안내로 둔다

## 받지 못한 것
- Xec∗∗eWeb 맥판: 우∗은행 안내의 `/installer/xw_unified_install_mac_universal.pkg`는 404. 우∗은행 안내 페이지는 지금 An∗S∗∗n4PC(이미 목록에 있음)를 내려준다
- M∗∗kA∗y ePa∗e∗A∗∗R 맥판(하∗은행 개인 `ePa∗e∗A∗∗RM∗∗kA∗ySTD2.dmg`): 404
- To∗∗∗En n∗∗eb: 맥 설치 파일 주소를 찾지 못했다
