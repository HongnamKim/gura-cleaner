# 맥용 국내 인증서·전자서명·PKI 클라이언트의 설치 흔적 (2026-12-07 조사)

표기 규칙
- **(a)** 제작사 문서, 제작사 제거 프로그램, 또는 이 프로그램을 배포하는 기관(은행·공공기관)의 공식 안내로 확인
- **(b)** 사용자 보고, 제3자 스크립트·앱, 제3자 인증서 목록(URL 첨부)
- **(c)** 추정. 지우는 근거로 쓰면 안 됨
- 이번 조사는 웹 자료만 읽었다. 설치 파일을 받거나 열거나 실행하지 않았다. 예외로, 공개 인증서 목록(fake-root)의 `.cer` 파일(인증서 데이터, 실행 파일 아님)을 받아 `openssl x509`로 subject·issuer·SHA-1만 읽었다. 아래 표의 DN과 SHA-1은 그렇게 직접 계산한 값이다.
- 윈도우 구라제거기 목록은 쓰지 않았다. 아래 값은 모두 독립 출처에서 왔다.
- 기존 카탈로그(`Sources/GuraCleanerCore/Catalog.swift`)에 있는 CrossWeb EX, AnySign, ASTx, IPinside는 모순과 확장만 적었다.

## 1. 공통: 인증서 근거, 그리고 "윈도우 인증서 ≠ 맥 인증서"

### Takeaway
국내 보안 프로그램이 설치하는 로컬 루트 인증서는 공개 목록(fake-root)과 Palant(2023)에 DN·지문까지 정리돼 있다. 하지만 이 목록은 대부분 윈도우에서 모았다. 이미 확인된 ASTx·IPinside처럼 맥판 인증서가 윈도우판과 다른 경우가 있으므로, 맥 실측 없이 윈도우 지문을 그대로 카탈로그에 넣으면 안 된다. 기존 카탈로그는 CrossWeb EX 루트를 "고정 SHA-1"로 매칭하는데, 두 출처가 이 인증서를 PC마다 생성된다고 보고한다. 다른 맥에서 확인해야 한다.

