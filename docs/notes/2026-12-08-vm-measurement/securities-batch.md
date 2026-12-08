# 증권사 설치 파일 실측 (묶음 16, 2026-12-08 저녁, macOS 27.2 VM)

설치 방식: 가상 맥(gg-base 복제본 gg-sk∗∗rt)을 화면 있게 띄우고, SSH로 받은 설치 파일의 설치 앱을 사용자 세션에서 열었다.
화면 클릭은 데스크톱 앱의 computer use로 Tart 창을 조작했고, 비밀번호 창은 소유자가 입력했다. 기록·비교는 `measure.sh`와 같은 `guest-snapshot.sh`·`snap-diff.sh`.

## S∗g∗∗∗rea SK∗∗rtService (유안∗증권 `https://www.m∗∗∗set.com/common/security/KOSIns∗∗∗∗∗r/SK∗∗rtService/SK∗∗rtServiceSetup.dmg`)

- 주소 출처: `https://www.m∗∗∗set.com/common/security/security.js`
- dmg: 6,861,228바이트, SHA-256 `bd361236…19ce`. 안에 pkg가 없고 설치 앱 `SK∗∗rtServiceInstaller.app` 하나만 있다
  (`com.s∗g∗∗∗rea.SK∗∗rtServiceInstaller`, Developer ID Application: KO∗EA ∗EC∗RIT∗∗S C∗∗∗UT∗∗ ∗ORP∗∗A∗ION (SU93883EM6), 공증, 서명 2024-02-16, x86_64)
- 설치 앱에는 제작사 빌드 맥의 격리 표시(`com.apple.quarantine`, 2024-02-16 네이버 웨일)가 붙어 있다. 가상 맥은 App Store 앱만 허용(`developer id disabled`)이라 막혔다.
  설정은 그대로 두고 설치 앱을 `/private/var/tmp`로 복사해 격리 표시만 지운 뒤 열었다(서명 검증 통과)
- 설치 앱의 Resources에 `SK∗∗rtService.app`(2.5.33, x86_64)과 `NPKI/<기관>/<지문>_<번호>.der` 24개가 들어 있다

### 설치 순서 (화면)
1. "SK∗∗rtService 설치를 진행합니다. 계속하시겠습니까?" → 확인
2. "최상위인증기관 인증서 신뢰성 확인" 창: KISA RootCA 1·4의 SHA-256을 보여 주고 KISA 홈페이지에서 확인하라고 안내 → 확인
3. "설치가 완료되었습니다." → 확인. **관리자 비밀번호를 묻지 않는다.** 모든 파일이 사용자 권한으로 들어간다
4. 설치 직후 macOS 알림: "SK∗∗rtServiceInstaller can run in the background"(백그라운드 항목 등록), "App Update Required"(인텔 앱)
5. 곧이어 SK∗∗rtService가 뜨고 "You are making changes to your Certificate Trust Settings"(SK∗∗rtService) 비밀번호 창 → 소유자가 입력

### 생긴 것
- `/Applications/SK∗∗rtService.app`(admin:staff) — 실행 중, `127.0.0.1:14098` 대기. gui 앱 레이블 `application.com.s∗g∗∗∗rea.SK∗∗rtService.…`만 생기고 launchd plist는 없다
- `~/Library/Preferences/NPKI/{C∗∗∗sCe∗t, K∗∗A, KISA, NC∗∗∗gn, S∗g∗∗∗rea, T∗a∗∗Si∗n, y∗∗si∗n}/*.der` 24개: 공인인증 기관 루트 인증서.
  인계 문서는 문자열을 보고 `/Library/Preferences/NPKI`라고 적었지만 실제로는 사용자 홈 아래에 썼다. 공동인증서 폴더라 지우지 않는다(안전 규칙 1)
