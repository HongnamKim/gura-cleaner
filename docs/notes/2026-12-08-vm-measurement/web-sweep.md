# 사이트 훑기와 남은 후보 실측 (2026-12-09 새벽)

목록 확장 후보(To∗∗∗En n∗∗eb, K∗yS∗a∗p Biz, 삼∗카드 Mag∗∗∗i∗eNX, 스크립트로 그려지는 안내 페이지)를 정리하려고
가상 맥 Safari를 WebDriver로 열어 금융·공공 사이트를 훑었다. 페이지와 스크립트는 가상 맥 안에서 읽고, 메인 맥에는 찾은 문자열과 화면 사진만 가져왔다.
받기·설치는 모두 가상 맥 안에서만 했다.

- 도구: `tools/web.sh`(gg-base 복제본에 safaridriver를 켜고 터널을 연다), `tools/webprobe.py`(페이지·iframe·불러온 스크립트에서 `.pkg`·`.dmg`와 제품 이름을 찾는다),
  `tools/webeval.py`(페이지에서 JS 식 하나를 평가한다), `tools/sweep.sh`(여러 사이트를 차례로)
- 웹 방화벽이 명령줄 요청을 막는 곳(전∗∗송 설치 파일, 신∗ `bank.s∗∗nh∗n.com`, 현∗해상 다이렉트)은 머리글을 바꿔 통과하지 않았다

## 후보별 결론

| 후보 | 결과 |
|---|---|
| K∗yS∗a∗p Biz | 우∗카드·국∗연금 EDI가 맥 pkg를 내려준다. 실측해 목록에 넣었다(아래 묶음 22) |
| 삼∗카드 Mag∗∗∗i∗eNX | `Mag∗∗∗i∗e4NX.pkg`, SHA-256 `61f24833…`로 홈∗스판과 같은 파일. 새로 넣을 것 없음 |
| To∗∗∗En n∗∗eb | 건∗보험 EDI는 맥이면 `http://download.r∗∗nsecure.com/To∗∗∗Enn∗∗eb/n∗∗c/T∗∗eb_Installer.pkg`를 내려주게 되어 있지만 404다(같은 폴더의 윈도우 exe는 200). 사이트 안 경로는 오류 페이지로 넘어간다. 지금은 받을 수 없다 |
| 메∗츠화재 K∗yS∗a∗p Biz·To∗∗∗En n∗K∗y·NX∗ir∗∗∗ll·KSC∗∗∗∗elay | 다운로드 함수가 윈도우 exe만 내려준다. Safari는 "통합설치 미지원" |
| S∗제∗ | V∗∗ap∗rt, C∗o∗s∗eb EX, A∗∗x, IPin∗∗∗e뿐(모두 목록에 있음) |
| 신∗은행 개인 | 로그인 화면이 C∗o∗s∗eb EX, KSC∗∗∗∗elay nx, To∗∗∗En n∗K∗y(`n∗k∗y.pkg`), A∗∗x를 쓴다(모두 목록에 있음). 이니∗ HTML5 인증서 창의 선택 도구 `I∗∗Cert∗t∗l_for_mac_v1.0.dmg`("인증서 가져오기 프로그램", 광∗은행도 같음)는 서버가 명령줄 요청에 응답하지 않아 받지 못했다 |
| 전∗∗송 | An∗S∗∗n4PC `an∗s∗∗n4pc_mac_universal_v1.1.5.3.pkg`(목록은 1.1.5.0으로 측정). 웹 방화벽이 막아 받지 못했다. I∗N∗∗IX는 윈도우 exe뿐 |
| 국∗연금 EDI | K∗yS∗a∗p Biz 2.1, To∗∗∗En n∗K∗y pkg. n∗∗eb 설정 파일은 404 |

## 훑은 사이트 (sweep1, 27곳)

이미 목록에 있는 제품만 나온 곳: 광∗은행(C∗o∗s∗eb EX, IPin∗∗∗e, I∗∗Cert∗t∗l), 인터넷등∗소(To∗∗∗En n∗K∗y), 나∗∗터(A∗∗x, Mag∗∗∗i∗e4NX_230913 — 2026-12-08에 측정한 판),
롯∗카드(nP∗o∗e∗t), K∗국∗카드(Del∗∗∗o G3 — `3de3f02f…`, 예전 판 비교에서 하∗ 기업과 같은 파일), 현∗해상 다이렉트(V∗∗ap∗rt, Del∗∗∗o, nP∗o∗e∗t — 서버가 400을 돌려줘 받지 못함), 수∗(V∗∗ap∗rt, 이미지 설명만).
첫 화면에서 설치 파일이 보이지 않은 곳: 신∗, 산∗, 새마∗금고, 전∗, i∗뱅크, 위∗스, 나이∗, 국민건∗보험, 하∗카드, 신∗카드, 삼∗화재, D∗손보, 교∗, 근∗∗지공단.
페이지를 열지 못한 곳: 제∗은행, 현∗카드, B∗카드, N∗농∗카드, 한∗손보.

