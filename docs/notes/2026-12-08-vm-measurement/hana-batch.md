# 하나은행 설치 파일 실측 (묶음 11·12, 2026-12-08 오후, macOS 27.2 VM)

설치 파일 주소: 하나은행 기업 사이트 `https://biz.kebhana.com/common/installSecurityModule.jsp`와 개인 사이트 `https://www.kebhana.com/common/installSecurityModule.jsp`의 다운로드 함수(맥 분기).
설치 방식: SSH `sudo installer`(묶음 8과 같음, 신뢰 설정은 사용자 상호작용이 없어 실패). 가상 맥은 gg-base 복제본.

## KSCertRelay nx, 기업 사이트판 (`https://biz.kebhana.com/sw/raon/TouchEn/nxCR/module/KSCertRelay_nx_Installer.pkg`)
- SHA-256 b1307ac9…baeb, Developer ID Installer: RaonSecure Co., Ltd. (9TKT2BJHQF), 공증, 서명 2023-02-28. pkg-ref `com.raonsecure.KSCertRelayInstaller` 1.0.0.1
- 설치 전·후 스크립트는 셸 스크립트가 아니라 실행 파일(x86_64)이다. 후 스크립트가 안에 든 CrossEX Service 패키지를 설치한다
- 이 제품의 것: `/Applications/KSCertRelay/UnInstallKSCertRelay.app`, `/Library/Application Support/raonsecure/nxwirelesscert/{KSCertRelay.app, KSCertRelayMain.dylib, KSCertRelayQr.app}`,
  `/Library/Application Support/iniLINE/CrossEX/touchenex/nxwirelesscert.json`(CrossEX Service가 읽는 설정. Path가 KSCertRelayMain.dylib), 영수증 `com.raonsecure.KSCertRelayInstaller`
- 함께 설치되는 CrossEX Service: `/Applications/CrossEX/crossex`, `/Library/Application Support/iniLINE/CrossEX/crossex`, `~/Library/LaunchAgents/kr.co.iniline.crossex-service.plist`(gui `kr.co.iniline.crossex-service`),
  영수증 `kr.co.iniline.pkg.CrossEXServicePackage`, 시스템 키체인 `DC2F16A0E1AF8FAF0D3E93EAC9ACA7315A409C79`(iniLINE CrossEX RootCA2, 고정. 목록의 CrossEX Service 항목 값)
- 빈 폴더 `/Applications/CrossEX/touchenex`도 생긴다. 재시동 뒤 실행 중인 것은 CrossEXService 두 개뿐(KSCertRelay 앱은 필요할 때 뜬다)
- 프록시·방화벽 예외, 시스템 확장 변경 없음

## KSCertRelay nx, 개인 사이트판 (`https://www.kebhana.com/raon_nxcr/module/KSCertRelay_nx_Installer.pkg`)
- SHA-256 7e9569d2…2eed, 같은 서명자, 공증, 서명 2024-10-16. pkg-ref 같음
- 이 제품의 파일과 CrossEX Service는 기업 사이트판과 같다. 여기에 **TouchEn EX 전체**를 더 설치한다:
  `/Applications/CrossEX/touchenex/UnInstallCrossEX.app`, `/Library/Application Support/iniLINE/CrossEX/touchenex/{config.json, CrossExChrome.app, libCrossExFirefox.dylib, libraontouchenexFirefox.dylib, npCrossExPlugin.plugin}`,
  `/Library/Google/Chrome/NativeMessagingHosts/kr.co.raon.touchenex.json`, `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.raon.touchenex.firefox.json`, `/Library/Internet Plug-Ins/npraontouchenex.plugin`, 영수증 `kr.co.iniline.pkg.CrossEXPackage`
  → 목록의 TouchEn EX 항목 값과 같다. `/Library/Google` 소유자는 바뀌지 않았다(nxKey 설치 파일과 다름)

## IPinside LWS 예전판 3.0.0.19 (`https://biz.kebhana.com/sw/interezen/agent/np_v6/macOS_ipinside_3.0.0.19.dmg`)
- SHA-256 bf3c01f1…89b9, interezen co., Ltd. (BQNTQCRV77), 공증, 서명 2024-02-07. 개인 사이트의 `NWS_IPinsideAgent.dmg`와 크기가 같다
- `/Applications/IPinside.app`, `/Library/LaunchDaemons/com.interezen.nwsdaemon.plist`(system), 영수증 `com.interezen.IPinside`, 프록시 예외 `127.0.0.1:21300`(21400은 없음),
  INTEREZEN CA `03FF25EE…`(설치 때 생성, subject DN이 목록 값과 같음)
- 모두 지금 목록으로 잡힌다. 목록을 고치지 않았다

## 쿠콘 iSASService 2.7.0 (`https://biz.kebhana.com/sw/coocon/bin/iSASService_2.7.0.pkg`)
- SHA-256 ee081841…c580, COOCON Co., Ltd. (MWJH5B6B99), 공증, 서명 2023-09-06. pkg-ref `com.coocon.iSASService`(JRE 포함)
- `/Applications/iSASService.app`, 영수증 `com.coocon.iSASService`뿐. 인증서·프록시·launchd 변경 없음
- 설치 후 스크립트가 `osascript`로 로그인 항목을 추가하고 앱을 연다. SSH 설치라 둘 다 동작하지 않아 측정하지 못했다
- 보안 프로그램이 아니라 기업뱅킹 조회(스크래핑) 도구다. 소유자가 범위를 "금융·공공기관 사이트가 필수로 설치하게 하는 프로그램"으로 넓혀(2026-12-08) 목록에 넣었다
- 설치 상태를 복제한 가상 맥에서 사용자 세션으로 앱을 열어 봤다: 프로세스 `/Applications/iSASService.app/Contents/MacOS/iSASService`(admin)가 `*:35751`에서 대기. 새 파일·launchd·인증서 변화 없음(gui에 `application.com.coocon.iSASService…` 앱 레이블만 생김)
- 로그인 항목은 파일로 뺄 수 없어 화면 안내로 둔다

## 받지 못한 것
- XecureWeb 맥판: 우리은행 안내의 `/installer/xw_unified_install_mac_universal.pkg`는 404. 우리은행 안내 페이지는 지금 AnySign4PC(이미 목록에 있음)를 내려준다
- MarkAny ePageSAFER 맥판(하나은행 개인 `ePageSAFERMarkAnySTD2.dmg`): 404
- TouchEn nxWeb: 맥 설치 파일 주소를 찾지 못했다