- `~/Library/SK∗∗rt/{conf(빈 폴더), log/2026-12/rmd_2026-12-08.log}`
- `~/Library/S∗g∗∗∗rea/SK∗∗rtSecurityService/log/2026-12/mss_2026-12-08.log`
- `~/Library/sa∗t∗∗go/{configuration.Sa∗t∗∗go, rootCertificate.der, sslCertificate.der}`
  - `rootCertificate.der`: `C=KR, O=Personal, OU=S∗g∗∗∗rea NA, CN=Root`, 자체 서명, CA:TRUE, 설치 시각 하루 전부터 1년, 일련번호 E2, SHA-1 `EA717765…3571`
  - `sslCertificate.der`: `CN=127.0.0.1`(같은 O·OU), 위 Root가 발급, SAN IP 127.0.0.1, 일련번호 E3. **키체인에는 넣지 않는다**
  - `configuration.Sa∗t∗∗go`: 두 인증서와 키가 든 이진 파일
- 로그인 키체인: Root 인증서(SHA-1 `EA717765…3571`) + 비밀번호 입력 후 **사용자 신뢰** 1건(신뢰 설정 0개 = 항상 신뢰)
- 백그라운드 항목(sfltool): `SK∗∗rtService`(type app, `2.com.s∗g∗∗∗rea.SK∗∗rtService`, enabled·allowed·notified), 개발자 그룹 `SK∗∗rtServiceInstaller`(KO∗EA ∗EC∗RIT∗∗S C∗∗∗UT∗∗ ∗ORP∗∗A∗ION)
- 설치 기록·시스템 키체인·관리자 신뢰·프록시·방화벽·시스템 확장 변경 없음

### 재시동 뒤
- 로그인하면 SK∗∗rtService가 저절로 뜨고 `127.0.0.1:14098`에서 대기한다. 비밀번호 창은 다시 뜨지 않는다
- 새로 생긴 파일은 로그 한 줄뿐

### 실행 파일에서 본 것
- `%s/Library/Preferences/NPKI/S∗g∗∗∗rea/config.json`을 읽는다(이번 설치에서는 생기지 않음. 공동인증서 폴더라 어차피 지우지 않는다)
- `Sa∗t∗∗go`는 S∗g∗∗∗rea 로컬 서버 모듈 이름이다(`Sa∗t∗∗goSecurityService.bundle`, `sk∗∗rt.sa∗t∗∗go`, `sa∗t∗∗go.json`). 다른 S∗g∗∗∗rea 제품이 같은 `~/Library/sa∗t∗∗go`를 쓸 수 있어 만든 파일 셋만 지운다

### 목록 반영 (`s∗g∗∗∗rea-sk∗∗rtservice`)
- 프로세스 `/Applications/SK∗∗rtService.app/Contents/MacOS/SK∗∗rtService`
- 경로 `/Applications/SK∗∗rtService.app`, `~/Library/SK∗∗rt`, `~/Library/S∗g∗∗∗rea/SK∗∗rtSecurityService`, `~/Library/sa∗t∗∗go`의 파일 셋
- 인증서: subject DN 전체 일치(`CN=Root, OU=S∗g∗∗∗rea NA, O=Personal, C=KR`) + 자체 서명. CN만 `Root`인 다른 인증서는 잡지 않는다(테스트)
- 안내: 로그인 항목(i∗∗SService와 같은 문구)
- 남김: NPKI 안의 기관 루트 24개, 상위 `~/Library/S∗g∗∗∗rea`, `~/Library/sa∗t∗∗go`
- 제거 검증: `verify-cleaner.md` 묶음 17

## 다른 증권사 확인 (같은 날 저녁, 가상 맥 Safari WebDriver)

유안∗ 외 증권사도 SK∗∗rtService를 받게 하는지 보려고 10곳(키∗, 미∗∗셋, 한∗∗자, K∗, 신∗, N∗, 삼∗, 대∗, 하∗, 유안∗)의
첫 화면과 그 화면이 불러오는 스크립트에서 `SK∗∗rtService`·`KOSIns∗∗∗∗∗r`·`.dmg`·`.pkg` 단서를 찾았다. 받기·설치는 모두 가상 맥 안에서만 했다.

