# 묶음 2: A∗∗x 제거 비교 — 제작사 제거 앱 vs 구라청소기(11fb7cb) (2026-12-08 오전)
출발 상태: 묶음 1 의 gg-gui(화면 설치기로 6개 제품 설치, A∗∗xLocalCA 관리자 신뢰 있음)를 재시동한 상태. A 는 gg-gui, B 는 그 복제본 gg-gui-cleaner.

| 흔적 | 제작사 제거 앱 | 구라청소기 |
|---|---|---|
| /Applications/Ah∗L∗b/A∗∗x | 지움 (빈 상위 /Applications/Ah∗L∗b 도 지움) | 지움 (빈 상위 /Applications/Ah∗L∗b 남음) |
| LaunchDaemon·LaunchAgent plist, 실행 중 데몬·에이전트 | 지움 | 지움 |
| ~/Library/Application Support/Ah∗L∗b/A∗∗x (a∗∗xcfg.dat) | 지움 (빈 상위 Ah∗L∗b 도 지움) | 지움 (빈 상위 Ah∗L∗b 남음) |
| A∗∗xLocalCA 인증서 + 관리자 신뢰 | 지움 | 지움 (authd: trust-settings.admin by 구라청소기.app) |
| 숨은 폴더 ah∗l∗b/.{0D02314D-…} | **db.air·db.air.bak 만 지우고 폴더·amb.log·common.air 남김** | 손대지 않음 |
| 방화벽 예외 a∗∗xAgent.app | 지움 | **남음** |
| 프록시 예외 lx.a∗∗xsvc.com | 지움 (V∗∗ap∗rt 가 합친 항목도 나눠 원래대로) | **남음** |
| 영수증 3개 | **남김** | 지움 |

## 그 밖에
- 재시동하면 A∗∗x 데몬이 프록시 예외 목록을 다시 씀: V∗∗ap∗rt 가 합친 한 덩어리를 나누고 lx.a∗∗xsvc.com 을 또 추가(중복 2개). 즉 A∗∗x 가 깔려 있는 동안에는 프록시 항목이 계속 되살아남.
- 구라청소기 실행 중 승인: osascript system.privilege.admin 1회 + 앱의 trust-settings.admin 1회.
- 구라청소기 자체가 남기는 것: ~/Library/Preferences/io.github.hongnamkim.guracleaner.plist, ~/Library/HTTPStorages/io.github.hongnamkim.guracleaner (업데이트 확인).
