# 우∗은행 설치 파일 실측 (묶음 15, 2026-12-08 오후, macOS 27.2 VM)

설치 파일 주소: 우∗은행 "프로그램설치 통합 안내"(`https://spot.w∗or∗b∗∗k.com/pot/Dream?withyou=CMCOM0376`)의 다운로드 함수. 실제 파일은 `https://www.w∗or∗b∗∗k.com/download/…`에 있다(spot·svc 도메인은 404).
설치 방식: SSH `sudo installer`. 측정 스크립트 `tools/measure-batch6.sh`.

## IPin∗∗∗e LWS 3.0.0.23 (`/download/IPin∗∗∗e/macOS_ipin∗∗∗e_3.0.0.23.pkg`, 서버 갱신 2026-12-03)
- SHA-256 533231ac…269b, i∗∗∗re∗en co., Ltd. (BQNTQCRV77), 공증, 서명 2026-07-28
- `/Applications/IPin∗∗∗e.app`, `/Library/LaunchDaemons/com.i∗∗∗re∗en.n∗∗daemon.plist`, 영수증 `com.i∗∗∗re∗en.IPin∗∗∗e`, 프록시 예외 `127.0.0.1:21300`, `127.0.0.1:21400`,
  I∗∗∗RE∗EN CA `32E9401F…`(설치 때 생성, subject DN이 목록 값과 같음)
- 홈∗스판(2025-09)과 같다. 목록을 고치지 않았다

## Ah∗L∗b Safe Transaction (`/download/A∗∗X2/a∗∗x.dmg`, 서버 갱신 2022-01-18)
- SHA-256 2ea09fa3…6031, Ah∗L∗b, INC. (G99MLRF664), 공증, 서명 2022-01-05. pkg-ref `com.ah∗l∗b.a∗∗x.Ah∗L∗b.pkg`, `com.ah∗l∗b.a∗∗xd.pkg`
- 영수증 4개: `com.ah∗l∗b.a∗∗x.Ah∗L∗b.pkg`, `com.ah∗l∗b.a∗∗xd.pkg`, `com.ah∗l∗b.a∗∗xagent.pkg`, **`com.ah∗l∗b.a∗∗x.integrity.pkg`(목록에 없던 것)**
- `/Applications/Ah∗L∗b/A∗∗x`, `/Library/LaunchDaemons/com.ah∗l∗b.a∗∗xd.plist`(system `com.a∗∗x.firewall.Daemon`), `/Library/LaunchAgents/com.ah∗l∗b.a∗∗xagent.plist`(`com.a∗∗x.firewall.Agent`),
  `~/Library/Application Support/Ah∗L∗b/A∗∗x/externConfig.plist.enc`, 시스템 키체인 A∗∗xRoot2 `E6E5C1EB…`(고정), 방화벽 앱 예외 `a∗∗xAgent.app`, 프록시 예외 `lx.a∗∗xsvc.com`
- 에이전트 설치 후 스크립트: `sudo -u $USER launchctl load /Library/LaunchAgents/com.ah∗l∗b.a∗∗xagent.plist`. 명령줄 설치에서는 `$USER`가 root라 시스템 영역에 올라간다(AO∗ 방화벽과 같은 문제, 설치 로그에 launchctl 경고). 재시동 뒤에는 gui 영역
- 목록 반영: 설치 기록 `com.ah∗l∗b.a∗∗x.integrity.pkg` 추가, 에이전트를 시스템 영역에서도 내림

### 에이전트 내리기 확인 (`tools/a∗∗x-bootout.sh`, 루트 스크립트의 `bootout`·`killexact`와 같은 함수)
```
gg-a∗∗x-w∗o∗i(재시동 뒤, 사용자 영역):    전 system=0 gui=1 → bootout gui/501, system 모두 0 → 후 0/0, 프로세스 없음
gg-a∗∗x-sys(명령줄 설치 직후, 시스템 영역): 전 system=1 gui=0 → bootout 모두 0 → 10초 뒤 0/0, 프로세스 없음
```
