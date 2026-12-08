# 우리은행 설치 파일 실측 (묶음 15, 2026-12-08 오후, macOS 27.2 VM)

설치 파일 주소: 우리은행 "프로그램설치 통합 안내"(`https://spot.wooribank.com/pot/Dream?withyou=CMCOM0376`)의 다운로드 함수. 실제 파일은 `https://www.wooribank.com/download/…`에 있다(spot·svc 도메인은 404).
설치 방식: SSH `sudo installer`. 측정 스크립트 `tools/measure-batch6.sh`.

## IPinside LWS 3.0.0.23 (`/download/IPinside/macOS_ipinside_3.0.0.23.pkg`, 서버 갱신 2026-12-03)
- SHA-256 533231ac…269b, interezen co., Ltd. (BQNTQCRV77), 공증, 서명 2026-07-28
- `/Applications/IPinside.app`, `/Library/LaunchDaemons/com.interezen.nwsdaemon.plist`, 영수증 `com.interezen.IPinside`, 프록시 예외 `127.0.0.1:21300`, `127.0.0.1:21400`,
  INTEREZEN CA `32E9401F…`(설치 때 생성, subject DN이 목록 값과 같음)
- 홈택스판(2025-09)과 같다. 목록을 고치지 않았다

## AhnLab Safe Transaction (`/download/ASTX2/astx.dmg`, 서버 갱신 2022-01-18)
- SHA-256 2ea09fa3…6031, AhnLab, INC. (G99MLRF664), 공증, 서명 2022-01-05. pkg-ref `com.ahnlab.astx.AhnLab.pkg`, `com.ahnlab.astxd.pkg`
- 영수증 4개: `com.ahnlab.astx.AhnLab.pkg`, `com.ahnlab.astxd.pkg`, `com.ahnlab.astxagent.pkg`, **`com.ahnlab.astx.integrity.pkg`(목록에 없던 것)**
- `/Applications/AhnLab/ASTx`, `/Library/LaunchDaemons/com.ahnlab.astxd.plist`(system `com.astx.firewall.Daemon`), `/Library/LaunchAgents/com.ahnlab.astxagent.plist`(`com.astx.firewall.Agent`),
  `~/Library/Application Support/AhnLab/ASTx/externConfig.plist.enc`, 시스템 키체인 ASTxRoot2 `E6E5C1EB…`(고정), 방화벽 앱 예외 `astxAgent.app`, 프록시 예외 `lx.astxsvc.com`
- 에이전트 설치 후 스크립트: `sudo -u $USER launchctl load /Library/LaunchAgents/com.ahnlab.astxagent.plist`. 명령줄 설치에서는 `$USER`가 root라 시스템 영역에 올라간다(AOS 방화벽과 같은 문제, 설치 로그에 launchctl 경고). 재시동 뒤에는 gui 영역
- 목록 반영: 설치 기록 `com.ahnlab.astx.integrity.pkg` 추가, 에이전트를 시스템 영역에서도 내림

### 에이전트 내리기 확인 (`tools/astx-bootout.sh`, 루트 스크립트의 `bootout`·`killexact`와 같은 함수)
```
gg-astx-woori(재시동 뒤, 사용자 영역):    전 system=0 gui=1 → bootout gui/501, system 모두 0 → 후 0/0, 프로세스 없음
gg-astx-sys(명령줄 설치 직후, 시스템 영역): 전 system=1 gui=0 → bootout 모두 0 → 10초 뒤 0/0, 프로세스 없음
```
