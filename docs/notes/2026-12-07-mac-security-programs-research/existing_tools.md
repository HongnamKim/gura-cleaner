# 기존 맥용 국내 보안 프로그램 제거 도구·스크립트·가이드 조사 (2026-12-07 기준)

조사 방법: 웹 검색, GitHub API로 저장소 코드를 화면에서 읽기(클론·다운로드·실행 없음), 블로그·공식 FAQ 읽기.
출처 약어는 아래 표 전체에서 같은 뜻으로 쓴다.

| 약어 | 출처 | 작성자 | 마지막 갱신 | 라이선스 | 방식 |
|---|---|---|---|---|---|
| **G** | [hjun1052/gurakilla](https://github.com/hjun1052/gurakilla) — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift), [research/uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md), [research/installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md), [research/cleanup-verification.md](https://github.com/hjun1052/gurakilla/blob/main/research/cleanup-verification.md), [research/products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json) | hjun1052 | 2026-11-09 push (생성 2026-11-08) | **LICENSE 없음** (GitHub API: none) → 코드 재사용 불가, 사실 정보만 참고 | 정확한 식별자 목록(Team ID, 번들 ID, launchd label, receipt, RFC 2253 subject). 실제 설치본·공식 설치 파일 정적 분석·VM 설치/제거 시험 결과 기록 |
| **B** | [bambari0410/hoax-eliminator-for-mac](https://github.com/bambari0410/hoax-eliminator-for-mac) — [Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift), [README](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/README.md) | bambari0410 | 2026-10-21 (v0.2, 2026-10-20) | MIT | 28개 제품 카탈로그. 경로 마지막 요소에 glob 허용, launchd는 plist 파일명 glob, receipt는 접두어, 인증서는 **이름·발급자 부분 문자열** 일치 |
| **W** | wonmor/hoax-eliminator-mac (John Seong, MIT) | wonmor | — | MIT (B의 고지문 기준) | **현재 404**(GitHub API·웹 모두). B가 "카탈로그 일부가 여기서 출발"했다고 밝힘 → B와 W는 독립 출처가 아님 |
| **M** | [kyujin-cho/MacSAFER](https://github.com/kyujin-cho/MacSAFER) — [plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json), [MacSAFER.py](https://github.com/kyujin-cho/MacSAFER/blob/master/macsafer/MacSAFER.py) | kyujin-cho (PyPI: [MacSAFER](https://libraries.io/pypi/MacSAFER)) | 2019-04-03 마지막 커밋 | 저장소 LICENSE 없음, setup.py에 `GPLv3` 표기 | 제작사 언인스톨러 실행 + 고정 경로 `rm -rf`. 목록을 **원격 JSON**(raw.githubusercontent)에서 받음 |
| **S** | [vedihi326/banksec](https://github.com/vedihi326/banksec) — [banksec 스크립트](https://github.com/vedihi326/banksec/blob/main/banksec) | vedihi326 | 2026-10-01 | MIT | 켜기/끄기 위주 + 선택 삭제. **업체 키워드 정규식으로 자동 탐지**(pkgutil 기록, LaunchDaemons/Agents, launchctl 목록). 고정 경로 목록 없음 |
| **R** | [라온시큐어 TouchEn nxKey 맥 FAQ](http://faq.touchen.co.kr/nxKey/page/damage_mac.htm) (공식) | RaonSecure | 날짜 표기 없음 | — | 공식 언인스톨러/강제 삭제 도구 안내 |
| **E** | [익스트림 매뉴얼 "맥북 보안프로그램 설치 반복 해결"](https://extrememanual.net/59812) | 블로그 | 2026-04-15 | — | 폴더 삭제·인증서 신뢰 안내 |
| **V** | [velog "mac nProtect terminal에서 삭제하기"](https://velog.io/@maliethy/mac-nProtect-terminal%EC%97%90%EC%84%9C-%EC%82%AD%EC%A0%9C%ED%95%98%EA%B8%B0) | 블로그 | 2021-07-25 | — | `sudo rm -rf` |
| **J** | [JuneTein "백그라운드 항목이 추가됨 조치법 - nProtect 삭제법"](https://www.junetein.com/blog/%EB%A7%A5%EB%B6%81-%EB%B0%B1%EA%B7%B8%EB%9D%BC%EC%9A%B4%EB%93%9C-%ED%95%AD%EB%AA%A9%EC%9D%B4-%EC%B6%94%EA%B0%80%EB%90%A8-nProtect-%EC%82%AD%EC%A0%9C) | 블로그 | 2023-04-19 | — | 언인스톨러 + `rm -rf` + `sfltool resetbtm` |
| **D** | [dobiho "맥 발열 CPU 부하 해결: nosintgdmn, nProtect"](https://dobiho.com/50126/) | 블로그 | 2021-05-12 | — | 언인스톨러 안내 |
| **A** | [Alex4386 gist remove-ahnlab.sh](https://gist.github.com/Alex4386/0e2eb4d34060f44b77562482f24196e5) | Alex4386 | 생성 2019-08-29 (메타데이터 갱신 2024-06-18) | 표기 없음 | `/Applications/AhnLab/ASTx/`의 `Uninstaller.app`을 여는 3줄 스크립트 |

Homebrew: 2026-12-07 시점 [formulae.brew.sh cask API](https://formulae.brew.sh/api/cask.json) 7,883개 cask 중 ahnlab/astx/touchen/raon/nprotect/inca/veraport/wizvera/delfino/initech/crossweb/crossex/iniline/ipinside/interezen/anysign/softforum/magicline/dreamsecurity/markany/xecure/keysharp/kica/ksign/yessign/signkorea/crosscert/vestcert/innorix 키워드에 맞는 cask는 **0개**(검색된 것은 Hancom Docs, NAVER Whale, 폰트 등 무관 항목뿐). 따라서 zap stanza 출처는 없다.

---

## 1. 맥용 오픈소스 제거 스크립트·앱으로 무엇이 있나

### Takeaway
2026년 10~11월에 맥 전용 제거 앱이 연달아 나왔다(B 2026-10, S 2026-10, G 2026-11). 그 전에는 2018~2019년의 MacSAFER(M)와 단발성 gist(A) 정도뿐이었다. 정확한 식별자와 검증 기록을 갖춘 출처는 G가 가장 강하다. B는 범위가 가장 넓다(28종). 다만 glob과 인증서 부분 일치를 쓰고, 지금은 사라진 W에서 일부를 가져왔다. Homebrew cask는 없다.

### Cited Findings
- **G (GuraKilla)**: README 설명 "은행·공공기관 웹사이트 이용 시 설치되는 보안 프로그램(TouchEn nxKey, Veraport, AhnLab Safe Transaction 등)을 확인하고 정리하는 macOS 앱". 내장 정의 15개는 "Every field is an exact identifier — nothing here is substring-matched"이고, 식별자는 "taken from real installations (code signatures, launchd plists and package receipts)"이다 — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift)
- G는 6개 제품을 공식 패키지로 새 macOS 26.6.2 VM에 설치한 뒤 제거해 잔여물을 비교했다. Veraport, Delfino, ASTx, AnySign4PC는 잔여물이 없었다. CrossWeb EX는 빈 `iniLINE/CrossEX` 폴더가 남았고, nxKey는 `TKVHD.kext`만 남았다 — [cleanup-verification.md](https://github.com/hjun1052/gurakilla/blob/main/research/cleanup-verification.md)
- G는 커널 확장과 시스템 확장을 "Reported, never removed"로 처리한다. 인증서는 PEM을 백업한 뒤 `security delete-certificate -Z <sha1>`과 `security remove-trusted-cert`로 지운다. receipt는 `pkgutil --forget`으로 지운다 — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- **B (Hoax Eliminator for Mac)**: 28개 제품. "2026년 10월에 은행·관공서 49곳을 조사"한 사용처 표가 있다. 나머지 제품은 "각 제작사가 배포하는 맥용 설치 파일을 설치하지 않고 풀어서" 확인했다고 한다. UniSign은 "맥용 설치 파일을 구하지 못해서, 찾는 경로를 확인하지 못했어요" — [README](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/README.md)
- B 코드 주석: "Catalog started from hoax-eliminator-mac, then corrected from the vendors' macOS installer payloads (see ../ANALYSIS.md)". 다만 ANALYSIS.md는 저장소 트리에 없다. 인증서는 System 키체인 인증서의 이름 또는 발급자 CN에 카탈로그 문자열이 **포함**되면 일치로 본다(`containsI`) — [Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
- B는 파일을 휴지통으로 옮긴다. "공동인증서(NPKI) 폴더, 키체인의 다른 인증서, macOS 시스템 폴더는 건드리지 않아요"라고 밝힌다 — [README](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/README.md)
- **W (wonmor/hoax-eliminator-mac)**: 검색 결과의 설명은 "find and remove Korean banking/government security agents (AhnLab ASTx, TouchEn nxKey, Veraport, Delfino, IPinside, AnySign4PC, nProtect, ...) on macOS in one command"이다. 그러나 2026-12-07 현재 저장소 URL은 HTTP 404이고, 사용자 wonmor(John Seong)의 공개 저장소 목록에도 없다 — [검색 결과 링크](https://github.com/wonmor/hoax-eliminator-mac) (404 확인)
- **S (banksec)**: 고정 목록 대신 키워드 정규식으로 찾는다. 키워드는 `ahnlab astx interezen ipinside nprotect softforum anysign xecure raon touchen keysharp wizvera delfino veraport iniline crossex initech inisafe kingsinfo kica signkorea yessign crosscert markany dreamsecurity magicline ksign nshc everspin unisign softcamp`이다. 탐지 범위는 pkgutil 기록, `/Library/LaunchDaemons`, `/Library/LaunchAgents`, `~/Library/LaunchAgents`, launchctl 목록이다. 삭제는 `rm -rf`, `pkgutil --forget`, 브라우저 8곳의 NativeMessagingHosts JSON(파일명 정규식)이고, 인증서는 다루지 않는다 — [banksec](https://github.com/vedihi326/banksec/blob/main/banksec)
- **M (MacSAFER)**: 17개 제작사 언인스톨러 경로(`knownPlugins`)를 sudo로 실행하고 `customDeleteFiles` 경로를 `rm -rf`로 지운다. 목록은 실행할 때마다 `https://raw.githubusercontent.com/thy2134/MacSAFER/master/plugins.json`에서 받아 온다 — [MacSAFER.py](https://github.com/kyujin-cho/MacSAFER/blob/master/macsafer/MacSAFER.py), [plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- M의 `customDeleteFiles`에는 제작사 상위 폴더 통째 삭제가 들어 있다. 예: `"AhnLab": ["/Applications/AhnLab"]`, `"CrossEX": ["/Applications/CrossEX"]` — [plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- **A (gist)**: `cd /Applications/AhnLab/ASTx/`, `open Uninstaller.app`뿐이다 — [gist](https://gist.github.com/Alex4386/0e2eb4d34060f44b77562482f24196e5)
- 관련은 있지만 제거 도구가 아닌 저장소도 있다. [project-BarryBarry/coffeeport](https://github.com/project-BarryBarry/coffeeport)는 "Veraport 보안 프로그램의 오픈 소스 구현"(GPL-3.0, 2024-12)이다. [ABypassTeam/SafeTransaction](https://github.com/ABypassTeam/SafeTransaction)은 ASTx를 대체하는 브라우저 확장(2026-06)이다. [qkdrml11/bank-browser](https://github.com/qkdrml11/bank-browser)는 윈도우용 켜기/끄기 도구다(GitHub 검색, 2026-12-07)
- Homebrew cask는 0개다(위 표 아래 설명 참고) — [formulae.brew.sh cask API](https://formulae.brew.sh/api/cask.json)
- 윈도우 쪽 대안으로 "은행클리너"(1.0.1, 2026-10-01)가 검색되었다. 각 제작사 제거 도구를 실행하는 방식이다 — [freeware.club](https://down.freeware.club/bankcleaner)

### Inferences
- 독립 출처를 셀 때는 **G**, **B(+W 계보)**, **M**, 공식 FAQ, 블로그를 각각 별개로 센다. 다만 B와 M은 예전 NPAPI 플러그인 경로(`Printmade3`, `NPI3GManager.plugin`, `MaSafeViewer.app`, `MDMBroker.app`, NTS 3종)가 거의 그대로 겹친다. 그래서 W가 M에서 목록을 가져왔을 가능성이 있다(확인 불가). 이 겹침은 "약한 2개"로 표시했다.
- 이 프로젝트의 안전 규칙과 비교하면 이렇다. G는 정확한 식별자만 쓰고 인증서도 RFC 2253 subject 전체로 맞춘다. 이 방식이 규칙 2·5에 가장 가깝다. B는 glob과 인증서 부분 문자열 일치를 쓰므로 규칙 2·5에 어긋난다. S는 키워드 정규식 탐지라 규칙 2에 어긋난다. M은 원격 목록이라 규칙 3에, 상위 폴더 통째 삭제는 규칙 2 취지에 어긋난다. **이 도구들의 경로 값은 후보로만 쓰고, 매칭 방식은 가져오지 말아야 한다.**
- G에는 라이선스가 없다. 그러니 코드나 정의 파일을 복사하지 말고, 사실(경로·label·DN)만 독립 확인 후보로 써야 한다.

### Gaps
- W의 원본 카탈로그는 저장소가 404라 읽지 못했다. web.archive.org도 이 환경에서 가져올 수 없었다.
- B가 말하는 `ANALYSIS.md`(설치 파일 분석 근거)는 공개 트리에 없어 검증할 수 없다.
- GitLab과 gist 전반은 GitHub 검색 API 한도(403)에 걸려 충분히 검색하지 못했다. 검색어 "korean bank plugin", "공인인증서 mac", "보안 프로그램 macOS", "구라"가 한도에 걸렸다.

---

## 2. 출처별 제품 범위와 지우는 흔적 (교차 대조표)

### Takeaway
G와 B가 독립적으로 일치하는 핵심 흔적은 다음과 같다. ASTx, TouchEn nxKey, CrossEX, CrossWeb EX, Veraport, Delfino, IPinside, AnySign4PC, MagicLine4NX, nProtect의 앱 폴더, receipt, launchd, 루트 인증서 이름이다. 그중 앱 폴더와 언인스톨러 경로는 M과 블로그까지 3~4개 출처가 겹친다. SHA-1 지문을 공개한 출처는 ASTxRoot2 하나(G)뿐이다. 나머지 인증서는 이름이나 DN만 있다. 2개 이상 출처가 맞는 신규 후보는 TouchEn nxKey, CrossEX, Veraport, Delfino, nProtect, MagicLine4NX, KeySharp NX Biz, RAON K, CrossWarpEX, MarkAny, NTS 홈택스 모듈이다.

### Cited Findings

**제품 범위 (출처별)**
- G(15): TouchEn nxKey, Veraport, Delfino, KeySharp NX Biz, INISAFE CrossWeb EX, CrossEX Service, AhnLab Safe Transaction, IPinside LWS Agent, MagicLine4NX, nProtect Online Security, AnySign4PC, INNORIX EX Agent, RAON K(인증서만), SignKorea local root, MangoWire local root — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift)
- B(28): ASTx, TouchEn nxKey, CrossWeb EX(+예전 CrossWeb), iniLINE CrossEX(공용), Veraport, Delfino, KeySharp Biz/NX Biz, IPinside(+예전 NPAPI), AnySign4PC, nProtect Online Security(+Netizen/v6.0), MagicLine4NX, MarkAny MaSafeViewer/ePageSafer(+MaSafeBrowser), SecuKit NXS, KSign CASE Agent, VestCert, XecureWeb, UniSign(미검증), KSCertRelay nx, TouchEn nxFirewall, TouchEn nxWeb, RAON K, NTSMagicXMLSecurityNP, NTSFileCryptNP, Printmade3, CertShare xFree, nProtect SecuLog, Delfino CertConverter, AhnLab Online Security 방화벽 — [Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
- M(2018~2019): ASTx, TouchEnEx, TouchEn nxKey, CrossWeb, CrossWebEX, Delfino, AhnLab Online Security, INISAFE MoaSign EX, INISAFE MoaSign S, nProtect Online Security V1, nProtect Netizen, NWS IPInside, IPInside, RaonK, AnySign for PC, Veraport, CrossWarpEX, 그리고 파일 삭제 대상 UniCRSV2, UniSignWeb, Printmade3, CrossEX, AhnLab, Veraport, I3GManager, MarkAny, NTS, TouchEn nxFirewall — [plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- S의 제품 묶음 규칙: AhnLab Safe Transaction, IPinside, nProtect Online Security, AnySign, XecureWeb, KeySharp, TouchEn nxKey(`touchen|raon`), Veraport, Delfino, CrossEX, INISAFE CrossWeb EX, MarkAny ePageSAFER, MagicLine, SoftForum — [banksec](https://github.com/vedihi326/banksec/blob/main/banksec)

**교차 대조표** (칸 = 그 흔적을 명시한 출처. "앱 보유"는 이 맥 앱이 이미 다루는 제품. B는 glob/접두어로 적은 경우 원문 그대로 적었다. 경로는 출처에 적힌 그대로이고, 새로 만든 경로는 없다.)

| 제품 | 흔적 종류 | 값 (출처 원문) | 출처 | 수 | 불일치·메모 |
|---|---|---|---|---|---|
| **AhnLab Safe Transaction** (앱 보유) | 앱 폴더 | `/Applications/AhnLab/ASTx` | G, B, A(폴더 내 Uninstaller.app) | 3 | M은 상위 `/Applications/AhnLab` 통째 삭제. G는 "never the parent `/Applications/AhnLab`"(V3 등 보호) |
| | 언인스톨러 | `/Applications/AhnLab/ASTx/Uninstaller.app` (실행 파일 `.../Contents/MacOS/astxUninstaller`) | G, M, A | 3 | |
| | launchd | 라벨 `com.astx.firewall.Agent`(gui), `com.astx.firewall.Daemon`(system). plist 파일명 `com.ahnlab.astxagent.plist`, `com.ahnlab.astxd.plist` | G / B는 plist glob `com.ahnlab.astx*` | 2 | **라벨과 plist 파일명이 다르다** (G uninstallation.md) |
| | receipt | `com.ahnlab.astxagent.pkg`, `com.ahnlab.astxd.pkg`, `com.ahnlab.astx.AhnLab.pkg` | G / B 접두어 `com.ahnlab.astx` | 2 | |
| | 인증서 | `ASTxRoot2` (G: subject `O=ASTxRoot2`, **SHA-1 `E6E5C1EB1E19E4F89A0C37DDCDA50C8B6EDDDD8F`**. 제작사 언인스톨러도 `security delete-certificate -Z E6E5C1EB…`로 같은 지문을 지움) | G, B(이름) | 2 | 지문을 준 출처는 G뿐 |
| | 숨은 폴더 | `/Library/Application Support/ahnlab/.{0D02314D-EC55-4D53-95FD-41183118B518}` | G (VM 검증) | 1 | B는 대신 `/Library/Application Support/AhnLab/ASTx`, `~/Library/Application Support/AhnLab/ASTx`, `~/Library/Preferences/com.ahnlab.safetransaction*`, `~/Library/Preferences/com.astx.*`, `/tmp/ahnlab` (B만) |
| | 프로세스 메모 | 루트 데몬 argv[0]가 `/tmp/astxd`로 보이지만 실제 파일은 `/Applications/AhnLab/ASTx/astxd` | G | 1 | xross 블로그는 활성 상태 보기의 "astx Status" 종료만 안내 ([xross](https://blog.xross.kr/m/209), 2020-02-27) |
| **TouchEn nxKey** | 앱 폴더 | `/Applications/TouchEn nxKey` | G, B, M(언인스톨러 경로), R | 4 | |
| | 언인스톨러 | `/Applications/TouchEn nxKey/TKUninstall.app` | G, M, R(공식: "응용프로그램/TouchEn nxKey/TKUninstall.app") | 3 | R은 강제 삭제용 `TKAllCleaner.app`(제작사 다운로드)도 안내 |
| | 지원 폴더 | `/Library/Application Support/raonsecure/TouchEn nxKey` | G, B | 2 | |
| | launchd | `com.raon.touchen.nxkey`(system), `com.raon.agent.touchen.nxkey`(gui), `com.raon.touchen.UserAgent`(gui) | G(라벨), B(glob `com.raon.touchen.nxkey*`, `com.raon.agent.touchen.nxkey*`, `com.raon.touchen.UserAgent*`) | 2 | B 주석: `com.raon.touchen*`만 쓰면 nxWeb의 `com.raon.TouchEN_TEWeb_Agent`까지 잡힘 |
| | receipt | `com.raonsecure.pkg.nxkey` | G, B | 2 | B는 `com.raon.touchen.nxkey`도 적음(B만) |
| | kext | `/Library/Extensions/TKVHD.kext`, `/Library/Extensions/TKUKMD.kext` | G(둘 다), B(`TKVHD.kext`만 /Library/Extensions) | 2 / 1 | G: TKVHD는 Team **Z4BS3F3UYR**(앱과 다른 팀)으로 서명. 제작사 언인스톨러는 `/System/Library/Extensions`만 지우므로 남을 수 있음. G·B 모두 kext는 "보고만"/SIP 제외 |
| | NPAPI | `/Library/Internet Plug-Ins/npraontouchenex.plugin` | G, B(CrossEX 항목) | 2 | 소속이 엇갈림: G는 nxKey, B는 CrossEX 공용 |
| | 설치 잔여 | `/Library/TEK_Daemon`, `/Library/TEK_Daemon2`, `/Library/TEK_Daemon3`, `/Library/TEK_UserAgent.app`, `/Library/TKVHD.kext`, `/Library/TKUKMD.kext`, `/Library/com.raon.touchen.UserAgent.plist`, `~/Library/Preferences/com.raon.touchen.nxkey*` | B | 1 | G: "staging copies in `/Library` (TEK_Daemon*, *.pkg, *.kext) were cleaned up"(이 맥에서는 이미 정리됨) → 설치본마다 다를 수 있음 |
| | Team ID | `9TKT2BJHQF` | G | 1 | |
| **iniLINE CrossEX (Service)** — nxKey·CrossWeb EX가 함께 설치 | 폴더 | `/Applications/CrossEX`, `/Library/Application Support/iniLINE/CrossEX` | G / B는 하위만(`/Applications/CrossEX/crossex`, `/Applications/CrossEX/touchenex`, `.../iniLINE/CrossEX/crossex`, `.../iniLINE/CrossEX/touchenex`) / M `/Applications/CrossEX` | 3 | **공용 폴더**: G는 nxKey·CrossWeb EX가 남아 있으면 "shared"로 기본 해제 |
| | 언인스톨러 | `/Applications/CrossEX/crossex/UnInstallCrossEXService.app`, `/Applications/CrossEX/touchenex/UnInstallCrossEX.app` | G, M(touchenex) | 2 / 1 | |
| | launchd | `kr.co.iniline.crossex-service`(`~/Library/LaunchAgents`) | G / B glob `kr.co.iniline.*`, `com.iniline.*` | 2 | |
| | receipt | `kr.co.iniline.pkg.CrossEXPackage`, `kr.co.iniline.pkg.CrossEXServicePackage` | G / B 접두어 `kr.co.iniline.pkg.CrossEX` | 2 | |
| | NMH | `/Library/Google/Chrome/NativeMessagingHosts/kr.co.raon.touchenex.json`, `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.raon.touchenex.firefox.json` | B(전체 경로), G(파일명) | 2 | G: 제작사 언인스톨러 둘 다 이 파일을 안 지움 |
| | 인증서 | `iniLINE CrossEX RootCA2` (G DN: `CN=iniLINE CrossEX RootCA2,O=iniLINE Co.\, Ltd.,L=Seoul,ST=Some-State,C=KR`, 만료 2099) | G, B(이름 일부 "iniLINE CrossEX") | 2 | |
| | 설치 잔여 | `/Library/raon_touchenex_Install.pkg`, `/Library/CrossEXService_Install.pkg` | B(경로), G(nxKey 설치 프로그램 문자열에서 같은 파일명 확인) | 2 | |
| | Team ID | `W77CBPNBYQ` | G | 1 | |
| **INISAFE CrossWeb EX** (앱 보유) | 앱/지원/프레임워크 | `/Applications/CrossWebEX`, `/Library/Application Support/iniLINE/CrossWebEX`, `/Library/Frameworks/CrossWebEXFramework.framework`, `/Library/Application Support/iniLINE/CrossEX/crosswebex` | G, B | 2 | M은 언인스톨러 경로만 |
| | 언인스톨러 | `/Applications/CrossWebEX/UnInstallCrossEX.app` | G, M | 2 | G: 제작사 스크립트가 `NaviteMessagingHosts`로 오타 → Firefox manifest 안 지움. localhost 인증서 삭제도 빈 해시로 실패(VM 검증) |
| | NPAPI | `/Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin`, `npinilinecrosswebex.plugin` | G, B | 2 | |
| | NMH | `/Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json`, `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json` | G, B | 2 | |
| | launchd | `com.initech.INISAFECrossWebEXSvc` | G / B glob `com.initech.*` | 2 | |
| | receipt | `kr.co.initech.pkg.CrossWebEX` | G / B 접두어 `kr.co.initech.` | 2 | B: 예전 `kr.co.iniline.pkg.CrossWebPackage` |
| | 인증서 | `CN=Initech Root Authority - CrossWeb EX,OU=PKI_DEV,O=INITECH,C=kr` + localhost leaf | G(DN), B("Initech Root Authority") | 2 | |
| | 예전 CrossWeb | `/Applications/CrossWeb`, `/Library/Application Support/iniLINE/CrossWeb`, `/Library/Frameworks/CrossWebFramework.framework`, `/Library/Internet Plug-Ins/npCrossWebPlugin.plugin` / M: `/Applications/CrossWeb/UninstallCrossWeb.app` | B, M | 2(약) | |
| **Veraport** (Wizvera) | 앱 폴더 | `/Applications/Veraport` | G, B, M, E | 4 | |
| | 언인스톨러 | `/Applications/Veraport/Uninstaller.app`(KB/하나), `/Applications/Veraport/VeraportUninstaller.app`(신한) | G | 1 | M은 `/Applications/Veraport/veraport.app/Contents/MacOS/veraport`를 "언인스톨러"로 실행(2018 구버전으로 보임). G: 제작사 스크립트는 plist만 지우고 앱·인증서·receipt는 남김(VM 검증) |
| | 지원 폴더 | `/Library/Application Support/wizvera/veraport` | G, B | 2 | |
| | launchd | `com.wizvera.veraport` (`/Library/LaunchAgents`에 심볼릭 링크) | G, B(glob) | 2 | |
| | receipt | `com.wizvera.vp20handler` | G / B 접두어 `com.wizvera.vp` + `com.wizvera.veraport` | 2 | |
| | 인증서 | `CN=VERAPORT-CA,O=WIZVERA,C=KR`(설치마다 새로 생성) + 그 CA가 발급한 `127.0.0.1` leaf | G(DN), B("VERAPORT") | 2 | G: 재설치할 때마다 루트가 하나씩 더 쌓임 → SHA-1 고정 불가. 이 프로젝트 규칙 5의 "DN 전체 + 자체 서명" 대상 |
| | NPAPI | `/Library/Internet Plug-Ins/Veraport.plugin` | B, M | 2(약) | |
| **Delfino** (Wizvera) | 앱 폴더 | `/Applications/Delfino` | G, B | 2 | M은 언인스톨러 경로로 간접 언급 |
| | 언인스톨러 | `/Applications/Delfino/DelfinoUninstaller.app` | G | 1 | **불일치**: M은 `/Applications/Delfino/Uninstaller.app`(2018) |
| | 지원 폴더 | `/Library/Application Support/wizvera/delfino` | G, B | 2 | |
| | launchd / receipt | `com.wizvera.delfino` / `com.wizvera.delfino` | G, B | 2 | |
| | 인증서 | `CN=DELFINO-CA,O=WIZVERA,C=KR` + `127.0.0.1` leaf | G(DN), B("DELFINO") | 2 | G: 설치 스크립트가 `killall firefox` 실행 |
| | 부속 | `/Applications/CertConverter.app` (Delfino CertConverter) | B | 1 | |
| **KeySharp NX Biz** (G는 Wizvera, B는 RaonSecure로 표기) | 폴더 | `/Applications/keysharpnxbiz` | G, B | 2 | B는 `/Applications/keysharpbiz`, `/Library/Internet Plug-Ins/keysharpbiz.plugin`도 적음. **제작사 표기 불일치** |
| | launchd | `com.wizvera.keysharpbiz` | G, B(glob) | 2 | G: Wizvera 언인스톨러 스크립트(`keysharpnxbiz.sh`)에서 알아냈고 실제 설치는 미관찰 |
| **IPinside LWS Agent** (앱 보유) | 앱 | `/Applications/IPinside.app` | G, B, M, E | 4 | G: 별도 언인스톨러 없음. 앱을 열어 확인하면 삭제됨(우리은행 공식 맥 제거 안내 CQSCT0088 인용) |
| | launchd | `com.interezen.nwsdaemon` (`/Library/LaunchDaemons/com.interezen.nwsdaemon.plist`) | G / B glob `com.interezen.*`, `com.nwsdeamond.*` | 2 | B의 `nwsdeamond` 철자는 다른 출처에 없음 |
| | receipt | `com.interezen.IPinside` | G / B 접두어 `com.interezen.` | 2 | B: 예전 `I3GManager.Plugin.ipinsideAgent` |
| | 인증서 | `C=KR,ST=SEOUL,L=SEOUL,O=INTEREZEN,OU=INTEREZEN,CN=INTEREZEN CA,emailAddress=HJKIM@INTEREZEN.CO.KR` | G(DN), B("INTEREZEN CA") | 2 | |
| | 예전 버전 | `/Applications/NWS_IPinside/NWSUninstaller.app`(M), `/Applications/IPinside`, `/Library/Internet Plug-Ins/NPI3GManager.plugin`(B, M) | B, M | 1~2(약) | |
| **AnySign4PC** (앱 보유) | 앱 | `/Applications/SoftForum/AnySign4PC.app`, `/Applications/SoftForum/AnySignFirefox` | G / B는 `/Applications/SoftForum` 통째 | 2 | |
| | 언인스톨러 | `/Applications/SoftForum/Uninstaller_AnySign4PC.app` | G, M | 2 | G: postinstall이 만들어서 receipt에 없음(VM 검증) |
| | launchd | `com.softforum.anysign` (`/Library/LaunchDaemons`, KeepAlive) | G / B glob `com.softforum.*` | 2 | |
| | receipt | `com.softforum.anysign4pc` | G, B(접두어 `com.softforum.anysign`) | 2 | |
| | 인증서 | `CN=Hancom With Root Authority,OU=Research and development office,O=Hancom With Inc.,C=KR`(현재), `CN=Hancom Secure Root Authority,OU=Research and development office,O=Hancom Secure Inc.,C=KR`(예전) | G(둘 다 DN), B("Hancom Secure Root"), E("Hancom Secure Root Authority"를 신뢰로 설정하라고 안내) | 3(Secure) / 1(With) | B는 "Hancom With"를 못 잡음 |
| | 기타 | `/Library/Application Support/SoftForum`, `~/Library/Application Support/SoftForum`, `~/Library/Preferences/com.softforum.*` | B | 1 | G: Firefox `prefs.js`의 `security.enterprise_roots.enabled`를 아무도 되돌리지 않음 |
| **nProtect Online Security V1** (INCA) | 앱 폴더 | `/Applications/nProtect/nProtect Online Security V1` | G / B·V·J는 `/Applications/nProtect` 통째 | 4(폴더 계열) | V·J는 `cd /Applications; sudo rm -rf nProtect`. D는 "폴더를 그냥 지우면 안 된다"고 경고 → **방법 불일치** |
| | 언인스톨러 | `/Applications/nProtect/nProtect Online Security V1/NOS/nosuninst.app` | G, M, D(경로 서술), J(NOS 폴더의 nosuninst) | 4 | G: 인증서를 이름(`security delete-certificate -c`)으로 System·login 키체인에서 지움 |
| | launchd | `com.nprotect.nosintgdmn`(system) | G / B glob `com.nprotect.*`, `com.inca.*` / D(프로세스 `nosintgdmn` CPU 99.8%) | 2(+프로세스명 1) | |
| | 시스템 확장 | `com.nprotect.nosfw` (Team `R2PBZJ465V`) | G | 1 | 제작사 앱만 비활성화 가능 → 보고만 |
| | receipt | `com.nprotect.nprotectOnlineSecurityV1.*`(32개) | G / B 접두어 `com.nprotect.nprotectOnlineSecurity` | 2 | |
| | 인증서 | `CN=INCA Internet Co.\, Ltd. G3,OU=INCA Internet Co.\, Ltd. - For Authorized use only,O=INCA Internet Co.\, Ltd.,C=KR`(사용자 신뢰) + `PFS V2`(login 키체인) | G(DN), B("INCA Internet"), E("INCA Internet Co., Ltd. G3") | 3 | |
| | 기타 | `/Library/Application Support/nProtect`, `/Library/Application Support/INCA*`, `/Library/PrivilegedHelperTools/com.nprotect.*`, `/tmp/nProtect`, `~/Library/Caches/com.nprotect.*`, `~/Library/Preferences/com.nprotect.*`, `~/Library/Preferences/com.inca.*` | B | 1 | glob 포함 |
| | 백그라운드 항목 | 알림에 "INCA Internet Co., Ltd"의 소프트웨어로 표시 | J | 1 | |
| | 예전 | `/Library/Internet Plug-Ins/nosstt60.plugin`, `/Library/Internet Plug-Ins/nProtectNetizenNPI.bundle`(B), `/Applications/nProtect Netizen/netizen Uninstaller.app`(M) | B, M | 각 1 | |
| **MagicLine4NX / NTSMagicLineNP** (DreamSecurity) | 앱 | `/Applications/MagicLine4NX`, `/Applications/NTSMagicLineNP`, `/Applications/NTSMagicLineNP.app` | G, B / M(`NTSMagicLineNP.app`) | 2~3 | |
| | 언인스톨러 | `/Applications/MagicLine4NX/Uninstaller.app` (AppleScript) | G | 1 | G: 앱·plist는 지우고 receipt·루트 CA는 남김 |
| | launchd | `com.dreamsecurity.MagicLine4NX`, `com.dreamsecurity.NTSMagicLineNP` | G, B(glob) | 2 | |
| | receipt | `com.dreamsecurity.MagicLine4NX` | G, B(접두어 `com.dreamsecurity.MagicLine`) | 2 | B: `com.dreamsecurity.NTSMagicLine` |
| | 인증서 | `CN=Dreamsecurity ROOT CA,O=Dreamsecurity Inc.,C=KR` | G(DN), B(이름) | 2 | B: 홈택스 모듈과 같은 루트 CA를 공유 → 한 번만 지움. Team `PVRBEFNNC6`(G) |
| **NTS 홈택스 모듈** (DreamSecurity) | 앱 | `/Applications/NTSFileCryptNP.app`, `/Applications/NTSMagicXMLSecurityNP.app` | B, M | 2(약) | |
| | launchd / receipt | `com.dreamsecurity.NTSFileCryptNP*`, `com.dreamsecurity.NTSMagicXMLSecurityNP*` / `com.dreamsecurity.NTSFileCryptNP.ntsfilecryptnp`, `com.dreamsecurity.NTSFileCryptNP.ntsmagicxmlsecuritynp` | B | 1 | |
| **RAON K** (RAONWIZ) | 폴더/앱 | `/Applications/raonk`, `/Applications/raonk.app` | B, M(`/Applications/raonk/uninstall.app/Contents/MacOS/uninstall.sh`) | 2(약) | **불일치**: E는 `/Applications/raonk/`를 TouchEn nxKey 폴더라고 씀 |
| | 인증서 | `CN=RAON K CA,OU=Research and Development Division,O=RAONWIZ Inc.,C=KR` | G(DN, 이 맥에서 실제 발견), B("RAON K CA") | 2 | G: 인증서만 남아 있고 설치 구성요소는 없음 |
| | launchd / receipt | `com.raonwiz.raonk*` / `com.mygreatcompany.pkg.kuploadrelease` | B | 1 | receipt ID가 템플릿 이름 그대로임 |
| **CrossWarpEX** (iniLINE) | 폴더 | `/Applications/CrossWarpEX` | B, M(`.../UnInstallCrossEX.app`), E | 3 | |
| **TouchEn nxFirewall** | 폴더 / kext | `/Applications/raonsecure/TouchEnnxFirewall` / `/Library/Extensions/TEFWNet.kext` | B, M(`TEFW_Uninstaller.pkg`를 `open`) / B | 2 / 1 | B: launchd `com.osxkernel.TEFWNet*`, receipt `com.mygreatcompany.pkg.TEFWInstaller` |
| **TouchEn nxWeb** | 폴더 | `/Applications/raonsecure/TouchEnnxWeb` | B | 1 | launchd `com.raon.TouchEN_TEWeb*`, receipt `com.raonsecure.TouchEN-TEWeb`. B: postinstall이 시스템 TCC.db에 손쉬운 사용 권한을 씀 |
| **KSCertRelay nx** | 폴더/파일 | `/Applications/KSCertRelay`, `/Library/KSCertRelay.app`, `/Library/KSCertRelayQr.app`, `/Library/KSCertRelayMain.dylib`, `/Library/nxwirelesscert.json`, `/Library/Application Support/raonsecure/nxwirelesscert` | B | 1 | receipt `com.raonsecure.KSCertRelay`. G products.json: yessign이 `KSCertRelay_nx_Installer.pkg`를 쓰지만 지금은 404 |
| **MarkAny** (MaSafeViewer/ePageSAFER) | 앱 | `/Applications/MaSafeViewer.app`, `/Applications/MDMBroker.app` | B, M | 2(약) | B만: `/Applications/MarkAnyEPS`, `/Applications/ePageSafer*`, `/Library/markanyTemp`, `/Library/markany`, `/Library/Internet Plug-Ins/npMaSafeBrowser*.plugin`, launchd `com.markany.*` |
| **Printmade3** (웹 인쇄) | 플러그인 | `/Library/Internet Plug-Ins/Printmade3`, `/Library/Internet Plug-Ins/Printmade3NPPlugin.plugin` | B, M | 2(약) | B: `/Applications/PTMAphid.app`, receipt `com.designmade.printmade3ForMac` |
| **AhnLab Online Security 방화벽** | 폴더 | `/Applications/AhnLab/ASP` | B, M(`/Applications/AhnLab/ASP/Firewall/Uninstaller.app`) | 2 | B: `/Library/Internet Plug-Ins/npaosmgr.plugin`, launchd `com.aos.firewall*`, receipt `com.ahnlab.firewall` |
| **INISAFE MoaSign EX / S** | 언인스톨러 | `/Applications/INISAFE MoaSign EX Uninstaller.app`, `/Applications/INISAFE MoaSign S Unintaller.app`(철자 원문) | M | 1 | 2018년 정보 |
| **UniCRSV2 / UniSignWeb** (CrossCert) | 플러그인 | `/Library/Internet Plug-Ins/npUniCRSV2Plugin.plugin`, `/Library/Internet Plug-Ins/npUniSignWebPlugin.plugin` | M | 1 | B는 UniSign을 "미검증" glob으로만 둠 |
| **INNORIX EX Agent** | receipt / 인증서 | `com.innorix.innorixexagent.*` / `CN=INNORIX.CA,O=INNORIX,C=KR` | G | 1 | G: `/tmp/INNORIX-EX`에 설치되어 재시동하면 사라지고 receipt 11개와 신뢰된 루트만 남음 |
| **SecuKit NXS** (KICA) | 앱 | `/Applications/kica/secukitnx.app`, `/Applications/kica/Uninstaller.app` | B | 1 | launchd `com.kica.secukitnx*`, receipt `com.kica.secukitnx`, 인증서 "KICA NXS Root CA" |
| **KSign CASE Agent** | 앱 | `/Applications/KCaseAgentForMac.app` | B | 1 | `~/Library/Logs/KCaseAgentForMac`, launchd `com.ksign.*` |
| **VestCert** (Yettiesoft) | 앱 | `/Applications/VestCert.app`, `~/Library/MangoWire` | B | 1 | B는 인증서 "MangoWire"를 VestCert에 연결. G도 `CN=Root,OU=MangoWire,O=Personal,C=KR`(사용자 신뢰)를 발견했지만 "installing component is not identified" → 이름은 2개 출처, 제품 귀속은 B만 |
| **SignKorea local root** | 인증서 | `CN=Root,OU=SignKorea NA,O=Personal,C=KR` (login 키체인, 사용자 신뢰) | G | 1 | 설치 구성요소 미확인 |
| **XecureWeb** (SoftForum) | 폴더 | `/Applications/XecureWebUnified`, `/Applications/XecureWeb`, `/Library/Internet Plug-Ins/npXecureMacuxNPPlugin.plugin` | B | 1 | |
| **CertShare xFree** | 폴더 | `/Applications/CertShareXFree` | B | 1 | receipt `com.softforum.certsharexfree` |
| **nProtect SecuLog** | 폴더 | `/Applications/nProtect SLM`, `/Library/Internet Plug-Ins/npefdsplugin.plugin`, `~/INCAInternet` | B | 1 | receipt `com.nprotect.nprotectEfds` |

- 제작사 언인스톨러가 남기는 것(G가 스크립트와 바이너리 문자열을 읽고 일부는 VM에서 실행해 확인):
  - Veraport와 Delfino 언인스톨러는 plist만 지운다.
  - CrossWeb EX 언인스톨러는 Firefox manifest와 localhost 인증서를 남긴다.
  - MagicLine4NX 언인스톨러는 receipt와 루트 CA를 남긴다.
  - nxKey 언인스톨러는 `/Library/Extensions/TKVHD.kext`를 남길 가능성이 있다(미검증).
  - 루트 CA를 지우는 언인스톨러는 ASTx(SHA-1로 지움)와 nProtect(이름으로 지움)뿐이다.
  - 출처: [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- 공식 설치 파일 URL(사실 기록용): ASTx는 `safetx.ahnlab.com/master/mac/astx.dmg`(KB·NH가 사용)이다. AnySign4PC는 `download.softforum.com/Published/AnySign/v1.1.5.0/anysign4pc_mac_universal.pkg`이다. Veraport는 `download.kbstar.com/security/wizvera/veraport/g3/veraport-g3.pkg`이다. nxKey는 `download.raonsecure.com/TouchEnnxKey/current/TouchEn_nxKey_Installer.pkg`(R)와 신한·하나 경로가 있다 — [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md), [R](http://faq.touchen.co.kr/nxKey/page/damage_mac.htm)
- 아키텍처(G 확인): Veraport, nProtect, MagicLine4NX는 x86_64 전용이고, ASTx, AnySign4PC, IPinside는 유니버설이다. ASTx는 macOS 12 이상이다 — [products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json), [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)

### Inferences
- **새로 넣을 우선순위 후보**는 2개 이상 독립 출처(G 포함)가 정확한 식별자로 일치하는 제품이다. TouchEn nxKey와 CrossEX Service(같이 설치됨), Veraport, Delfino, nProtect Online Security, MagicLine4NX가 해당한다. 이 다섯 묶음은 앱 폴더, launchd, receipt, 인증서 DN이 G와 B 사이에서 일치한다.
- 인증서는 SHA-1 고정 매칭이 가능한 것이 사실상 **ASTxRoot2**(G) 하나다. VERAPORT-CA, DELFINO-CA, CrossWeb EX/Initech의 localhost 인증서처럼 설치할 때마다 새로 만들어지는 인증서는 "subject DN 전체 + 자체 서명" 규칙으로 처리해야 한다. 그런데 이들 leaf(`127.0.0.1`, `localhost`)는 자체 서명이 아니다. 해당 CA가 발급한 것이다. 따라서 leaf까지 지우려면 "발급자 DN 일치" 규칙이 따로 필요하다. 이는 프로젝트 규칙 5와 대조해 볼 지점이다.
- CrossEX는 nxKey와 CrossWeb EX가 함께 쓰는 공용 모듈이다. CrossWeb EX를 이미 지원하는 이 앱에서 `iniLINE/CrossEX` 폴더 처리 정책(G는 "shared" 처리, VM에서 빈 폴더가 남음)을 다시 확인할 필요가 있다.
- kext(TKVHD, TKUKMD, TEFWNet)와 시스템 확장(com.nprotect.nosfw)은 두 출처 모두 직접 지우지 않는다. 같은 방침(보고만 하고 제작사 언인스톨러 안내)이 업계 관행으로 보인다.

### Gaps
- IPinside, MagicLine4NX, nProtect의 공식 설치 파일 URL은 G도 찾지 못했다(Veraport 서버 쪽 배포). 이들의 설치 파일 내용(payload)을 독립적으로 확인한 출처는 없다. 정보는 설치본 관찰(G)과 B의 주장뿐이다.
- ASTxRoot2 말고는 SHA-1 지문을 공개한 출처가 없다.
- SecuKit NXS, KSign, VestCert, XecureWeb, KSCertRelay, nxWeb, CertShare, SecuLog, CertConverter의 경로는 B 하나에만 있다(1개 출처). B의 근거 문서(ANALYSIS.md)는 공개되지 않았다.
- 블로그 [ssumer Q&A](https://ssumer.com/qa-%EA%B8%B0%EC%97%85%EC%9D%80%ED%96%89-%EB%A7%A5-%EC%82%AC%ED%8C%8C%EB%A6%AC-%EB%98%90%EB%9D%BC%EC%9D%B4-%ED%94%8C%EB%9F%AC%EA%B7%B8%EC%9D%B8-%EC%82%AD%EC%A0%9C-%EB%B0%A9%EB%B2%95/)(Veraport.plugin), [macinjune](https://macinjune.com/)(ASTx 삭제), [yoonbh2714](https://yoonbh2714.blogspot.com/2019/02/blog-post_12.html)(2019)은 검색 스니펫만 보았거나 404여서 개수에 넣지 않았다.

---

## 3. 사용자가 많이 불평하는 맥 제품 (2023~2026, 우선순위 신호)

### Takeaway
게시글 수로 정량화할 만큼의 불평 데이터는 모으지 못했다. 맥쓰사(네이버 카페)는 로그인이 필요하고, Reddit 결과는 0건이었다. 정성 신호로는 nProtect(CPU·발열·백그라운드 알림), ASTx(종료·삭제 어려움), TouchEn·Veraport·IPinside(재설치 반복)가 반복해서 나온다. 사용처 빈도는 B의 49개 기관 조사가 가장 구체적이다. Veraport, ASTx, TouchEn nxKey, IPinside, AnySign4PC, Delfino가 각각 5~7곳에서 쓰인다.

### Cited Findings
- nProtect: 프로세스 `nosintgdmn`이 CPU를 "99.8%"까지 썼고 댓글에는 "80도 넘어가서" 고생했다는 글이 있다(2021-05-12) — [dobiho](https://dobiho.com/50126/)
- nProtect: "백그라운드 항목이 추가됨" 알림이 "INCA Internet Co., Ltd"로 뜬다. `sfltool resetbtm`으로 대응했다(2023-04-19) — [JuneTein](https://www.junetein.com/blog/%EB%A7%A5%EB%B6%81-%EB%B0%B1%EA%B7%B8%EB%9D%BC%EC%9A%B4%EB%93%9C-%ED%95%AD%EB%AA%A9%EC%9D%B4-%EC%B6%94%EA%B0%80%EB%90%A8-nProtect-%EC%82%AD%EC%A0%9C)
- nProtect: 언인스톨러가 동작하지 않아 터미널로 지웠다(2021-07-25) — [velog](https://velog.io/@maliethy/mac-nProtect-terminal%EC%97%90%EC%84%9C-%EC%82%AD%EC%A0%9C%ED%95%98%EA%B8%B0)
- 재설치 반복: 2026-04-15 글은 맥북에서 보안 프로그램 설치가 반복되는 문제의 대응으로 TouchEn(폴더 표기는 raonk), Veraport, IPinside, CrossWarpEX 폴더 삭제와 nProtect·한컴시큐어 인증서 신뢰 설정을 안내한다 — [익스트림 매뉴얼](https://extrememanual.net/59812)
- ASTx: 언인스톨러가 실행 중인 프로세스 때문에 막히면 활성 상태 보기에서 "astx"를 강제 종료한 뒤 지우라는 안내가 있다(2020-02-27) — [xross](https://blog.xross.kr/m/209). 비슷한 글로 [익스트림 매뉴얼 55025](https://extrememanual.net/55025)(날짜 미확인)이 있다.
- ASTx 공식: 2025년 7월 패치로 일반 버전에서 "시작 유형 선택 기능이 제거"되었다 — [AhnLab 고객지원](https://ask.ahnlab.com/hc/ko/articles/48420503668505). macOS 11 이하는 2025년 11월 이후 설치를 지원하지 않는다 — [AhnLab 공지](https://ask.ahnlab.com/hc/en-us/articles/50384903925785--Notice-End-of-OS-Support-for-ASTx-for-Mac-macOS-11)
- 클리앙 맥당: "은행 보안프로그램들, 설치 후 깔끔하게 제거가 가능할까요?"(2025-06-24). 특정 제품명은 없었고, 답변은 UTM 가상머신, 구라제거기, 식탁보 프로젝트를 권했다 — [클리앙](https://www.clien.net/service/board/cm_mac/19010960). 백그라운드 항목 정체 확인 글(2022-12-21)에서는 `~/Library/LaunchAgents`, `/Library/LaunchAgents`, `/Library/LaunchDaemons`, `/Library/StartupItems` 확인을 권했다 — [클리앙](https://www.clien.net/service/board/cm_mac/17799646)
- 사용처 빈도(B, 2026년 10월 은행·관공서 49곳 조사):
  - ASTx: 신한·우리·SC제일·씨티·수협·산업은행, 새마을금고, 이택스
  - TouchEn nxKey: 홈택스, 위택스, 인터넷등기소, 국민건강보험, 고용24, 우체국예금
  - Veraport: 국민·하나·SC제일·IBK기업·수협은행, 홈택스, 국민건강보험
  - Delfino: 국민·하나·IBK기업·씨티은행, 새마을금고, 신협
  - IPinside: 우리·하나·IBK기업·SC제일·수협은행, 홈택스
  - AnySign4PC: 정부24, 인터넷등기소, 전자소송, 고용24, 4대보험, 병무청
  - nProtect: IBK기업은행, 우체국, 이택스, 복지로, 특허로
  - CrossWeb EX: 신한·농협·SC제일·수협·부산은행
  - MagicLine4NX: 홈택스, 나라장터
  - 출처: [B README](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/README.md)
- G의 조사: 우리은행은 맥용으로 AnySign4PC와 IPinside 3.0.0.3만 안내한다(Veraport, ASTx, nProtect는 윈도우만). IBK는 TouchEn nxKey, Delfino, INCA nProtect(`nppfs`)를 쓴다. KB는 맥에서 ASTx 기능 중 "personal firewall + device info only"만 지원한다고 밝힌다 — [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md), [products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json)
- 보안 연구 쪽 배경: Vladimir Palant의 한국 뱅킹 보안 연재(2023)가 있다 — [palant.info 중간 결론](https://palant.info/2023/02/20/south-koreas-banking-security-intermediate-conclusions/), [Veraport](https://palant.info/2023/03/06/veraport-inside-koreas-dysfunctional-application-management/). USENIX Security 2025 논문 "Too Much of a Good Thing: (In-)Security of Mandatory Security Software for Financial Services in South Korea"가 구라제거기를 연구 도구로 썼다 — [teus.me 글(2026-04-09)](https://github.com/bluenlive/bluenlive.github.io/blob/master/_posts/2026-04-09-hoaxeliminator_in_paper.md), [USENIX](https://www.usenix.org/conference/usenixsecurity25/presentation/yun). 이 둘은 주로 윈도우 기준이다.

### Inferences
- 불평과 사용처 신호를 합치면 신규 우선순위는 **TouchEn nxKey(+CrossEX) ≈ Veraport ≈ nProtect > Delfino > MagicLine4NX** 순으로 보인다. nProtect는 시스템 확장, CPU, 백그라운드 알림 때문에 불평 신호가 가장 강하다. 다만 맥 배포 경로는 확인되지 않았다(G).
- 백그라운드 항목 알림은 맥 사용자가 이 프로그램들을 알아채는 주된 계기로 보인다. 그래서 launchd 항목 정리가 사용자 체감에 가장 크게 영향을 줄 것으로 추정한다.

### Gaps
- 맥쓰사(네이버 카페), 네이버 블로그 전반, Reddit에서 2023~2026년 게시글을 정량으로 세지 못했다. 카페는 로그인이 필요하고, Reddit 관련 글은 검색되지 않았다.
- Apple 지원 커뮤니티(한국어)에서 관련 글을 찾지 못했다.

---

## 4. 윈도우 구라제거기(BLUEnLIVE)의 대상 제품명 (후보 체크리스트 전용)

### Takeaway
구라제거기 최신판은 **7.62(2026-10-21)**이다. teus.me는 전체 대상 목록을 한 페이지로 공개하지 않는다. 버전별 릴리스 노트에 "대상 프로그램 추가" 항목을 **부분 마스킹(∗)**해서 적을 뿐이다. 아래는 제품명 수준의 후보다. 마스킹된 항목은 풀지 않았다. 다른 독립 출처로 이름이 확인된 것만 제품명으로 적었다. 맥 경로는 모두 위 2절의 맥 출처에서 가져왔고, 구라제거기 자료(윈도우 경로·레지스트리)에서 유추한 것은 없다.

### Cited Findings
- 버전과 날짜: 7.62(2026.10.21), 7.60(2026.8.9), 7.58(2026.6.8), 7.56(2026.4.15), 7.55(2026.2.6), 7.53(2025.12.8). x86, x64, ARM64 윈도우 빌드만 있고 맥 언급은 없다. 7.55에서는 MarkAny 계열("Ma∗∗An∗") "탐색 범위를 확대하고, 제거시 제작사 uninstaller를 추가로 실행하도록 보강"했다 — [teus.me 7.62 글](https://teus.me/hoaxeliminator/HoaxEliminator7.55/)
- 7.52(2025.10.2)에 "삭제되지 않은 인증키를 보여주는 항목 추가"가 들어갔다. 마스킹된 루트 인증서 5종이고, 제작사 계열로 보면 Wizvera(Delfino, Veraport), DreamSecurity 등이다 — [teus.me 7.53 글 원문](https://github.com/bluenlive/bluenlive.github.io/blob/master/_posts/2025-12-08-HoaxEliminator7.45.md)
- 소개문에서 대표 대상으로 마스킹된 "nProte∗∗"와 "안∗ 온라인 시큐∗∗"를 언급한다 — [teus.me 구라제거기](https://teus.me/HoaxEliminator)
- 제3자 블로그(2026-01-08)가 구라제거기 대상으로 정리한 제품명: IPinside LWS Agent, INITECH NI 시리즈, DreamSecurity MagicLine 시리즈, TOBESoft XPlatform/MiPlatform, Penta Security Issac 시리즈, SoftCamp SecureKeyStroke, AnySign, Xecure, nProtect Online Security, AhnLab Safe Transaction, Wizvera Delfino, VeraPort, CrossWeb EX, RaonSecure TouchEn, Anti Keylogger. 표에 있는 항목: inLINE CrossEX Service, MarkAny WebDRM, NoAX SVC, TouchEn nxKey With E2E(32/64bit), Veraport, AnySign4pc, Crosscert UniCrsv3, MarkAny e-PageSafer, KeySharp BIZ, KeySharp CertRelay, MagicLine4NX, Delfino G3, WIZVERA Process Manager, "악성 웹 사이트탐지 서비스 ASP Engine" — [jab-guyver](https://jab-guyver.co.kr/2441?category=814853)
- 우리은행 보안 프로그램 설치 상태 페이지(윈도우 기준)가 나열하는 제품: Veraport, XecureWeb, TouchEnkey, Aosmqr(AhnLab Online Security), Netizen, IPinsideLWS, FWGrid, Report Designer, ePageSAFER, SGXaccx — [우리은행 CQSCT0089](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0089)

**후보 체크리스트 (제품명 / 맥판 존재 근거 / 이 앱 보유 여부)**

| 제품(윈도우 구라제거기 대상 계열) | 맥판 근거 | 맥 흔적 출처 수(2절) | 이 앱 |
|---|---|---|---|
| AhnLab Safe Transaction | 있음 — G, B, M, AhnLab 공지 | 2~3 | 보유 |
| AhnLab Online Security(방화벽, Aosmqr) | 예전 맥판 — B, M | 2(약) | — |
| nProtect Online Security | 있음 — G, B, M, D, J, V | 2~4 | — |
| nProtect Netizen | 예전 맥판 — B(NPAPI), M | 1 | — |
| TouchEn nxKey | 있음 — G, B, M, R | 2~4 | — |
| TouchEn nxWeb / nxFirewall | 있음 — B(둘 다), M(nxFirewall) | 1~2 | — |
| iniLINE CrossEX Service / CrossWarpEX | 있음 — G, B, M, E | 2~3 | — (CrossWeb EX와 공용) |
| INISAFE CrossWeb EX | 있음 — G, B, M | 2 | 보유 |
| INISAFE MoaSign EX/S | 예전 맥판 — M | 1 | — |
| IPinside LWS Agent | 있음 — G, B, M, E | 2~4 | 보유 |
| AnySign4PC | 있음 — G, B, M | 2~3 | 보유 |
| XecureWeb | 맥판 주장 — B만 | 1 | 보유 가능성 있음(SoftForum 계열. 실제 범위는 앱 코드로 확인 필요) |
| CertShare xFree (SoftForum) | B만 | 1 | 같은 확인 필요 |
| Veraport (+WIZVERA Process Manager) | 있음(Veraport) — G, B, M, E. Process Manager 맥판 근거 없음 | 2~4 | — |
| Delfino (G3) | 있음 — G, B, M | 2 | — |
| KeySharp BIZ / KeySharp CertRelay(KSCertRelay) | 있음 — G(NX Biz), B(Biz/NX Biz, KSCertRelay nx) | 1~2 | — |
| MagicLine4NX / MagicLine 시리즈 | 있음 — G, B, M(NTS) | 2 | — |
| MarkAny ePageSAFER / WebDRM / MaSafeViewer | 있음(MaSafeViewer, ePageSafer) — B, M. WebDRM 맥판 근거 없음 | 2(약) | — |
| UniSign / UniCRS (CrossCert) | 예전 NPAPI만 — M. B는 미검증 | 1 | — |
| SecuKit NXS (KICA) | B만. 구라제거기 7.32 릴리스 노트의 마스킹 항목으로 제품군 식별(힌트 경로) | 1 | — |
| SoftCamp(SecureKeyStroke, 웹 보안 패키지) | **맥판 근거 없음**. 업체 키워드는 S에만 있음. 7.34(2024.7.6)와 7.60(2026.8.9) 릴리스 노트에 SoftCamp 계열 마스킹 항목이 있음(힌트 경로) | 0 | — |
| ezPDF 계열(Unidocs) | **맥 근거 없음**. B의 "숨은 항목" 키워드에 `ezpdf`만 있음. 7.62 마스킹 항목으로 키워드 식별(힌트 경로) | 0 | — |
| ISign+ (PKI·암호화) | **맥 근거 없음**. 7.45 마스킹 항목으로 키워드 식별(힌트 경로) | 0 | — |
| Penta Security Issac, TOBESoft XPlatform/MiPlatform, NoAX SVC, Anti Keylogger, ASP Engine | 맥판 근거를 찾지 못함 | 0 | — |
| (윈도우 대상이 아님) INNORIX EX Agent, RAON K, SignKorea/MangoWire 루트, Printmade3, NTS 홈택스 모듈, nProtect SecuLog, Delfino CertConverter, KSign CASE, VestCert | 맥 출처(G 또는 B)에만 있음 | 1~2 | — |

- 힌트(구라제거기 마스킹 목록)로 찾은 제품 메모:
  - SecuKit NXS: 맥 흔적은 B 하나뿐이다.
  - SoftCamp 계열: 맥 흔적이 없다.
  - ezPDF 계열: 맥 흔적이 없다(B의 탐지 키워드뿐).
  - ISign+: 맥 흔적이 없다.
  - MarkAny 계열: 맥 흔적은 B와 M에 있다.
  - 7.52의 루트 인증서 항목(Wizvera, DreamSecurity 계열): 맥에서는 G와 B가 `VERAPORT-CA`, `DELFINO-CA`, `Dreamsecurity ROOT CA`를 독립적으로 기록했다.
  - 나머지 마스킹 항목(문서 뷰어, 애드웨어 성격 등)은 금융·공공 보안 프로그램으로 보기 어렵다. 맥판 근거도 없어 기록하지 않았다.
  - 출처: [teus.me 원문 저장소의 릴리스 글들](https://github.com/bluenlive/bluenlive.github.io/tree/master/_posts)

### Inferences
- 맥판이 확인되었고 구라제거기 대상 계열과도 겹치는 미보유 제품은 nProtect, TouchEn nxKey/CrossEX, Veraport, Delfino, MagicLine4NX, KeySharp, MarkAny다. 이 목록은 2절의 우선순위와 같다.
- 구라제거기 대상의 상당수(SoftCamp, Penta, TOBESoft, ezPDF, ISign+ 등)는 맥판 근거가 없다. 그래서 체크리스트에 "맥판 없음 확인 필요"로 남기는 편이 맞다.

### Gaps
- 사용자가 말한 "부분 마스킹된 전체 삭제 목록"은 teus.me와 원문 저장소(bluenlive.github.io)에서 하나의 페이지로 찾지 못했다. 찾은 것은 버전별 "대상 프로그램 추가" 마스킹 항목뿐이다. 프로그램 안의 목록은 다운로드·실행 금지 조건 때문에 보지 않았다.
- 나무위키 "구라 제거기" 문서는 직접 가져오지 못했다(검색 결과에만 나옴).
- 구라제거기 전체 대상 수(제품 개수)는 공식 수치를 찾지 못했다.