새 제품: 우∗국예금이 To∗∗∗En nx∗ir∗∗∗ll 맥 pkg를 내려준다(아래 묶음 24).

## 묶음 22: K∗yS∗a∗p Biz (2026-12-09 00:45~00:53)

| 설치 파일 | 크기·SHA-256 | 서명 |
|---|---|---|
| 우∗카드 `https://pc.w∗ori∗∗∗d.com/dcpc/r∗∗nx/ks∗∗z/module/KS∗∗z_Installer_Mac.pkg` | 29,624,473 · `e9f1903e…71d7` | R∗∗nSecure (9TKT2BJHQF), 공증, 2024-08-29. `com.r∗∗nsecure.KS∗∗z` 2.2.0.3110 |
| 국∗연금 EDI `https://edi.n∗s.or.kr/r∗∗nnx/ks∗∗z/module/KS∗∗z_Installer_Mac.pkg` | 29,340,181 · `ddbd40fe…` | 같은 서명자, 공증, 2023-02-28. 같은 ID 2.1.0.2961 |

`measure.sh`로 SSH 설치 → 재시동 비교(`~/gura-vm-research/runs/ks∗∗z`, `ks∗∗z21`). 두 판의 차이는 앱 폴더 이름(`K∗yS∗a∗p biz v2.2`/`v2.1`)뿐이다.

- 생긴 것: `/Applications/K∗yS∗a∗p biz v2.x/UnInstallbiz.app`, `/Library/Application Support/r∗∗nsecure/biz/{KS∗∗zMain.dylib, bizapp.app}`, `/Library/Frameworks/KS∗∗zApp.framework`,
  `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/biz.json`, 설치 기록 `com.r∗∗nsecure.KS∗∗z`
- 함께 생긴 것(기존 항목): To∗∗∗En EX(`/Applications/Cro∗∗∗X/to∗∗∗enex`, `Cro∗∗∗X/to∗∗∗enex` 폴더, 크롬·파이어폭스 연결 파일, `npr∗∗nto∗∗∗enex.plugin`),
  Cro∗∗∗X Service(`batch.zip`을 풀어 `cro∗∗∗x-service-install.sh` 실행, 사용자 LaunchAgent `kr.co.i∗il∗∗e.cro∗∗∗x-service`, `*:34581` 대기), 시스템 키체인 i∗iL∗∗E Cro∗∗∗X RootCA2 `DC2F16A0…`
- 설치 후 스크립트: 페이로드가 `/Library` 바로 아래에 둔 파일을 `post_install`이 제자리로 옮기고 스스로 지운다(재시동 뒤 `/Library/biz.json` 같은 임시 위치는 남지 않았다).
  설치 전 스크립트는 같은 판의 앱 폴더만 지운다
- 제작사 제거 앱 `UnInstallbiz`의 문자열: `/bin/rm -r …/to∗∗∗enex/biz.json …/r∗∗nsecure/biz /Library/Frameworks/KS∗∗zApp.framework /Applications/K∗yS∗a∗p\ biz\ v2.2`. 설치 기록은 지우지 않는다
- `bizapp`은 재시동 뒤 떠 있지 않았다(Cro∗∗∗X Service가 필요할 때 띄운다). 실행 파일 `bizapp.app/Contents/MacOS/bizapp`을 프로세스 목록에 넣었다
- 같은 ID의 2.1을 2.2 위에 덧설치하면 업그레이드로 처리되어 `v2.2` 폴더가 지워진다(검증 묶음 23)

## 묶음 24: To∗∗∗En nx∗ir∗∗∗ll (2026-12-09 01:08~01:10)

설치 파일 `https://www.ep∗st∗∗∗k.go.kr/sw/r∗∗nnx/n∗∗w/module/T∗∗W_Installer.pkg`(우∗국예금 `n∗∗w_config.js`가 맥에 내려주는 주소). 5,033,583바이트,
SHA-256 `1d1f58cb…7100`, Developer ID Installer: Ze∗o∗∗y Security (4JDT7867UN), 서명 2020-11-23, **애플 공증 없음**. `com.r∗∗nsecure.To∗∗∗En-nx∗ir∗∗∗ll` 1.0.0.1.
앱과 커널 확장은 인텔(x86_64) 전용이다. `measure.sh`로 SSH 설치 → 재시동 비교(`~/gura-vm-research/runs/n∗∗w`).

- 설치 후 스크립트: LaunchDaemon `com.o∗xk∗∗∗el.T∗∗WNet`을 `load -w`, 커널 확장을 `/Library/Extensions/T∗∗WNet.kext`로 복사하고 `kextload`(Apple 실리콘이라 실패),
  안에 든 `Cro∗∗∗XService_Install.pkg`와 `r∗∗n_to∗∗∗enex_Install.pkg`를 `installer`로 설치한 뒤 두 pkg를 지운다