### Cited Findings
- Palant는 국내 보안 프로그램이 넣는 루트 CA 6개를 표로 정리했다(2023-02-06). ASTxRoot2(AhnLab Safe Transaction), iniLINE CrossEX RootCA2(TouchEn nxKey), INTEREZEN CA(IPinside), LumenSoft CA(KeySharp CertRelay), WIZVERA-CA-SHA1(Veraport), WIZVERA-CA-SHA2(Veraport, Delfino)다. 이 앱들은 "모든 컴퓨터에 같은 CA"를 넣는다고 했다. 맥 언급은 없다(윈도우 기준). (b) — [Palant, Weakening TLS protection, South Korean style](https://palant.info/2023/02/06/weakening-tls-protection-south-korean-style/)
- 같은 글은 Initech CrossWeb EX V3가 "그 컴퓨터에서만 유효한" CA를 설치한다고 쓴다. 유효기간이 설치일부터 시작하고, 키는 PC마다 만들었다가 폐기하는 방식이라고 설명한다. (b, 윈도우) — [Palant](https://palant.info/2023/02/06/weakening-tls-protection-south-korean-style/)
- fake-root.github.io는 "각종 프로그램이 설치하는 루트 인증 기관 인증서 목록"이다(저장소 마지막 push 2026-12-06). 인증서 28개의 원본 `.cer`, `certs.json`(이름·시리얼·SHA-1·SHA-256·유효기간), `usages.json`(제품 매핑)을 공개한다. 플랫폼(윈도우/맥)은 적혀 있지 않다. (b) — [fake-root.github.io](https://fake-root.github.io/), [certs.json](https://github.com/fake-root/fake-root.github.io/blob/main/src/certs.json), [usages.json](https://github.com/fake-root/fake-root.github.io/blob/main/src/usages.json), [인증서 파일](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs)
- fake-root 이슈 #4 "로컬 생성 루트 인증 기관 인증서 목록"은 사용자 컴퓨터마다 고유하게 생성되는 루트 CA를 나열한다(2023-02-22). 지문은 없고 DN과 유효기간만 있다. (b) — [fake-root issue #4](https://github.com/fake-root/fake-root.github.io/issues/4)
  - `CN=Root, OU=MangoWire, O=Personal, C=KR` — Yettiesoft VestCert, 1년
  - `CN=Root, OU=SignKorea NA, O=Personal, C=KR` — SignKorea SKCertService, 1년
  - `CN=Initech Root Authority - CrossWeb EX, OU=PKI_DEV, O=INITECH, C=kr` — INISAFE CrossWeb EX, 10년
  - `CN=Initech Root Authority - MoaSign EX, OU=PKI_DEV, O=INITECH, C=kr` — INISAFE MoaSign EX, 10년
- 이 범위의 고정 인증서. fake-root `.cer` 파일을 직접 파싱한 값이다. 모두 subject = issuer인 자체 서명이다. 플랫폼은 적혀 있지 않다. (b) — [fake-root certs](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs)

| 제품 매핑(usages.json) | subject DN (openssl RFC2253 출력 그대로) | SHA-1 | 유효기간 | 비고 |
|---|---|---|---|---|
| WIZVERA VeraPort, Delfino | `CN=WIZVERA-CA-SHA1,O=WIZVERA,C=KR` | `04C604DDC5D3D37B389D086FFF0DEAE0FD9F52A0` | 2019-10-23 ~ 2040-05-05 | CA:TRUE |
| WIZVERA VeraPort, Delfino | `CN=WIZVERA-CA-SHA2,O=WIZVERA,C=KR` | `9DE8690DAECF18B1A4ACD2B7CEE9B35FBBA2DDC4` | 2019-10-23 ~ 2040-05-05 | CA:TRUE |
| WIZVERA VeraPort, Delfino | `CN=WIZVERA1 CA,O=WIZVERA,C=KR` | `C95409513E5EC0F1C36F0469A9570D530177B7CF` | 2015-03-30 ~ 2035-03-25 | CA:TRUE |
| WIZVERA VeraPort, Delfino | `CN=WIZVERA CA,O=WIZVERA,C=KR` | `DB6C6959B07C983885DB55740DCD226BB95C187A` | 2014-12-18 ~ 2034-12-13 | CA:TRUE |
| DreamSecurity MagicLine | `CN=Dreamsecurity ROOT CA,O=Dreamsecurity Inc.,C=KR` | `0BAFEC00CC085C92F94FD1F2DECA2374C72EFFDA` | 2015-09-03 ~ 2035-08-29 | CA:TRUE, pathlen:0 |
| KeySharp CertRelay (라온시큐어) | `CN=LumenSoft CA,OU=Mobile,O=LumenSoft CA,L=SEOUL,ST=KOREA,C=KR` | `AFF497DA824897BB508AF97C6A7EF5F9DD4D2141` | 2012-08-08 ~ 2052-07-29 | RSA 1024 |
| TouchEn nxKey (iniLINE CrossEX) | `CN=iniLINE CrossEX RootCA2,O=iniLINE Co.\, Ltd.,L=Seoul,ST=Some-State,C=KR` | `DC2F16A0E1AF8FAF0D3E93EAC9ACA7315A409C79` | 2018-10-10 ~ 2099-12-31 | KSCertRelay 등 CrossEX 공용 모듈과 공유(아래 4절) |
| CrossCert UniSign | `CN=Crosscert_Trust_Root_CA,OU=AccreditedCA,O=CrossCert,C=KR` | `7972D337BFC4775CEED41080885A209C1ED0C89A` | 2016-06-13 ~ 2026-06-11 | 이미 만료 |
| KICA SecuKit NXS | `CN=KICA NXS Root CA,O=KICA Inc.,C=KR` | `68C232D21D4B44F3403B0A5F8C92ED88E32804D3` | 2016-07-26 ~ 2036-07-21 | CA:TRUE, pathlen:0 |
| Ksign KCaseAgent | `CN=KSIGN CO. LTD. CA2,O=KSIGN CO. LTD.,C=KR` | `293D91955C869C9177B7A3D439E5DA781809688F` | 2018-01-05 ~ 2037-12-31 | CA:TRUE인데 SAN `127.0.0.1`, `www.ksign.com`과 serverAuth EKU가 붙음 |
| Ksign KCaseAgent | `CN=KSIGN CO. LTD. CA,OU=KSIGN CO. LTD. - For Authorized use only,O=KSIGN CO. LTD.,C=KR` | `B4506FFB4E04AC1A185AE925AF2FC195A6251B8C` | 2016-07-20 ~ 2026-07-18 | **CA:FALSE** 자체 서명 서버 인증서(SAN 127.0.0.1). 이미 만료 |
| Hancom AnySign | `CN=Hancom Secure Root Authority,OU=Research and development office,O=Hancom Secure Inc.,C=KR` | `057B9535B8C2D165D65051D01228CACA4E35BC36` | 2016-04-19 ~ 2036-04-14 | 기존 카탈로그 값과 같음(아래 참고) |
| TradeSign SCORE PKI (한국무역정보통신) | `CN=KTNET Global Root CA,O=KTNET,C=KR` | `FC513352434494E8B345EEC735A47C249D4EDC05` | 2015-10-05 ~ 2035-09-30 | 범위 밖 추가 후보 |
| TrustPKI Enterprise (SGA솔루션즈) | `CN=SGASolutions LocalCA,OU=CSTeam,O=SGASolutions,C=KR` | `C85CA378D35F9B950A84BF7BD583EDBBF3294B58` | 2015-11-05 ~ 2045-11-04 | 범위 밖 추가 후보 |

- fake-root 이슈 #101은 "Veraport-CA"(SHA-1 `3446c4c20973adedb43c7a0328c6bedf41b9a738`)를 제보했다(2023-08-17). 아직 목록에 반영되지 않았고 첨부 zip은 열지 않았다. (b) — [fake-root issue #101](https://github.com/fake-root/fake-root.github.io/issues/101)
- 2026-11 윈도우 분석 글에 따르면 Delfino G3 3.7.1.0과 Veraport G3 4.0.1.0은 루트 `Delfino-CA`, `Veraport-CA`를 컴퓨터·사용자 저장소 양쪽에 넣는다. 로컬 서버 인증서는 subject `CN=127.0.0.1, O=WIZVERA, C=KR`, issuer `CN=Veraport-CA, O=WIZVERA, C=KR`다. 포트는 delfino.exe가 127.0.0.1:16107·16117이다. 지문은 없고 윈도우 전용 글이다. (b) — [addsoft 블로그 2026-11-01](https://blog.addsoft.co.kr/post/delfino-g3-veraport-wizvera)

**기존 카탈로그와의 모순·확장**
- **[모순] CrossWeb EX 루트가 고정인지 PC마다 생성되는지.** 설계 문서는 `Initech Root Authority - CrossWeb EX`를 "고정"으로 분류하고 SHA-1 `D7E9ECDC…2F45`로 매칭한다(이 맥의 발급일 2024-12-02). 하지만 fake-root 이슈 #4와 Palant는 이 CA를 PC마다 생성되는 것으로 보고한다(10년 유효, 유효기간이 설치일부터 시작). (b, 둘 다 윈도우 근거) — [fake-root #4](https://github.com/fake-root/fake-root.github.io/issues/4), [Palant](https://palant.info/2023/02/06/weakening-tls-protection-south-korean-style/), 로컬 근거 `/Users/hongnamkim/Project/gura-cleaner/docs/specs/2026-12-06-gura-cleaner-design.md` 5.5절
- **[확장] IPinside `INTEREZEN CA`.** fake-root에는 고정판이 있다(SHA-1 `A9A41C09E8B58DD59C97B6F0524BB48D9A15BD4F`, 2021-06-09 ~ 2041-06-04). DN은 `emailAddress=HJKIM@INTEREZEN.CO.KR,CN=INTEREZEN CA,OU=INTEREZEN,O=INTEREZEN,L=SEOUL,ST=SEOUL,C=KR`로 카탈로그 DN과 같다. 카탈로그는 맥 실측(2026-11-25 발급)으로 "맥마다 생성"이라고 추정했다. 같은 DN의 고정판과 생성판이 둘 다 있다는 뜻이다. DN+자체 서명 규칙이면 둘 다 잡힌다. (b) — [fake-root certs.json](https://github.com/fake-root/fake-root.github.io/blob/main/src/certs.json)
- **[확장/모순] ASTx.** 윈도우판 루트는 `O=ASTxRoot2`(CN 없음, SHA-1 `E6E5C1EB1E19E4F89A0C37DDCDA50C8B6EDDDD8F`)다. 카탈로그의 맥 실측값은 `ASTxLocalCA`(O=AhnLab ASTx, 맥마다 생성)다. 제3자 맥 앱(bambari)은 맥 ASTx 인증서를 "ASTxRoot2"로 적었는데, 이는 카탈로그 실측과 어긋난다. (b) — [fake-root #382](https://github.com/fake-root/fake-root.github.io/issues/382), [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
- **[교차 확인] Hancom Secure Root Authority.** 카탈로그 SHA-1 `057B9535…BC36`과 발급일 2016-04-19가 fake-root 값과 정확히 같다. 고정 인증서라는 분류를 독립적으로 뒷받침한다. (b) — [fake-root certs.json](https://github.com/fake-root/fake-root.github.io/blob/main/src/certs.json)
- `Softforum Application Root Authority`(카탈로그 SHA-1 `6249E16C…4558`)는 fake-root에 없다. 교차 확인하지 못했다.
- 제3자 맥 제거기(bambari, 2026-10)의 README는 "루트 인증서는 제작사 제거 프로그램으로 지워도 남는 경우가 많아요"라고 적는다. 이 앱은 키체인 인증서를 이름 부분 일치(`containsI`)로 찾는다. (b) — [bambari README](https://github.com/bambari0410/hoax-eliminator-for-mac), [Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
- 이 맥(개발 맥)의 실측에서는 관리자 신뢰 목록에 ASTxLocalCA 하나만 있었다. Initech·INTEREZEN·Softforum·Hancom CA는 시스템 키체인에는 있었지만 관리자 신뢰 설정에는 없었다. (a, 실측) — 로컬 `/Users/hongnamkim/Project/gura-cleaner/docs/notes/2026-12-06-real-machine-verification.md`

### Inferences
- (c) fake-root 목록과 Palant 표는 윈도우에서 모은 값으로 보인다. ASTx(윈도우 ASTxRoot2 ↔ 맥 ASTxLocalCA)와 IPinside(윈도우 고정 ↔ 맥 생성 추정)에서 이미 차이가 났다. 그래서 위 표의 SHA-1은 "맥에서 발견되면 그 지문으로 매칭할 수 있는 후보"일 뿐이다. 맥에 실제로 깔린다는 근거가 아니다. 카탈로그에 넣기 전에 맥 한 대 이상에서 같은 지문을 확인해야 한다.
- (c) CrossWeb EX 루트가 맥에서도 설치 때 생성된다면, 카탈로그의 SHA-1 매칭은 개발 맥에서만 맞고 다른 맥에서는 놓친다. 그 경우 DN 전체 일치 + 자체 서명으로 바꿔야 한다. DN은 `CN=Initech Root Authority - CrossWeb EX, OU=PKI_DEV, O=INITECH, C=kr`다(C 값이 소문자 `kr`). 확인 방법: 개발 맥 인증서의 notAfter가 2034-12-02 무렵이면(설치일 + 10년) 생성형일 가능성이 높다.
- (c) KSIGN `CA:FALSE` 인증서는 CA가 아닌 서버 인증서를 루트처럼 신뢰시키는 형태다. "CA 인증서만 찾는다"는 필터를 쓰면 놓친다.
- (c) bambari처럼 이름 일부("KICA", "CrossCert", "SignKorea" 등)로 매칭하면 정상 공인 CA 인증서(예: 인증기관 체인)를 잘못 지울 위험이 있다. 이는 프로젝트 안전 규칙 5(SHA-1 또는 DN 전체 + 자체 서명)와 맞지 않는다.

### Gaps
- 맥에서 실측한 WIZVERA, Dreamsecurity, LumenSoft, KICA, KSIGN, CrossCert 인증서의 SHA-1을 공개한 자료는 찾지 못했다.
- fake-root는 각 인증서를 어느 OS에서 모았는지 밝히지 않는다.

## 2. 위즈베라 Delfino (G3 / G4 / Handler / CertConverter)

### Takeaway
맥 Delfino G3는 `/Applications/Delfino`에 설치되고, 제작사 제거 프로그램이 그 안에 있다. 이는 여러 출처가 일치한다. LaunchAgent `/Library/LaunchAgents/com.wizvera.delfino.plist`가 `/Applications/Delfino/delfino.app/Contents/MacOS/delfino`를 실행한다는 것은 2018년 사용자 보고로 확인된다. 맥에서 어떤 루트 인증서를 넣는지는 직접 근거가 없다. 윈도우 근거로는 WIZVERA 고정 CA 4종 또는 최신 Delfino-CA·Veraport-CA가 후보다. G4는 브라우저 저장소를 쓰는 무설치 방식을 포함한다.

### Cited Findings
- KB국민은행 보안센터 안내(날짜 없음, 2026-12 열람): Mac용 "WizIN Delfino G3"를 제공하고 OS X 10.6~15.6을 지원한다. G4는 "웹표준(HTML5)" 무설치 방식이다. G4 인증서는 "브라우저 로컬 저장소"에 저장되며, 이 은행에서만 쓰이고 브라우저끼리 공유되지 않으며 브라우저를 초기화하면 지워진다. (a, 배포 기관 공식) — [KB국민은행 C034282](https://obank.kbstar.com/quics?page=C034282)
- 제거 프로그램 경로는 `/Applications/Delfino/Uninstaller.app/Contents/MacOS/Uninstaller`다(MacSAFER, 2019-04). (b) — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- 2025-03 블로그는 "응용 프로그램 > Delfino > DelfinoUninstaller.app"이라고 썼다. 설치 패키지 이름은 "WizIn-Delfino G3"이고, 제거하면 비밀번호를 묻고 Delfino 폴더도 정리된다고 한다. 이 글은 개발사를 "한국정보인증(KICA)"로 잘못 적었다(나머지 출처는 모두 위즈베라). (b) — [익스트림 매뉴얼 55037](https://extrememanual.net/55037)
- 2020-02 블로그: 응용 프로그램 폴더의 "delfino" 폴더 안 uninstaller.app을 실행하면 비밀번호를 묻는다. (b) — [lieps 블로그](https://blog.lieps.kr/2020/02/blog-post_10.html)
- MacRumors에 올라온 EtreCheck 보고(2018-03-08, macOS 10.13.3)에 다음이 나온다. (b) — [MacRumors 스레드](https://forums.macrumors.com/threads/finder-minimizing-glitch-frequent-freezing.2109008/)
  - "Launchd: /Library/LaunchAgents/com.wizvera.delfino.plist"
  - "Executable: /Applications/Delfino/delfino.app/Contents/MacOS/delfino"(서명 없음 항목)
  - "[Running] com.wizvera.delfino.plist (… installed 2018-01-11)"
  - 상위 프로세스 이름 "delfino"
  - 같은 보고에 `/Library/LaunchAgents/com.wizvera.veraport.plist`(→ `/Applications/Veraport/veraport.app/Contents/MacOS/veraport`)도 나온다.
- 제3자 맥 제거기 bambari(v0.2, 2026-10-20)는 Delfino를 다음 값으로 찾는다. 이 앱은 "제작사가 배포하는 맥용 설치 파일을 풀어서 확인"했다고 주장한다. (b) — [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift), [v0.2 릴리스](https://github.com/bambari0410/hoax-eliminator-for-mac/releases/tag/v0.2)
  - 경로: `/Applications/Delfino`, `/Library/Application Support/wizvera/delfino`, `~/Library/Preferences/com.wizvera.delfino*`
  - launchd: `com.wizvera.delfino*`
  - pkg 영수증 접두사: `com.wizvera.delfino`
  - 인증서: 이름 또는 발급자에 "DELFINO" 포함
- 같은 앱은 Delfino CertConverter(인증서 변환, 국민은행)를 `/Applications/CertConverter.app`으로 찾는다. (b) — [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
- 윈도우 Delfino의 인증서는 위 1절을 본다. WIZVERA-CA-SHA1/SHA2/WIZVERA1 CA/WIZVERA CA(고정, Veraport와 공유)이거나, 2026 윈도우판은 Delfino-CA·Veraport-CA다. 포트는 16107·16117(윈도우)이다. (b) — [fake-root usages.json](https://github.com/fake-root/fake-root.github.io/blob/main/src/usages.json), [addsoft](https://blog.addsoft.co.kr/post/delfino-g3-veraport-wizvera)
- 2026-04 블로그는 macOS 15·26 "로그인 항목 및 확장 프로그램 > 백그라운드에서 허용" 목록에 "Wizvera", "Veraport" 항목이 보인다고 쓴다. 맥 Veraport 포트는 localhost:16106(HTTPS)라고 적었다. (b) — [익스트림 매뉴얼 59812](https://extrememanual.net/59812)

### Inferences
- (c) 제거 프로그램 이름이 출처마다 다르다(`Uninstaller.app` vs `DelfinoUninstaller.app`). 버전에 따라 다를 수 있다. 카탈로그에는 정확한 이름 대신 `/Applications/Delfino` 폴더 단위 삭제가 안전하다.
- (c) Veraport와 Delfino가 같은 WIZVERA CA를 공유하는 구조(윈도우)라면, 맥에서도 Delfino만 지울 때 공유 CA를 지우면 Veraport가 깨질 수 있다. 공유 CA는 두 제품 모두 지울 때만 지우는 규칙이 필요할 수 있다.
- (c) LaunchAgent는 `/Library/LaunchAgents`(시스템 공용)에 있으므로 사용자 도메인(gui/UID)에서 bootout해야 할 가능성이 높다. 2018년 근거라 최신판 Label은 확인이 필요하다.

### Gaps
- 맥 Delfino의 루트 인증서 이름·DN·지문, 로컬 포트, 관리자 신뢰 여부를 다룬 맥 자료는 찾지 못했다.
- plist의 실제 Label 값(파일 이름과 같은지), 최신(2024~2026) 맥판 경로, pkg 영수증의 정확한 ID를 찾지 못했다.
- "Delfino Handler"(G4 에이전트)의 맥판이 있는지 확인하지 못했다. 위즈베라 고객지원(help.wizvera.com)은 내용을 읽을 수 없었다.

## 3. 드림시큐리티 MagicLine4NX / MagicLine / 홈택스 NTS 모듈

### Takeaway
맥 MagicLine 계열은 키체인에 "Dreamsecurity" 루트 인증서를 남긴다. 이는 맥 사용자 안내 두 곳(기관)으로 확인된다. 이 인증서는 자동으로 신뢰되지 않아 사용자가 "항상 신뢰"로 직접 바꾸라는 안내가 있다. 고정 CA 후보는 `CN=Dreamsecurity ROOT CA,O=Dreamsecurity Inc.,C=KR`(SHA-1 `0BAFEC00…EFFDA`)다. 맥 앱 번들 ID `com.dreamsecurity.NTSMagicLineNP`(Intel 전용)가 보고됐다. 홈택스 모듈(NTSMagicXMLSecurityNP, NTSFileCryptNP)이 같은 루트를 공유한다는 제3자 보고가 있다.

### Cited Findings
- 서울대 평생교육원 공지(2019-10-23)는 Mac에서 응용프로그램에 "MagicLine4NPIZ"가 있는지 확인하고, 없으면 "MagicLine4NPIZ.pkg"를 설치하라고 안내한다. 설치 후에도 인증서 선택 창이 안 뜨면 키체인에서 "dreamsecuriti ROOT CA"(원문 오타)를 찾아 신뢰로 바꾸라고 한다. KG이니시스 결제용이다. (a, 배포 기관 공식) — [SNU 평생교육원 공지](https://snui.snu.ac.kr/el/info/info_notice_view_form.acl?ARTL_NUM=10&b=G02)
- 오산대(추정) SSO 맥 안내(날짜 없음)는 MagicLine 설치 후 키체인 접근에서 "1~2개의 Dreamsecurity 인증서"를 모두 "항상 신뢰"로 바꾸라고 한다. 테스트 주소는 `https://127.0.0.1:42233/`이다. (a, 배포 기관 공식) — [sso.ok.ac.kr 맥 가이드](https://sso.ok.ac.kr/page/account/guide/guide_mac.jsp)
- rosettacheck(2026-05 처음 보고, 2026-11-28 확인): 맥 앱 "MagicLine4NX"의 번들 ID는 `com.dreamsecurity.NTSMagicLineNP`, 버전은 v1.0.0.15 / 1.0.0.16 / 1.0.0.20, **Intel 전용**이다. 설치 경로와 팀 ID는 없다. (b) — [rosettacheck](https://rosettacheck.com/apps/com.dreamsecurity.NTSMagicLineNP)
- MacSAFER(2019)는 NTS 항목으로 `/Applications/NTSFileCryptNP.app`, `/Applications/NTSMagicLineNP.app`, `/Applications/NTSMagicXMLSecurityNP.app`을 지운다. (b) — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- bambari(2026-10)가 설치 파일을 풀어서 얻었다고 주장하는 값. (b) — [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
  - MagicLine4NX
    - 경로: `/Applications/MagicLine4NX`, `/Applications/NTSMagicLineNP.app`, `/Applications/NTSMagicLineNP`, `/Applications/DreamSecurity`, `/Library/Application Support/DreamSecurity`, `/Library/Application Support/MagicLine*`, `~/Library/Preferences/com.dreamsecurity.MagicLine*`, `~/Library/Preferences/com.dreamsecurity.NTSMagicLine*`
    - launchd: `com.dreamsecurity.MagicLine*`, `com.dreamsecurity.NTSMagicLine*`
    - 영수증: `com.dreamsecurity.MagicLine`, `com.dreamsecurity.NTSMagicLine`
    - 인증서: "Dreamsecurity ROOT CA"
  - NTSMagicXMLSecurityNP(홈택스 전자서명)
    - 경로: `/Applications/NTSMagicXMLSecurityNP.app`
    - launchd: `com.dreamsecurity.NTSMagicXMLSecurityNP*`
    - 영수증: `com.dreamsecurity.NTSFileCryptNP.ntsmagicxmlsecuritynp`
    - 인증서: Dreamsecurity ROOT CA
  - NTSFileCryptNP(홈택스 신고파일 암호화)
    - 경로: `/Applications/NTSFileCryptNP.app`
    - launchd: `com.dreamsecurity.NTSFileCryptNP*`
    - 영수증: `com.dreamsecurity.NTSFileCryptNP.ntsfilecryptnp`
    - 인증서: Dreamsecurity ROOT CA
  - 릴리스 노트: "여러 프로그램이 함께 쓰는 루트 인증서(Dreamsecurity ROOT CA)는 한 번만 지워요." — [v0.2](https://github.com/bambari0410/hoax-eliminator-for-mac/releases/tag/v0.2)
- fake-root 고정 CA: `CN=Dreamsecurity ROOT CA,O=Dreamsecurity Inc.,C=KR`, SHA-1 `0BAFEC00CC085C92F94FD1F2DECA2374C72EFFDA`, 2015-09-03 ~ 2035-08-29. 플랫폼은 적혀 있지 않다. (b) — [fake-root](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs)
- 윈도우 MagicLine4NX 1.0.0.1~1.0.0.26에는 버퍼 오버플로(CVE-2023-45797)가 있다. 맥판과의 관련은 알 수 없다. 검색 요약 기준이다. (b) — [GitHub Advisory GHSA-q55p-r853-6qcm](https://github.com/advisories/GHSA-q55p-r853-6qcm)

### Inferences
- (c) 키체인 표시 이름이 "Dreamsecurity ROOT CA"이고 기관 안내도 같은 이름을 쓰므로, 맥에 깔리는 루트가 fake-root의 고정 CA일 가능성이 높다. 하지만 지문 일치는 확인되지 않았다. 그리고 "1~2개"라는 표현으로 보아 하위 localhost 인증서나 두 번째 CA가 함께 있을 수 있다.
- (c) 사용자가 직접 "항상 신뢰"로 바꿨다면 그 신뢰 설정은 사용자 영역(로그인)에 남을 수 있다. 관리자·사용자 영역 신뢰 설정을 모두 지워야 한다(설계 문서 5.2.1과 같은 방향).
- (c) MagicLine4NX·NTS 모듈 여럿이 루트를 공유하면, 하나만 지울 때 루트를 지우면 다른 모듈이 깨진다. 카탈로그에 "공유 인증서" 개념이 필요할 수 있다.

### Gaps
- 맥 MagicLine4NX의 실제 설치 경로(`/Applications/MagicLine4NX` 폴더인지 `.app`인지), launchd Label, 로컬 포트(42233이 MagicLine 것인지), 제작사 제거 프로그램을 제작사 문서로 확인하지 못했다. 드림시큐리티 공식 맥 안내를 찾지 못했다.
- 맥의 Dreamsecurity 루트 지문을 공개한 자료가 없다.

## 4. 라온시큐어 KeySharp / KSCertRelay(인증서 복사) / iniLINE CrossEX 공용 모듈

### Takeaway
라온시큐어의 인증서 관련 맥 모듈은 KSCertRelay nx(스마트폰 인증서 복사)와 KeySharp Biz/NX Biz다. 맥판이 존재한다는 보고는 있다(.pkg, IBK가 MAC 버전 제공). 하지만 경로·인증서 근거는 제3자 앱(bambari) 하나뿐이다. 윈도우 KeySharp CertRelay 루트는 `LumenSoft CA`(RSA 1024)다. nxKey/KSCertRelay가 공유하는 iniLINE CrossEX 브리지는 `iniLINE CrossEX RootCA2`를 쓴다.

### Cited Findings
- bambari가 설치 파일을 풀어서 얻었다고 주장하는 값. (b) — [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
  - KSCertRelay nx(위택스, 국민건강보험, 국민연금, 하나은행)
    - 경로: `/Applications/KSCertRelay`, `/Library/KSCertRelay.app`, `/Library/KSCertRelayQr.app`, `/Library/KSCertRelayMain.dylib`, `/Library/nxwirelesscert.json`, `/Library/Application Support/raonsecure/nxwirelesscert`, `/Library/Application Support/iniLINE/CrossEX/touchenex/nxwirelesscert.json`, `~/Library/Preferences/com.raonsecure.KSCertRelay*`
    - 영수증: `com.raonsecure.KSCertRelay`
    - 인증서 항목 없음
  - KeySharp Biz / NX Biz
    - 경로: `/Library/Internet Plug-Ins/keysharpbiz.plugin`, `/Applications/keysharpbiz`, `/Applications/keysharpnxbiz`
    - launchd: `com.wizvera.keysharpbiz*`
    - 영수증: `com.wizvera.keysharpbiz` (라온 제품인데 접두사가 wizvera로 되어 있어 이상하다)
  - iniLINE CrossEX 공용 모듈("nxKey, KSCertRelay, nxFirewall이 설치", 영수증 `kr.co.iniline.pkg.CrossEXPackage`)
    - 경로: `/Applications/CrossEX/crossex`, `/Applications/CrossWarpEX`, `/Library/Application Support/iniLINE/CrossEX/crossex`, `/Applications/CrossEX/touchenex`, `/Library/Application Support/iniLINE/CrossEX/touchenex`, `/Library/Internet Plug-Ins/npraontouchenex.plugin`, `/Library/Google/Chrome/NativeMessagingHosts/kr.co.raon.touchenex.json`, `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.raon.touchenex.firefox.json`, `/Library/raon_touchenex_Install.pkg`, `/Library/CrossEXService_Install.pkg`, `~/Library/Preferences/com.iniline.*`, `~/Library/Preferences/kr.co.iniline.*`
    - launchd: `com.iniline.*`, `kr.co.iniline.*`
    - 인증서: "iniLINE CrossEX"
- MacSAFER(2019): TouchEnEx 제거 프로그램은 `/Applications/CrossEX/touchenex/UnInstallCrossEX.app/Contents/MacOS/UnInstallCrossEX`, CrossWarpEX는 `/Applications/CrossWarpEX/UnInstallCrossEX.app/...`다. (b) — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- 2025-08 블로그: 맥에서 IBK 인증서 복사 사이트에 가면 "KSCertRelay_nx_Installer" 무한 설치 루프에 빠지고, 라온에서 받은 "MAC 버전 파일"로 해결했다(경로 언급 없음). (b) — [jiogenes 2025-08-30](https://jiogenes.github.io/lifehacks/2025/08/30/ibk.html)
- 고정 CA(제품 매핑 "KeySharp CertRelay", 플랫폼 미기재): `CN=LumenSoft CA,OU=Mobile,O=LumenSoft CA,L=SEOUL,ST=KOREA,C=KR`, SHA-1 `AFF497DA824897BB508AF97C6A7EF5F9DD4D2141`. Palant 표에서도 "KeySharp CertRelay"로 나온다(윈도우). (b) — [fake-root](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs), [Palant](https://palant.info/2023/02/06/weakening-tls-protection-south-korean-style/)
- 고정 CA(제품 매핑 "TouchEn nxKey"): `CN=iniLINE CrossEX RootCA2,O=iniLINE Co.\, Ltd.,L=Seoul,ST=Some-State,C=KR`, SHA-1 `DC2F16A0E1AF8FAF0D3E93EAC9ACA7315A409C79`. (b) — [fake-root](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs)

### Inferences
- (c) 맥 KSCertRelay가 CrossEX 브리지(touchenex)를 통해 동작한다면, 그 로컬 TLS 루트는 LumenSoft CA가 아니라 iniLINE CrossEX 계열일 수 있다. 확인되지 않았다.
- (c) KSCertRelay가 `/Library` 바로 아래에 `.app`, `.dylib`, `.json`을 둔다는 보고는 흔치 않은 배치다. 실측으로 확인하기 전에는 카탈로그에 넣지 않는 편이 안전하다.

### Gaps
- 라온시큐어 공식 맥 설치·제거 문서, 맥 KSCertRelay의 launchd Label과 인증서를 찾지 못했다.
- "TouchEn" 제품군 중 인증서 기능 모듈은 위 두 가지 외에 찾지 못했다. nxKey, nxFirewall, nxWeb은 인증서 모듈이 아니다.

## 5. 한국전자인증 CrossCert UniSign (CrossWeb EX 아님)

### Takeaway
맥 UniSign은 Safari 전용 NPAPI 플러그인 시절의 Intel `.pkg`(UniSignWeb, UniCRS)로 배포됐다. 남는 흔적은 `/Library/Internet Plug-Ins` 아래 플러그인 두 개다. 최신 맥판의 실체와 로컬 인증서는 확인되지 않는다. 고정 CA 후보 `Crosscert_Trust_Root_CA`(윈도우로 추정)는 2026-06-11에 만료됐다.

### Cited Findings
- 한국전자인증 KB QR용 맥 설치 페이지(날짜 없음): 수동 설치 파일은 `UniSignWeb_MacOSX_V3.0.1.0.Intel.pkg`(인증서 관리 프로그램)와 `UniCRS_MacOSX_V1.0.2.0.Intel.pkg`(모바일용)다. "MAC OS에서는 사파리(Safari) 브라우저만 지원"한다. (a, 제작사 페이지) — [unisign.co.kr install_pc_smart_MAC](https://www.unisign.co.kr/kbstarQR/install_pc_smart_MAC.html)
- MacSAFER(2019)는 UniSign 흔적으로 `/Library/Internet Plug-Ins/npUniCRSV2Plugin.plugin`, `/Library/Internet Plug-Ins/npUniSignWebPlugin.plugin`을 지운다. (b) — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- bambari는 UniSign 항목에 "Not verified: no macOS installer could be found"라고 적었다. 와일드카드 값(`/Applications/UniSign*`, `/Library/Application Support/CrossCert*`, `~/Library/Preferences/com.crosscert.*`, launchd `com.crosscert.*`, 영수증 `com.crosscert.`)은 추정치다. **(c)** — [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
- 고정 CA(매핑 "CrossCert UniSign"): `CN=Crosscert_Trust_Root_CA,OU=AccreditedCA,O=CrossCert,C=KR`, SHA-1 `7972D337BFC4775CEED41080885A209C1ED0C89A`, 2016-06-13 ~ 2026-06-11(만료). (b) — [fake-root](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs)
- 한국전자인증 CrossWeb(EX가 아닌 예전 NPAPI판, iniLINE이 포장)의 맥 제거 프로그램은 `/Applications/CrossWeb/UninstallCrossWeb.app/Contents/MacOS/UninstallCrossWeb`다(MacSAFER). bambari는 `/Applications/CrossWeb`, `/Library/Application Support/iniLINE/CrossWeb`, `/Library/Frameworks/CrossWebFramework.framework`, `/Library/Internet Plug-Ins/npCrossWebPlugin.plugin`, 영수증 `kr.co.iniline.pkg.CrossWebPackage`를 적었다. (b) — [MacSAFER](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json), [bambari](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)

### Inferences
- (c) NPAPI 플러그인 방식은 브라우저가 플러그인을 직접 불렀다. 그래서 localhost HTTPS 서버나 로컬 루트 CA가 필요 없었을 가능성이 높다. Crosscert_Trust_Root_CA는 윈도우 무설치·로컬서버판의 것일 수 있다.
- (c) "CrossWeb"(예전 iniLINE 포장)은 CrossWeb EX와 이름이 비슷하다. 카탈로그에서는 별도 항목이나 CrossWeb EX 확장으로 다뤄야 한다.

### Gaps
- 2022~2026년 맥 UniSign(무설치 또는 에이전트판)의 존재 여부, 설치 경로, 인증서를 찾지 못했다. CrossCert 공식 블로그(daum)는 서비스 종료로 열리지 않았다.

## 6. 한국정보인증 KICA SecuKit NXS / SignGATE

### Takeaway
KICA 공식 FAQ는 SecuKit NXS를 "Windows 전용, Mac OS 설치 및 업무 불가"라고 명시한다. 그런데 제3자 앱(bambari)은 맥 설치 파일 흔적(`/Applications/kica/...`, 루트 "KICA NXS Root CA")을 적었다. 이 둘이 충돌한다. 현재 맥 흔적은 확인되지 않은 것으로 다뤄야 한다.

### Cited Findings
- 한국정보인증 FAQ #2 "secukitNXS.exe 설치 지원 운영체제 안내 (Mac OS 이용 불가)": "Windows 운영체제(OS) 전용 프로그램", "지원 불가 OS: Mac OS, Linux, Android, iOS 등 (설치 및 업무 불가)". (a, 제작사 공식) — [signgate.com FAQ](https://www.signgate.com/faq/list.sg)
- 반대 보고. bambari는 SecuKit NXS를 다음 값으로 찾는다. (b) — [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
  - 경로: `/Applications/kica/secukitnx.app`, `/Applications/kica/Uninstaller.app`, `~/Library/Preferences/com.kica.*`
  - launchd: `com.kica.secukitnx*`
  - 영수증: `com.kica.secukitnx`
  - 인증서: "KICA NXS Root CA"
- 고정 CA(매핑 "KICA SecuKit NXS"): `CN=KICA NXS Root CA,O=KICA Inc.,C=KR`, SHA-1 `68C232D21D4B44F3403B0A5F8C92ED88E32804D3`, 2016-07-26 ~ 2036-07-21. (b) — [fake-root](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs)

### Inferences
- (c) 예전 맥판(`secukitnx`, NXS가 아닌 NX)이 있었다가 지원이 끊겼을 수 있다. 그렇다면 오래된 맥에 흔적이 남아 있을 수 있다. 확인 전에는 카탈로그에 넣지 않는다.

### Gaps
- KICA 맥 모듈의 존재 시기와 실제 경로, 맥용 SignGATE 관련 모듈은 찾지 못했다.

## 7. 코스콤 SignKorea SKCertService / 금융결제원 yessign

### Takeaway
SKCertService는 맥판이 있다. 이는 증권사 공식 안내로 확인된다(설치 `SKCertServiceSetup.dmg` → `SKCertServiceinstaller.app`, 제거는 응용 프로그램 폴더의 앱을 휴지통으로). 윈도우판은 PC마다 생성되는 루트 `CN=Root, OU=SignKorea NA, O=Personal, C=KR`(1년)를 넣는다는 보고가 있다. 맥에서도 같은지는 확인되지 않았다. yessign은 맥 전용 설치 모듈 근거를 찾지 못했다.

### Cited Findings
- 유안타증권(myasset) 공식 안내(날짜 없음): Mac 공인인증(SignKorea) 설치는 "SKCertServiceSetup.dmg" 실행 → "SKCertServiceinstaller.app" 실행이며, PC 비밀번호를 물을 수 있다. 제거는 "응용 프로그램 → 'SKCertSevice.app'(원문 철자) 클릭 후 휴지통으로 드래그"다. 인증서 관련 안내는 없다. (a, 배포 기관 공식) — [myasset 보안프로그램 설치 및 삭제 안내](https://www.myasset.com/myasset/common/layerPop/CS_0400000_P2L1.jsp)
- PC마다 생성되는 루트 `CN=Root, OU=SignKorea NA, O=Personal, C=KR`, 1년, RSA 2048 — "SignKorea SKCertService". (b, 플랫폼 미기재) — [fake-root #4](https://github.com/fake-root/fake-root.github.io/issues/4)
- banksec(맥 서비스 켜기/끄기 스크립트, 2026-10)는 감지 키워드에 `kingsinfo kica signkorea yessign crosscert`를 넣었다. 키워드뿐이고 구체적인 경로는 없다. (b) — [banksec](https://github.com/vedihi326/banksec)

### Inferences
- (c) 제작사 제거 프로그램 없이 앱만 휴지통으로 버리라는 안내이므로, launchd 항목이나 키체인 루트는 제거 후에도 남을 가능성이 높다.
- (c) 앱 이름은 `SKCertService.app`으로 보인다. 안내문의 `SKCertSevice.app`은 오타로 보이지만 확인이 필요하다.
- (c) 1년짜리 생성형 루트는 갱신 때마다 새로 생길 수 있다. 같은 DN의 자체 서명 인증서가 여러 개 쌓여 있을 수 있다.

### Gaps
- 맥 SKCertService의 launchd Label, 지원 파일 경로, 루트 인증서가 맥에도 생성되는지를 찾지 못했다.
- 금융결제원(yessign)의 맥 설치형 모듈 근거를 찾지 못했다. 금융인증서는 클라우드형이다.

## 8. 케이사인 KSignCASE / KCaseAgent (교육청·EPKI)

### Takeaway
KSign은 제품 소개에서 Mac을 지원한다고 하지만, 맥용 설치·제거 공식 문서는 찾지 못했다. 제3자 앱만 `/Applications/KCaseAgentForMac.app` 등을 적었다. 윈도우판 루트는 `KSIGN CO. LTD. CA2`(CA)와 `KSIGN CO. LTD. CA`(CA가 아닌 자체 서명 서버 인증서, 만료)다.

### Cited Findings
- KSign 제품 페이지는 KSignCASE가 Windows부터 Mac·UNIX·Linux까지 여러 OS를 지원한다고 소개한다. 이는 검색 요약에서 본 내용이고 페이지를 직접 열지는 않았다. (b) — [ksign.com KSignCASE](https://www.ksign.com/ksign/solution/ksignCASE.php)
- bambari 값. (b) — [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
  - 경로: `/Applications/KCaseAgentForMac.app`, `/Applications/KSign*`, `/Library/Application Support/KSign*`, `~/Library/Logs/KCaseAgentForMac`, `~/Library/Preferences/com.ksign.*`
  - launchd: `com.ksign.*`
  - 영수증: `com.ksign.`
  - 인증서 항목 없음
- 고정 인증서 두 개(매핑 "Ksign KCaseAgent"). (b) — [fake-root](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs)
  - `CN=KSIGN CO. LTD. CA2,O=KSIGN CO. LTD.,C=KR`(SHA-1 `293D91955C869C9177B7A3D439E5DA781809688F`)
  - `CN=KSIGN CO. LTD. CA,OU=KSIGN CO. LTD. - For Authorized use only,O=KSIGN CO. LTD.,C=KR`(SHA-1 `B4506FFB4E04AC1A185AE925AF2FC195A6251B8C`, CA:FALSE, 2026-07-18 만료)
- 서울시교육청 KSIGNCASE-Agent 설치 페이지에는 OS 구분이나 파일 이름이 없다. (a, 배포 기관 공식, 정보 없음) — [sen.go.kr kcase install](https://www.sen.go.kr/resources/kcase/lib/install.html)

### Gaps
- 맥 KCaseAgent의 실제 앱 이름·경로·Label·인증서를 기관이나 제작사 문서로 확인하지 못했다.

## 9. 이니텍: CrossWeb EX 외 제품 (MoaSign EX / MoaSign S / INISAFE Web)

### Takeaway
MacSAFER(2019)에 MoaSign EX와 MoaSign S의 맥 제거 프로그램이 `/Applications` 바로 아래 독립 앱으로 나온다. 윈도우 MoaSign EX는 PC마다 생성되는 루트 `CN=Initech Root Authority - MoaSign EX, OU=PKI_DEV, O=INITECH, C=kr`를 넣는다는 보고가 있다. CrossWeb EX 관련 확장 경로는 아래와 같다.

### Cited Findings
- 이니텍 맥 제거 프로그램(MacSAFER, 2019-04). (b) — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
  - "INISAFE MoaSign Ex": `/Applications/INISAFE MoaSign EX Uninstaller.app/Contents/MacOS/INISAFE MoaSign EX Uninstaller`
  - "INISAFE MoaSign S": `/Applications/INISAFE MoaSign S Unintaller.app/Contents/MacOS/INISAFE MoaSign S Unintaller`(원문 철자 "Unintaller")
  - CrossWebEX: `/Applications/CrossWebEX/UnInstallCrossEX.app/Contents/MacOS/UnInstallCrossEX`
- PC마다 생성: `CN=Initech Root Authority - MoaSign EX, OU=PKI_DEV, O=INITECH, C=kr`, 10년. (b, 플랫폼 미기재) — [fake-root #4](https://github.com/fake-root/fake-root.github.io/issues/4)
- CrossWeb EX 확장(카탈로그에 없는 경로, bambari). (b) — [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
  - 경로: `/Library/Application Support/iniLINE/CrossEX/crosswebex`, `/Library/Application Support/iniLINE/CrossWebEX`, `/Library/Frameworks/CrossWebEXFramework.framework`, `/Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json`, `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json`, `~/Library/Preferences/initech.*`, `~/Library/Preferences/com.initech.*`, `/tmp/crosswebextmp`
  - 영수증 접두사: `kr.co.initech.`
  - launchd: `com.initech.*`
- 한 커뮤니티 글은 맥의 CrossWeb EX V3는 일반 제거가 어렵고 "재설치 후 언인스톨 프로그램"으로 지워야 한다고, 이니텍과 통화해 확인했다고 쓴다. 검색 요약 기준이고 원문은 열지 않았다. (b) — [cboard.net](https://cboard.net/k/1_11001_442786022)
- KISA는 CrossWeb EX V3 3.3.2.35 이하에 대해 3.3.2.36으로 업데이트하라고 권고했다(2022). 검색 요약 기준이고 원문은 열지 않았다. (a, 공공 보안 권고) — [KrCERT 공지](https://www.krcert.or.kr/kr/bbs/view.do?searchCnd=4&bbsId=B0000133&searchWrd=inisafe&menuNo=205020&pageIndex=1&nttId=66834)

### Inferences
- (c) MoaSign EX의 맥판도 CrossWeb EX처럼 `OU=PKI_DEV, O=INITECH` 루트와 그 루트가 발급한 `localhost`를 넣을 가능성이 있다. 확인되지 않았다.

### Gaps
- MoaSign EX/S 맥판의 본체 경로, launchd, 인증서, 최신 배포 여부를 찾지 못했다. INISAFE Web(구 NPAPI)과 INISAFE SmartSign의 맥 흔적은 찾지 못했다.

## 10. 한컴위드(소프트포럼): AnySign 외 제품 (XecureWeb / CertShare xFree / XecureKeypad)

### Takeaway
XecureWeb 맥판은 `/Applications/XecureWebUnified` 폴더와 그 안의 `Uninstaller`로 제거한다. 이는 KB손해보험 공식 안내로 확인된다. CertShare xFree(인증서 복사)의 맥 흔적은 제3자 보고뿐이다. 2026년 맥 키체인에서 `Hancom Secure Root Authority`를 본 사용자 보고가 있어, 카탈로그의 고정 SHA-1 분류와 맞는다.

### Cited Findings
- KB손해보험 "프로그램 제거(MAC)" 안내(날짜 없음, 본문 인코딩 깨짐): Finder → 응용 프로그램 → "XecureWebUnified" 더블클릭 → "Uninstaller" 실행 → 확인 → Mac 로그인 이름과 암호 입력 → 완료. (a, 배포 기관 공식) — [kbinsure CU107020202](http://www.kbinsure.co.kr/pop/CU107020202.ec)
- bambari 값. (b) — [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
  - XecureWeb
    - 경로: `/Applications/XecureWebUnified`, `/Applications/XecureWeb`, `/Library/Application Support/XecureWeb*`, `/Library/Internet Plug-Ins/npXecureMacuxNPPlugin.plugin`
    - launchd: `com.xecure*`
    - 영수증: `com.softforum.xecureweb`, `com.xecure`
  - CertShare xFree(우체국예금, 4대보험)
    - 경로: `/Applications/CertShareXFree`, `~/Library/Preferences/com.softforum.certshare*`
    - 영수증: `com.softforum.certsharexfree`
  - AnySign4PC 확장
    - 경로: `/Library/Application Support/SoftForum`, `~/Library/Application Support/SoftForum`, `~/Library/Preferences/com.softforum.*`
    - launchd: `com.softforum.*`
    - 영수증: `com.softforum.anysign`
    - 인증서: "Hancom Secure Root"
- MacSAFER: AnySign for PC 제거 프로그램은 `/Applications/SoftForum/Uninstaller_AnySign4PC.app/Contents/MacOS/Uninstaller`다. (b) — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- 2026-04 블로그(macOS 15/26): 맥 키체인 인증서 "Hancom Secure Root Authority"(우리은행 예), "INCA Internet Co., Ltd. G3"(nProtect)가 보인다. (b) — [익스트림 매뉴얼 59812](https://extrememanual.net/59812)

### Inferences
- (c) XecureKeypad는 웹(JS) 가상 키패드로 보인다. 맥 설치 흔적 근거는 찾지 못했다.
- (c) nProtect의 맥 키체인 이름은 "INCA Internet Co., Ltd. G3"다. fake-root의 "INCA Internet Co., Ltd. CA"(2025-03-30 만료)와 다른 세대일 수 있다(범위 밖, 참고).

### Gaps
- XecureWeb 맥판의 launchd·인증서, CertShare xFree 공식 안내, XecureKeypad 맥 설치 여부를 확인하지 못했다.

## 11. 추가 제품: 예티소프트 VestCert

### Takeaway
VestCert는 여러 공공·금융 사이트가 쓰는 인증서 프로그램이다. 윈도우에서는 PC마다 생성되는 루트 `CN=Root, OU=MangoWire, O=Personal, C=KR`(1년)를 넣는다는 보고가 있다. 맥 흔적은 제3자 앱 하나뿐이다. 그 앱은 `~/Library/MangoWire`를 통째로 지우는데, 이 폴더에 사용자 인증서가 있는지 알 수 없어 위험하다.

### Cited Findings
- 생성형 루트 `CN=Root, OU=MangoWire, O=Personal, C=KR`, 1년 — "Yettiesoft VestCert". (b) — [fake-root #4](https://github.com/fake-root/fake-root.github.io/issues/4)
- bambari 값. (b) — [bambari Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
  - 경로: `/Applications/VestCert.app`, `/Applications/Yettiesoft*`, `~/Library/MangoWire`, `~/Library/Preferences/com.yettiesoft.*`
  - launchd: `com.yettiesoft.*`
  - 영수증: `com.yettiesoft.`
  - 인증서: "MangoWire"
- 중소벤처기업진흥공단 VestCert 설치 안내는 윈도우 `VestCertSetup.exe`만 제공한다. Safari 7 이상은 설치 없이 인증서를 쓸 수 있고, Chrome 141 이상은 '로컬 네트워크' 권한이 필요하다고 안내한다. (a, 배포 기관 공식) — [kosmes VestCert 설치](https://www.kosmes.or.kr/vestsign/library/information/vestCertInstall.html)

### Inferences
- (c) VestCert가 Chrome 로컬 네트워크 권한을 요구하는 것은 로컬 서버(127.0.0.1) 방식이라는 뜻이다. 맥판도 로컬 TLS 루트를 쓸 가능성이 있다.

### Gaps
- `~/Library/MangoWire`의 내용(로그/설정인지, 인증서 저장소인지)과 맥 VestCert의 실제 경로·인증서를 확인하지 못했다.

## 12. 인증서 저장 위치: 제거기가 피해야 할 곳

### Takeaway
공동인증서(NPKI)의 맥 기본 위치는 `~/Library/Preferences/NPKI`다(홈택스 공식 FAQ). 행정·교육 인증서(GPKI/EPKI)는 `~/Library/Preferences/GPKI/Certificate/class1|class2`다(교육부 행정전자서명인증센터 기술표준). 이동식 디스크는 `/Volumes/<디스크>/NPKI`, `/Volumes/<디스크>/GPKI/...`, `/Volumes/<디스크>/Preferences/GPKI/...`다. Delfino G4 같은 웹표준 방식은 브라우저 로컬 저장소에 인증서를 둔다. 제거기는 이 위치들을 금지 경로로 막아야 한다.

### Cited Findings
- 홈택스 FAQ "인증서가 인식되지 않는 현상": Mac은 Command+Shift+G로 "~/library/Preferences/NPKI"를 연다. (a, 공공기관 공식) — [홈택스 FAQ](https://hometax.speedycdn.net/html/pp/info/faq.html?idx=0&brwsInfr=Y)
- 교육부 행정전자서명인증센터 「상호연동기술표준」(2018-08) 7.3절, 36쪽 부근. PDF 본문을 PDFKit으로 추출해 확인했다. (a, 공공기관 공식 표준) — [EPKI 상호연동기술표준 PDF](https://www.epki.go.kr/boardCnts/fileDown.do?fileSeq=718774559e287ebbfb2cf31221f97186)
  - 개인용·특수목적용: `[MacOS]사용자계정/Library/Preferences/GPKI/Certificate/class2`, `[MacOS]/Volumes/디스크명/GPKI/Certificate/class2`. 특수목적용 이동식 디스크는 `/Volumes/디스크명/Preferences/GPKI/Certificate/class2`로 표기돼 있다.
  - 기관용·서버용·RA/LRA: `[MacOS]사용자계정/Library/Preferences/GPKI/Certificate/class1`, `[MacOS]/Volumes/디스크명/Preferences/GPKI/Certificate/class1`
  - 파일 이름: `*_sig.key`, `*_env.key`, `*_sig.cer`, `*_env.cer`
- USB 백업 경로는 `/Volumes/[USB이름]/NPKI/yessign/USER/…` 형태다. 발급할 때 "브라우저"를 저장 위치로 고르면 NPKI 파일 없이 "브라우저 내부 저장소"에 들어간다(2026-08). (b) — [IT매뉴얼](https://itmanual.net/macos-%EB%A7%A5%EB%B6%81-%EA%B3%B5%EC%9D%B8%EC%9D%B8%EC%A6%9D%EC%84%9C-%EC%9C%84%EC%B9%98-%EB%A7%A5%EB%B6%81-%EA%B3%B5%EB%8F%99%EC%9D%B8%EC%A6%9D%EC%84%9C-%EC%9C%84%EC%B9%98-1%EB%B6%84%EB%82%B4/)
- Delfino G4 인증서는 "브라우저 로컬 저장소"에 저장되고 브라우저 초기화 시 지워진다. (a, 배포 기관 공식) — [KB국민은행 C034282](https://obank.kbstar.com/quics?page=C034282)
- bambari README "손대지 않는 곳: 공동인증서(NPKI) 폴더". (b) — [bambari README](https://github.com/bambari0410/hoax-eliminator-for-mac)

### Inferences
- (c) 금지 경로 목록에 다음을 넣는 것이 안전하다. 경로 비교는 대소문자를 구분하지 않아야 한다(홈택스 FAQ도 `library`를 소문자로 썼다).
  - `~/Library/Preferences/NPKI`
  - `~/Library/Preferences/GPKI`
  - `/Volumes/*/NPKI`
  - `/Volumes/*/GPKI`
  - `/Volumes/*/Preferences/GPKI`
- (c) 브라우저 프로필(Chrome/Safari/Firefox의 localStorage·IndexedDB)에는 웹표준 인증서가 들어 있을 수 있다. 브라우저 프로필 폴더를 지우는 기능은 피해야 한다. 설계 문서도 브라우저 프로필은 1차에서 제외했다.
- (c) VestCert의 `~/Library/MangoWire`처럼 용도가 확인되지 않은 사용자 폴더는 인증서 저장소일 수 있다. 확인 전에는 지우지 않는다.

### Gaps
- 일부 검색 요약에 "~/Library/Application Support/NPKI도 확인하라"는 문구가 있었다. 원문 출처를 확인하지 못했다. 이런 위치가 실제로 쓰이는지 모르지만, 금지 경로에 미리 넣어 두는 쪽이 안전하다(c).
- 각 인증서 프로그램(MagicLine, SKCertService, KCaseAgent, VestCert)이 맥에서 NPKI 말고 다른 곳에 인증서 사본이나 캐시를 두는지는 찾지 못했다.
