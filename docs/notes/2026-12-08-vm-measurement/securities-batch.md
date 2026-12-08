# 증권사 설치 파일 실측 (묶음 16, 2026-12-08 저녁, macOS 27.2 VM)

설치 방식: 가상 맥(gg-base 복제본 gg-skcert)을 화면 있게 띄우고, SSH로 받은 설치 파일의 설치 앱을 사용자 세션에서 열었다.
화면 클릭은 데스크톱 앱의 computer use로 Tart 창을 조작했고, 비밀번호 창은 소유자가 입력했다. 기록·비교는 `measure.sh`와 같은 `guest-snapshot.sh`·`snap-diff.sh`.

## SignKorea SKCertService (유안타증권 `https://www.myasset.com/common/security/KOSInstaller/SKCertService/SKCertServiceSetup.dmg`)

- 주소 출처: `https://www.myasset.com/common/security/security.js`
- dmg: 6,861,228바이트, SHA-256 `bd361236…19ce`. 안에 pkg가 없고 설치 앱 `SKCertServiceInstaller.app` 하나만 있다
  (`com.signkorea.SKCertServiceInstaller`, Developer ID Application: KOREA SECURITIES COMPUTER CORPORATION (SU93883EM6), 공증, 서명 2024-02-16, x86_64)
- 설치 앱에는 제작사 빌드 맥의 격리 표시(`com.apple.quarantine`, 2024-02-16 네이버 웨일)가 붙어 있다. 가상 맥은 App Store 앱만 허용(`developer id disabled`)이라 막혔다.
  설정은 그대로 두고 설치 앱을 `/private/var/tmp`로 복사해 격리 표시만 지운 뒤 열었다(서명 검증 통과)
- 설치 앱의 Resources에 `SKCertService.app`(2.5.33, x86_64)과 `NPKI/<기관>/<지문>_<번호>.der` 24개가 들어 있다

### 설치 순서 (화면)
1. "SKCertService 설치를 진행합니다. 계속하시겠습니까?" → 확인
2. "최상위인증기관 인증서 신뢰성 확인" 창: KISA RootCA 1·4의 SHA-256을 보여 주고 KISA 홈페이지에서 확인하라고 안내 → 확인
3. "설치가 완료되었습니다." → 확인. **관리자 비밀번호를 묻지 않는다.** 모든 파일이 사용자 권한으로 들어간다
4. 설치 직후 macOS 알림: "SKCertServiceInstaller can run in the background"(백그라운드 항목 등록), "App Update Required"(인텔 앱)
5. 곧이어 SKCertService가 뜨고 "You are making changes to your Certificate Trust Settings"(SKCertService) 비밀번호 창 → 소유자가 입력

### 생긴 것
- `/Applications/SKCertService.app`(admin:staff) — 실행 중, `127.0.0.1:14098` 대기. gui 앱 레이블 `application.com.signkorea.SKCertService.…`만 생기고 launchd plist는 없다
- `~/Library/Preferences/NPKI/{CrossCert, KICA, KISA, NCASign, SignKorea, TradeSign, yessign}/*.der` 24개: 공인인증 기관 루트 인증서.
  인계 문서는 문자열을 보고 `/Library/Preferences/NPKI`라고 적었지만 실제로는 사용자 홈 아래에 썼다. 공동인증서 폴더라 지우지 않는다(안전 규칙 1)
- `~/Library/SKCert/{conf(빈 폴더), log/2026-12/rmd_2026-12-08.log}`
- `~/Library/SignKorea/SKCertSecurityService/log/2026-12/mss_2026-12-08.log`
- `~/Library/santiago/{configuration.Santiago, rootCertificate.der, sslCertificate.der}`
  - `rootCertificate.der`: `C=KR, O=Personal, OU=SignKorea NA, CN=Root`, 자체 서명, CA:TRUE, 설치 시각 하루 전부터 1년, 일련번호 E2, SHA-1 `EA717765…3571`
  - `sslCertificate.der`: `CN=127.0.0.1`(같은 O·OU), 위 Root가 발급, SAN IP 127.0.0.1, 일련번호 E3. **키체인에는 넣지 않는다**
  - `configuration.Santiago`: 두 인증서와 키가 든 이진 파일
- 로그인 키체인: Root 인증서(SHA-1 `EA717765…3571`) + 비밀번호 입력 후 **사용자 신뢰** 1건(신뢰 설정 0개 = 항상 신뢰)
- 백그라운드 항목(sfltool): `SKCertService`(type app, `2.com.signkorea.SKCertService`, enabled·allowed·notified), 개발자 그룹 `SKCertServiceInstaller`(KOREA SECURITIES COMPUTER CORPORATION)
- 설치 기록·시스템 키체인·관리자 신뢰·프록시·방화벽·시스템 확장 변경 없음

### 재시동 뒤
- 로그인하면 SKCertService가 저절로 뜨고 `127.0.0.1:14098`에서 대기한다. 비밀번호 창은 다시 뜨지 않는다
- 새로 생긴 파일은 로그 한 줄뿐

