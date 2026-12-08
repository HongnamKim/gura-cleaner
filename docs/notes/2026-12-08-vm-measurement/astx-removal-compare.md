# 묶음 2: ASTx 제거 비교 — 제작사 제거 앱 vs 구라청소기(11fb7cb) (2026-12-08 오전)
출발 상태: 묶음 1 의 gg-gui(화면 설치기로 6개 제품 설치, ASTxLocalCA 관리자 신뢰 있음)를 재시동한 상태. A 는 gg-gui, B 는 그 복제본 gg-gui-cleaner.

| 흔적 | 제작사 제거 앱 | 구라청소기 |
|---|---|---|
| /Applications/AhnLab/ASTx | 지움 (빈 상위 /Applications/AhnLab 도 지움) | 지움 (빈 상위 /Applications/AhnLab 남음) |
| LaunchDaemon·LaunchAgent plist, 실행 중 데몬·에이전트 | 지움 | 지움 |
| ~/Library/Application Support/AhnLab/ASTx (astxcfg.dat) | 지움 (빈 상위 AhnLab 도 지움) | 지움 (빈 상위 AhnLab 남음) |
| ASTxLocalCA 인증서 + 관리자 신뢰 | 지움 | 지움 (authd: trust-settings.admin by 구라청소기.app) |
| 숨은 폴더 ahnlab/.{0D02314D-…} | **db.air·db.air.bak 만 지우고 폴더·amb.log·common.air 남김** | 손대지 않음 |
| 방화벽 예외 astxAgent.app | 지움 | **남음** |
| 프록시 예외 lx.astxsvc.com | 지움 (Veraport 가 합친 항목도 나눠 원래대로) | **남음** |
| 영수증 3개 | **남김** | 지움 |

## 그 밖에
- 재시동하면 ASTx 데몬이 프록시 예외 목록을 다시 씀: Veraport 가 합친 한 덩어리를 나누고 lx.astxsvc.com 을 또 추가(중복 2개). 즉 ASTx 가 깔려 있는 동안에는 프록시 항목이 계속 되살아남.
- 구라청소기 실행 중 승인: osascript system.privilege.admin 1회 + 앱의 trust-settings.admin 1회.
- 구라청소기 자체가 남기는 것: ~/Library/Preferences/io.github.hongnamkim.guracleaner.plist, ~/Library/HTTPStorages/io.github.hongnamkim.guracleaner (업데이트 확인).