- 생긴 것: `/Applications/r∗∗nsecure/To∗∗∗Ennx∗ir∗∗∗ll/{To∗∗∗En_nx∗ir∗∗∗ll.app, T∗∗WNet.kext, T∗∗W_Uninstaller.pkg}`, `/Library/Extensions/T∗∗WNet.kext`,
  `/Library/LaunchDaemons/com.o∗xk∗∗∗el.T∗∗WNet.plist`(Label `com.o∗xk∗∗∗el.T∗∗WNet`, `/sbin/kextload /Library/Extensions/T∗∗WNet.kext`, RunAtLoad),
  `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/{nx∗ir∗∗∗ll.json, nx∗ir∗∗∗ll/libCro∗∗∗XClient.dylib}`, 설치 기록 `com.r∗∗nsecure.To∗∗∗En-nx∗ir∗∗∗ll`
- 함께 생긴 것(기존 항목): To∗∗∗En EX(설치 기록 `kr.co.i∗il∗∗e.pkg.Cro∗∗∗XPackage`, to∗∗∗enex 1.0.1.1106), Cro∗∗∗X Service(`kr.co.i∗il∗∗e.pkg.Cro∗∗∗XServicePackage`), 시스템 키체인 RootCA2 `DC2F16A0…`
- 재시동 뒤: 시스템 launchd에 `com.o∗xk∗∗∗el.T∗∗WNet`이 올라 있지만(kextload가 끝나 프로세스 없음) 적재된 커널 확장은 없다. 백그라운드 항목에 이 plist가 "legacy daemon"으로 잡힌다
- 제작사 제거 패키지 `T∗∗W_Uninstaller.pkg`(gg-n∗∗w-un에서 SSH로 실행, `runs/n∗∗w-un`): 지운 것은 `/Applications/r∗∗nsecure` 전체와 `nx∗ir∗∗∗ll.json`뿐이다.
  LaunchDaemon, `/Library/Extensions/T∗∗WNet.kext`, `nx∗ir∗∗∗ll` 폴더, 설치 기록이 남고 설치 기록 `com.mygreatcompany.pkg.T∗∗WUninstaller`가 새로 생긴다.
  스크립트는 있지도 않은 `to∗∗∗enex/libCro∗∗∗XClient.dylib`를 지우려 한다(실제 파일은 `to∗∗∗enex/nx∗ir∗∗∗ll/` 안에 있다)
- 목록: To∗∗∗En n∗K∗y의 `T∗∗HD.kext`처럼 적재되지 않은 커널 확장은 정확한 경로의 파일로 지운다. 상위 `/Applications/r∗∗nsecure`는 To∗∗∗En n∗∗eb도 쓰므로 남긴다

## nP∗o∗e∗t Online Security 새 판 (2026-12-09 01:10~01:12)

삼∗카드·롯∗카드·우∗카드가 내려주는 `https://supdate.np∗o∗e∗t.net/np∗o∗e∗t/n∗s_service/mac/setup/nP∗o∗e∗tOnlineSecurityV1.dmg`는 측정한 판
(`update.np∗o∗e∗t.net`, `8c8667ce…`, 2025-09-23 서명)과 다른 파일이다. SHA-256 `df670bd6…`, I∗∗A Internet, 공증, 서명 2026-12-02.
`measure.sh`로 SSH 설치 → 재시동 비교(`~/gura-vm-research/runs/n∗s2612`).

- 하위 패키지 31개: 측정한 32개에서 `com.np∗o∗e∗t.np∗o∗e∗tOnlineSecurityV1.kcdmn.dylib.pkg`(키보드보안 데몬)가 빠졌다. 설치 후 스크립트가
  "KVE-2026-1633"을 이유로 예전 `NPK/kcdmn.dylib`를 지우고, 키보드보안 커널(ke∗∗∗ypt)이 올라 있으면 내린다
- 설치 후 스크립트가 지우는 예전 인증서 이름에 `I∗∗A Internet Co., Ltd. G2`가, 신뢰가 없으면 지우는 이름에 `I∗∗A Internet Co., Ltd. PF∗`가 더해졌다.
  이번 설치·재시동에서 생긴 인증서는 로그인 키체인의 `I∗∗A Internet Co., Ltd. G3`(자체 서명, 1년, `F6E37960…`) 하나로 측정한 판과 같다. PF∗는 생기지 않았다
- 생긴 파일은 앱 폴더 안의 임의 이름 파일 2개와 빠진 `kcdmn.dylib`를 빼면 측정한 판과 같다. launchd(`com.np∗o∗e∗t.n∗s∗∗t∗∗mn` 시스템, `com.np∗o∗e∗t.n∗∗∗sg∗ox` 사용자)도 같다
- 목록은 고치지 않는다. PF∗ 인증서는 만드는 경우를 보지 못해 넣지 않았다(이름만으로는 지우지 않는다)
