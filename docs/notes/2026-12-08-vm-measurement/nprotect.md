# nProtect Online Security V1 가상 맥 실측 (2026-12-08 새벽, macOS 27.2 VM)
설치 파일: https://update.nprotect.net/cs/nos/setup/mac/nProtectOnlineSecurityV1.dmg (SHA-256 8c8667ce…04a5)
pkg: Developer ID Installer: INCA Internet Co., Ltd. (R2PBZJ465V), 공증, 서명 2025-09-23
설치 방식: SSH `sudo installer` (스크립트의 REAL_USER 가 root 가 되어 사용자 키체인 처리가 /var/root 쪽으로 감 — SSH 설치 탓)

## 구조
- 하위 pkg 32개가 전부 /tmp/nProtect/update/… 에 풀리고, nosinst 가 /Applications/nProtect/nProtect Online Security V1 으로 옮김.
  → 영수증의 파일 목록은 /tmp 경로라 제거 근거로 못 씀. 영수증 ID 32개 전체 목록: receipt-ids.txt (조사 노트에서 "비공개"였던 것)
- 커널 확장 nProtectFW.kext 는 Darwin 13~19(구형 macOS)용. macOS 11+ 는 nosmain.app 안의 시스템 확장 com.nprotect.nosfw.systemextension.
  이번 설치·재시동에서는 시스템 확장 활성화 요청이 없었음(systemextensionsctl 빈 목록). nosmain.app 실행 시점에 요청하는 것으로 추정.

## 흔적
- launchd: com.nprotect.nosintgdmn (system, /Library/LaunchDaemons/com.nprotect.nosintgdmn.plist — 조사 노트의 추정 경로가 맞음), com.nprotect.nosmsgbox (gui, /Library/LaunchAgents/com.nprotect.nosmsgbox.plist — 새로 확인)
- 앱 폴더 /Applications/nProtect/nProtect Online Security V1 (부팅마다 GUID 이름 파일이 하나씩 생김)
- 인증서: CN=INCA Internet Co., Ltd. G3, OU=INCA Internet Co., Ltd. - For Authorized use only, O=INCA Internet Co., Ltd., C=KR
  자체 서명, **유효기간 1년, 로그인 키체인**. 신뢰되지 않은 상태면 재시동 때 새로 만들어 교체(SHA-1 CB7708… → CEFC7A…). → 지문 고정 불가, DN + 자체 서명 규칙 필요.
- 로그인 후 nosmsgbox.app 이 G3 에 사용자 영역 신뢰를 걸려고 비밀번호 창을 띄움(authd: com.apple.trust-settings.user). 실사용자 맥에서 "로그인마다 비밀번호 창"의 원인으로 보임.
- postinstall 셸 부분: 예전 "INCA Internet Co., Ltd. CA" 를 이름으로 삭제, 신뢰 안 된 G3 를 이름으로 삭제.
- 재시동 때 shutdown_stall 진단 보고서가 생김(종료 지연).
- 방화벽·프록시·브라우저 연결 파일 변경 없음. 대기 포트 없음(이번 상태에서).