- SK∗∗rtService 설치 파일 주소는 유안∗증권(`/common/security/security.js`)에만 있었다
- 키∗증권: 코스∗ 웹 스크립트(`v∗∗tsi∗n.js`, `k∗s∗om_cert.js`)와 A∗∗x를 불러온다. 설치 파일 주소는 나오지 않았다
- 한∗∗자증권: 개발자 도구 감지 경고 창이 자동화 브라우저를 멈춰 더 보지 않았다(우회하지 않았다)
- 나머지는 첫 화면에서 설치 안내 페이지를 찾지 못했다. 로그인 뒤 화면은 보지 않았다

## 한∗∗자증권 V∗∗ap∗rt 4.0.1.0 (묶음 20, 같은 날 18:25~)

한∗∗자증권은 자동화 브라우저를 막아서, 가상 맥(gg-base 복제본 gg-k∗s)을 화면 있게 띄우고 Safari에 첫 화면만 열어 둔 뒤
소유자가 직접 설치 안내까지 들어가 설치 파일을 받았다. 받은 파일을 풀어 보고 SSH `sudo installer`로 설치해 측정했다(`~/gura-vm-research/runs/k∗s/`).

- 받은 파일: `https://securities.koreai∗∗∗∗∗me∗t.com/tfcommon/js/v∗∗ap∗rt/down/v∗∗ap∗rt-g3.pkg`
  (참조 페이지 `/main/customer/systemdown/install_non_activex_tobe.jsp?P_name=IPin∗∗∗eLWS`). 4,145,864바이트, SHA-256 `9f05eb4d…9d7f`,
  W∗Z∗∗RA(C86MGS2A3T), 공증, 서명 2025-10-14. 3장에서 측정한 판(서명 2023-03-20)보다 새 판이다
- 구성 패키지 하나 `com.w∗z∗∗ra.vp∗0ha∗∗l∗r`(목록과 같다), `/Applications/V∗∗ap∗rt/{v∗∗ap∗rt.app 4,0,1,0, V∗∗ap∗rtUninstaller.app}`.
  앱 안에 Mozilla 루트 인증서 묶음 `cacert.pem`(137개)이 있지만 키체인에 넣지 않는다
- **달라진 점: 설치마다 만드는 CA·127.0.0.1 인증서 파일을 `~/.w∗z∗∗ra`가 아니라 `/Library/Application Support/w∗z∗∗ra/v∗∗ap∗rt/`에 둔다**
  (`v∗∗ap∗rt_ca.crt`, `v∗∗ap∗rt.crt`, `v∗∗ap∗rt.dat`, root:admin). 설치 후 스크립트가 `v∗∗ap∗rt -c`를 root로 실행해 만든다.
  상위 `/Library/Application Support/w∗z∗∗ra`도 이때 생기지만 Del∗∗∗o 등과 함께 쓰는 폴더라 남긴다
- 인증서: `C=KR, O=W∗Z∗∗RA, CN=V∗∗AP∗RT-CA`(자체 서명, CA, 20년)와 그 CA가 발급한 `CN=127.0.0.1`(SAN IP 127.0.0.1)을 시스템 키체인에 넣는다.
  목록의 V∗∗AP∗RT-CA 규칙과 같다. SSH 설치라 관리자 신뢰는 생기지 않았다(3장과 같은 현상)
- LaunchAgent `com.w∗z∗∗ra.v∗∗ap∗rt`(심볼릭 링크), 프록시 예외 `127.0.0.1:16105`(한 문자열로 합치는 버그도 같다)는 지금 목록과 같다
- 설치 후 스크립트의 `chmod`·`chown`은 경로를 `"/Library/Application\ Support/w∗z∗∗ra"`로 따옴표 안에 역슬래시를 넣어 실패한다(동작에는 영향 없음)
- 목록 반영: 경로 `/Library/Application Support/w∗z∗∗ra/v∗∗ap∗rt` 하나를 V∗∗ap∗rt 항목에 추가했다. 제거 검증: `verify-cleaner.md` 묶음 21