### 실행 파일에서 본 것
- `%s/Library/Preferences/NPKI/SignKorea/config.json`을 읽는다(이번 설치에서는 생기지 않음. 공동인증서 폴더라 어차피 지우지 않는다)
- `Santiago`는 SignKorea 로컬 서버 모듈 이름이다(`SantiagoSecurityService.bundle`, `skcert.santiago`, `santiago.json`). 다른 SignKorea 제품이 같은 `~/Library/santiago`를 쓸 수 있어 만든 파일 셋만 지운다

### 목록 반영 (`signkorea-skcertservice`)
- 프로세스 `/Applications/SKCertService.app/Contents/MacOS/SKCertService`
- 경로 `/Applications/SKCertService.app`, `~/Library/SKCert`, `~/Library/SignKorea/SKCertSecurityService`, `~/Library/santiago`의 파일 셋
- 인증서: subject DN 전체 일치(`CN=Root, OU=SignKorea NA, O=Personal, C=KR`) + 자체 서명. CN만 `Root`인 다른 인증서는 잡지 않는다(테스트)
- 안내: 로그인 항목(iSASService와 같은 문구)
- 남김: NPKI 안의 기관 루트 24개, 상위 `~/Library/SignKorea`, `~/Library/santiago`
- 제거 검증: `verify-cleaner.md` 묶음 17

## 다른 증권사 확인 (같은 날 저녁, 가상 맥 Safari WebDriver)

유안타 외 증권사도 SKCertService를 받게 하는지 보려고 10곳(키움, 미래에셋, 한국투자, KB, 신한, NH, 삼성, 대신, 하나, 유안타)의
첫 화면과 그 화면이 불러오는 스크립트에서 `SKCertService`·`KOSInstaller`·`.dmg`·`.pkg` 단서를 찾았다. 받기·설치는 모두 가상 맥 안에서만 했다.

- SKCertService 설치 파일 주소는 유안타증권(`/common/security/security.js`)에만 있었다
- 키움증권: 코스콤 웹 스크립트(`vestsign.js`, `koscom_cert.js`)와 ASTx를 불러온다. 설치 파일 주소는 나오지 않았다
- 한국투자증권: 개발자 도구 감지 경고 창이 자동화 브라우저를 멈춰 더 보지 않았다(우회하지 않았다)
- 나머지는 첫 화면에서 설치 안내 페이지를 찾지 못했다. 로그인 뒤 화면은 보지 않았다

## 한국투자증권 Veraport 4.0.1.0 (묶음 20, 같은 날 18:25~)

한국투자증권은 자동화 브라우저를 막아서, 가상 맥(gg-base 복제본 gg-kis)을 화면 있게 띄우고 Safari에 첫 화면만 열어 둔 뒤
소유자가 직접 설치 안내까지 들어가 설치 파일을 받았다. 받은 파일을 풀어 보고 SSH `sudo installer`로 설치해 측정했다(`~/gura-vm-research/runs/kis/`).

- 받은 파일: `https://securities.koreainvestment.com/tfcommon/js/veraport/down/veraport-g3.pkg`
  (참조 페이지 `/main/customer/systemdown/install_non_activex_tobe.jsp?P_name=IPinsideLWS`). 4,145,864바이트, SHA-256 `9f05eb4d…9d7f`,
  WIZVERA(C86MGS2A3T), 공증, 서명 2025-10-14. 3장에서 측정한 판(서명 2023-03-20)보다 새 판이다
- 구성 패키지 하나 `com.wizvera.vp20handler`(목록과 같다), `/Applications/Veraport/{veraport.app 4,0,1,0, VeraportUninstaller.app}`.
  앱 안에 Mozilla 루트 인증서 묶음 `cacert.pem`(137개)이 있지만 키체인에 넣지 않는다
- **달라진 점: 설치마다 만드는 CA·127.0.0.1 인증서 파일을 `~/.wizvera`가 아니라 `/Library/Application Support/wizvera/veraport/`에 둔다**
  (`veraport_ca.crt`, `veraport.crt`, `veraport.dat`, root:admin). 설치 후 스크립트가 `veraport -c`를 root로 실행해 만든다.
  상위 `/Library/Application Support/wizvera`도 이때 생기지만 Delfino 등과 함께 쓰는 폴더라 남긴다
- 인증서: `C=KR, O=WIZVERA, CN=VERAPORT-CA`(자체 서명, CA, 20년)와 그 CA가 발급한 `CN=127.0.0.1`(SAN IP 127.0.0.1)을 시스템 키체인에 넣는다.
  목록의 VERAPORT-CA 규칙과 같다. SSH 설치라 관리자 신뢰는 생기지 않았다(3장과 같은 현상)
- LaunchAgent `com.wizvera.veraport`(심볼릭 링크), 프록시 예외 `127.0.0.1:16105`(한 문자열로 합치는 버그도 같다)는 지금 목록과 같다
- 설치 후 스크립트의 `chmod`·`chown`은 경로를 `"/Library/Application\ Support/wizvera"`로 따옴표 안에 역슬래시를 넣어 실패한다(동작에는 영향 없음)
- 목록 반영: 경로 `/Library/Application Support/wizvera/veraport` 하나를 Veraport 항목에 추가했다. 제거 검증: `verify-cleaner.md` 묶음 21
