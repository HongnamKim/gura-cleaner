# 예전 판 설치 파일 비교 (묶음 18, 2026-12-08 저녁, macOS 27.2 VM)

은행 사이트가 아직 내려주는 예전 판이 지금 목록과 같은 흔적을 남기는지 봤다. 받기·풀어 보기는 가상 맥 안에서만 했고,
목록에 없는 흔적이 나온 Veraport만 가상 맥에 설치해 측정했다(`~/gura-vm-research/runs/oldvera/`).

## 받은 파일

| 파일 | 크기·SHA-256 | 서명 | 결과 |
|---|---|---|---|
| 하나 기업 `https://biz.kebhana.com/sw/wizvera/veraport/down/veraport-g3.pkg` | 3,804,997 · `f983e6e7…a746` | WIZVERA, 공증, 2022-03-03 | **목록에 없는 흔적** (아래) |
| 부산은행 `https://www.busanbank.co.kr/product/install/veraport/down/veraport.pkg` | 1,728,872 · `aa31daa4…9a69` | WIZVERA, 인증서 만료 | **목록에 없는 흔적** (NPAPI 플러그인판, 아래) |
| 하나 기업 `https://biz.kebhana.com/sw/wizvera/delfino/down/delfino-g3.pkg` | 14,855,793 · `3de3f02f…6d0a` | WIZVERA, 2023-08-21 | 경로·설치 기록은 목록과 같다. 인증서는 Veraport 2022판과 같은 고정 인증서 둘 |
| 하나 기업 `https://biz.kebhana.com/sw/interezen/agent/np_v6/macOS_ipinside_3.0.0.12.pkg` | 4,187,772 · `61c4183b…8c50` | interezen, 2020-08-25 | 목록과 같다(`com.interezen.IPinside`, 데몬, 고정 인증서 `7A852FB3…`, 프록시 예외 `127.0.0.1:21300`) |
| 하나 기업 `https://biz.kebhana.com/sw/coocon/bin/iSASService_v2.3.7.pkg` | 11,506,417 · `85b6c0a0…7874` | 서명 없음 | 목록과 같다(`com.coocon.iSASService`, `/Applications/iSASService.app`, 로그인 항목). 자바 기반이라 설치 전 스크립트가 자바를 찾는다 |
| 하나 기업 MaSafeViewer | — | — | 404 |

수협(`suhyup-bank.com/ib20/mnu/PBM01668`)과 현대해상(`direct.hi.co.kr`)은 자동화 브라우저로 첫 화면을 열었지만 설치 파일 주소를 찾지 못했다.

## Veraport 예전 판

### NPAPI 플러그인판 (부산은행)
- 패키지 둘: `com.wizvera.veraport.veraport.Veraport.pkg`(→ `/Library/Internet Plug-Ins/Veraport.plugin` 번들),
  `com.wizvera.veraport.veraport.Uninstaller.pkg`(→ `/Applications/Veraport/Uninstaller.app`). 설치 후 스크립트는 폴더 권한과 `touch`뿐
- 인증서·launchd·프록시 변경 없음. 지금 Safari는 NPAPI 플러그인을 읽지 않으니 오래전에 깔린 맥에 남은 찌꺼기다

### G3 2022판 (하나 기업, veraport.app 3,8,6,1)
- 패키지 하나 `com.wizvera.veraport.veraport.vp20handler.pkg`. 스크립트 이름이 `pre-install4handler`·`post-install4handler`·`post-install`로
  표준이 아니지만 PackageInfo가 셋 다 지정해서 모두 실행된다
- 생긴 것: `/Applications/Veraport/{veraport.app, Uninstaller.app}`(제거 앱 안에 `veraport.sh`·`delfino.sh`·`keysharpnxbiz.sh`),
  `/Library/LaunchAgents/com.wizvera.veraport.plist`(앱 안 plist를 가리키는 심볼릭 링크), `/Library/Internet Plug-Ins/Veraport.plugin`
  (`touch`로 만드는 빈 파일. 플러그인판 위에 깔면 번들이 그대로 남는다)
- **시스템 키체인에 모든 맥에서 같은 인증서 둘**: `WIZVERA-CA-SHA2`(`C=KR, O=WIZVERA`, 자체 서명, CA, SHA-1 `9DE8690DAECF18B1A4ACD2B7CEE9B35FBBA2DDC4`,
  `-r trustRoot`)와 그 CA가 발급한 `127.0.0.1`(`OU=Security`, SHA-1 `4B5FC928A208F9FFFBB0367EC8B3D7F60101BEEB`, `-r trustAsRoot`).
  지금 판처럼 설치마다 만들지 않고 앱에 들어 있는 파일(`wizvera_ca.crt`, `127.0.0.1.der`)을 넣는다
- SSH 설치라 관리자 신뢰는 생기지 않았다(`no user interaction was possible`, 3장과 같은 현상). 화면 설치라면 비밀번호 창 뒤에 생긴다
- 프록시 예외 `127.0.0.1:16105`(기존 항목을 한 문자열로 합치는 버그도 같다), 재시동 뒤 LaunchAgent로 떠서 `127.0.0.1:16105` 대기
- `~/.wizvera` 파일과 LaunchDaemon은 생기지 않았다. 설치 전 스크립트가 `/Library/LaunchDaemons/com.wizvera.veraport.plist`도 지우지만
  어느 판이 만드는지 보지 못해 목록에 넣지 않았다

### 지금 판이 예전 인증서를 못 지운다
지금 판(3장)과 Delfino의 설치 후 스크립트는 `security delete-certificate -c "<파일 경로>" login.keychain`을 부른다. `-c`는 이름을 받으므로
아무것도 지우지 못하고, 대상도 로그인 키체인이다. 그래서 2022판을 쓰다가 업그레이드한 맥에도 시스템 키체인의 고정 루트가 남는다.

### Delfino 2023판 (하나 기업, delfino.app 3.6.9.5)
- 설치 기록 `com.wizvera.delfino`, `/Applications/Delfino`, LaunchAgent, `/Library/Application Support/wizvera/delfino`로 목록과 같다
- `delfino_ca.crt`·`delfino.crt`가 설치마다 만든 것이 아니라 위 `WIZVERA-CA-SHA2`·`127.0.0.1`과 같은 인증서이고, 같은 방식으로 시스템 키체인에 넣는다

### 목록 반영 (`wizvera-veraport`)
- 경로 `/Library/Internet Plug-Ins/Veraport.plugin`
- 인증서 SHA-1 `9DE8690D…DDC4`, `4B5FC928…BEEB`. 127.0.0.1은 발급 인증서 규칙으로도 잡히지만, CA가 먼저 지워진 맥을 위해 지문으로도 넣었다(IPinside와 같은 방식)
- 설치 기록 `com.wizvera.veraport.veraport.vp20handler.pkg`, `com.wizvera.veraport.veraport.Veraport.pkg`, `com.wizvera.veraport.veraport.Uninstaller.pkg`
- 두 제품이 함께 쓰는 고정 인증서는 Veraport 항목에서만 지운다(CrossEX RootCA2를 CrossEX Service 항목에서만 지우는 것과 같은 방식). Delfino 문서에 적었다
- 제거 검증: `verify-cleaner.md` 묶음 19
