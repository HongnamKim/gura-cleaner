# 맥 키보드 보안·방화벽·단말정보·통합설치 프로그램의 설치 흔적 (macOS)

조사일: 2026-12-07. 웹 자료와 공개 GitHub 저장소만 읽었다. 설치 파일을 받거나 설치·실행하지 않았다.

**근거 표시**
- **(a)** 제작사 또는 배포 은행의 공식 문서, 제작사 제거 프로그램 안내
- **(b)** 사용자 글, 스크립트, 제3자 도구의 관찰 기록(URL 포함)
- **(c)** 추론(출처 없음, 실제 설치로 확인해야 함)

**출처 품질 메모 (먼저 읽을 것)**
- 가장 자세한 출처는 GitHub `hjun1052/gurakilla`의 `research/` 폴더다(이하 "GuraKilla"). 2026-11-08에 macOS 26.6.2(Apple silicon)에서 기록했다. 은행이 배포한 공식 pkg를 받아 `pkgutil --expand`/`lsbom`으로 정적 분석했고, 일회용 macOS VM에 실제로 설치해 설치 전후 목록을 비교했다. 제3자 기록이므로 **(b)**로 표시한다. 다만 같은 출처 안에서도 "VM에서 관찰"과 "바이너리 문자열만 읽음"은 구분해 적었다. VM 출력에 `System Integrity Protection status: disabled`가 찍혀 있다. SIP가 켜진 일반 맥에서는 일부 동작(특히 kext 복사)이 다를 수 있다.
- GitHub `bambari0410/hoax-eliminator-for-mac`(이하 "HoaxEliminator")은 "제작사가 배포하는 맥용 설치 파일을 설치하지 않고 풀어서 확인"했다고 밝힌다. 하지만 근거 문서(ANALYSIS.md)는 공개하지 않았다. 목록에 와일드카드(glob)가 많아, 구라청소기 안전 규칙 2번(정확한 경로만)에 맞게 쓰려면 정확한 이름을 다시 확인해야 한다. **(b)**
- `kyujin-cho/MacSAFER`의 `plugins.json`은 2018~2019년 자료로, NPAPI 시절 경로가 섞여 있다. **(b, 오래됨)**
- `vedihi326/banksec`(2026-10)은 키워드로 탐지하는 도구다. 제품별 정확한 경로는 거의 없다.

---

## 1. To∗∗∗En n∗K∗y (라∗시∗어, 키보드 보안) — 함께 설치되는 i∗iL∗∗E Cro∗∗∗X Service 포함

### Takeaway
To∗∗∗En n∗K∗y 맥판은 `/Applications/To∗∗∗En n∗K∗y`(제거 앱만 있음)와 `/Library/Application Support/r∗∗nsecure/To∗∗∗En n∗K∗y`(실제 실행 파일)에 설치된다. launchd 작업 3개(데몬 1, 에이전트 2), pkg 기록 `com.r∗∗nsecure.pkg.n∗k∗y`, 가상 키보드 커널 확장 `T∗∗HD.kext`, NPAPI 플러그인 링크를 남긴다. 설치 과정에서 i∗iL∗∗E **Cro∗∗∗X Service**도 자동으로 깔린다. Cro∗∗∗X는 따로 pkg 기록 2개와 사용자 LaunchAgent를 남기고, 2099년까지 유효한 고정 루트 인증서 `i∗iL∗∗E Cro∗∗∗X RootCA2`를 시스템 키체인에 신뢰로 추가한다. 제작사 제거 프로그램(TKUn∗∗∗ta∗l.app)은 pkg 기록도 인증서도 지우지 않는 것으로 보고됐다.

### Cited Findings

**제작사 공식 (a)**
- 맥용 설치 파일: `https://download.r∗∗nsecure.com/To∗∗∗Enn∗K∗y/current/mac/To∗∗∗En_n∗K∗y_Installer.pkg`. 라∗시∗어 To∗∗∗En n∗K∗y FAQ 다운로드 페이지에 있는 링크다. — [To∗∗∗En n∗K∗y FAQ 다운로드](https://faq.to∗∗∗en.co.kr/n∗K∗y/download/download.html)
- 제작사 제거 방법: "OS X 루트디렉터리의 응용프로그램/To∗∗∗En n∗K∗y/TKUn∗∗∗ta∗l.app"을 더블클릭 → "삭제" → 계정 암호 승인. 완료 메시지는 뜨지 않는다. 강제 제거용 `T∗∗l∗Cl∗an∗r.app`(`https://download.r∗∗nsecure.com/To∗∗∗Enn∗K∗y/current/T∗∗l∗Cl∗an∗r.app`)은 "모든 키보드보안 파일"을 지운다고만 적혀 있다. 지우는 파일 목록은 공개되지 않았다. 날짜와 버전 표기는 없다. — [라∗시∗어 FAQ: 키보드보안 삭제(Mac)](http://faq.to∗∗∗en.co.kr/n∗K∗y/page/damage_mac.htm)
- "macOS Mojave 버전부터 키보드보안 정상적인 동작을 위해 가상 키보드 드라이버 설치가 필요"하며, '보안 및 개인 정보 보호'에서 '허용'을 눌러야 한다. 커널 확장 승인 절차를 말한다. — [라∗시∗어 FAQ: 시스템 확장 프로그램 차단됨](https://faq.to∗∗∗en.co.kr/n∗K∗y/page/driver_set.html)
- "macOS 27 … 버전부터 키보드보안 정상적인 설치를 위해서는 Rosetta 설치가 선행되어야" 한다(`softwareupdate --install-rosetta`). 인텔 전용 바이너리라는 뜻이다. — [라∗시∗어 FAQ: Rosetta](https://faq.to∗∗∗en.co.kr/n∗K∗y/page/rosetta_set.html)
- Safari 11부터 "to∗∗∗enex Cro∗∗∗X NP Plugin" 플러그인 허용이 필요하다는 안내가 있다(구형 NPAPI 경로). — [라∗시∗어 FAQ: Safari 플러그인](https://faq.to∗∗∗en.co.kr/n∗K∗y/page/plugin_set.htm)
- 제작사 FAQ의 맥 항목 목록: Safari 플러그인 활성화, 시스템 확장 차단, macOS 27 설치 실패. — [To∗∗∗En n∗K∗y FAQ Mac 목록](https://faq.to∗∗∗en.co.kr/n∗K∗y/list_mac.html)

**VM 설치 관찰 (b)** — GuraKilla, 2026-11-08, 신∗ 배포 pkg "To∗∗∗En n∗K∗y_1.0.0.18"
- 설치로 추가된 pkg 기록: `com.r∗∗nsecure.pkg.n∗k∗y`(버전 1.0), `kr.co.i∗il∗∗e.pkg.Cro∗∗∗XPackage`(1.0), `kr.co.i∗il∗∗e.pkg.Cro∗∗∗XServicePackage`(1.0.1.11). — [GuraKilla VM diff-install](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/diff-install.md); [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/1-installed.json)
- launchd (plist 경로, 레이블, 실행 파일, 소유자 root, 모두 RunAtLoad+KeepAlive). [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/1-installed.json); [plan.txt](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/plan.txt)
  - `/Library/LaunchDaemons/com.r∗∗n.to∗∗∗en.n∗k∗y.plist` → 레이블 `com.r∗∗n.to∗∗∗en.n∗k∗y`, system 도메인, `/Library/Application Support/r∗∗nsecure/To∗∗∗En n∗K∗y/T∗K_Daemon` (root로 실행)
  - `/Library/LaunchAgents/com.r∗∗n.agent.to∗∗∗en.n∗k∗y.plist` → 레이블 `com.r∗∗n.agent.to∗∗∗en.n∗k∗y`, gui 도메인, 같은 `T∗K_Daemon`
  - `/Library/LaunchAgents/com.r∗∗n.to∗∗∗en.UserAgent.plist` → 레이블 `com.r∗∗n.to∗∗∗en.UserAgent`, gui 도메인, `/Library/Application Support/r∗∗nsecure/To∗∗∗En n∗K∗y/T∗K_UserAgent.app/Contents/MacOS/T∗K_UserAgent`
  - Cro∗∗∗X: `~/Library/LaunchAgents/kr.co.i∗il∗∗e.cro∗∗∗x-service.plist` → 레이블 `kr.co.i∗il∗∗e.cro∗∗∗x-service`, `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/cro∗∗∗x/Cro∗∗∗XService` (사용자 홈 폴더 안. 사용자마다 있을 수 있음)
- 앱 번들과 번들 ID (팀 ID): `/Applications/To∗∗∗En n∗K∗y/TKUn∗∗∗ta∗l.app` = `com.r∗∗nsecure.TKUn∗∗∗ta∗l` 1.0.0.3; `…/r∗∗nsecure/To∗∗∗En n∗K∗y/T∗K_UserAgent.app` = `com.r∗∗n.to∗∗∗en.UserAgent` 1.0.0.2; `…/T∗Ag∗∗t.app` = `com.r∗∗nsecure.T∗Ag∗∗t` 1.0.0.3; `…/TKP∗∗f.app` = `com.r∗∗nsecure.TKP∗∗f` 1.0.0.1 (모두 팀 `9TKT2BJHQF`). `/Applications/Cro∗∗∗X/cro∗∗∗x/UnInstallCro∗∗∗XService.app` = `com.yourcompany.UnInstallCro∗∗∗XService` 9.0.0.0; `/Applications/Cro∗∗∗X/to∗∗∗enex/UnInstallCro∗∗∗X.app` = `com.yourcompany.UnInstallCro∗∗∗X`; `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/Cro∗∗∗xChrome.app` = `i∗iL∗∗e.Cro∗∗∗xChrome` (모두 팀 `W77CBPNBYQ`). — [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/1-installed.json)
  - Cro∗∗∗X 번들 ID가 `com.yourcompany.*`(템플릿 그대로)다. 번들 ID만으로 제품을 판정하면 다른 앱과 겹칠 수 있다.
- 실행 중 프로세스: `T∗K_Daemon`(root, 코드서명 Identifier `T∗K_Daemon3`), `Cro∗∗∗XService`(사용자, 부모와 자식 2개). — [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/1-installed.json); 기존 설치본의 프로세스 목록은 `T∗K_Daemon (root), T∗K_UserAgent, T∗Ag∗∗t`. — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- 추가된 폴더와 파일: `/Applications/To∗∗∗En n∗K∗y`, `/Applications/Cro∗∗∗X/cro∗∗∗x`, `/Applications/Cro∗∗∗X/to∗∗∗enex`, `/Library/Application Support/r∗∗nsecure/To∗∗∗En n∗K∗y`, `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X`, `/Library/Internet Plug-Ins/npr∗∗nto∗∗∗enex.plugin`, `/Library/Extensions/T∗∗HD.kext`. — [diff-install.md](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/diff-install.md)
- 브라우저 네이티브 메시징 매니페스트 (a의 "To∗∗∗En PC보안" 확장과 연결):
  - `/Library/Google/Chrome/NativeMessagingHosts/kr.co.r∗∗n.to∗∗∗enex.json` → 실행 파일 `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/Cro∗∗∗xChrome.app/Contents/MacOS/Cro∗∗∗xChrome`, 허용 확장 ID `dncepekefegjiljlfbihljgogephdhph`, `dcpajfpljdghlmibcekolainmngcbpmb`
  - `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.r∗∗n.to∗∗∗enex.firefox.json` → 허용 `to∗∗∗enex@r∗∗n.co.kr`
  — [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/1-installed.json)
- 인증서: `i∗iL∗∗E Cro∗∗∗X RootCA2`가 `/Library/Keychains/System.keychain`에 admin 도메인 신뢰로 추가된다. subject는 `CN=i∗iL∗∗E Cro∗∗∗X RootCA2,O=i∗iL∗∗E Co.\, Ltd.,L=Seoul,ST=Some-State,C=KR`, 자체 서명, notBefore 2018-10-10 08:28:15 GMT, notAfter 2099-12-31 08:28:15 GMT. SHA-256은 `22:EC:41:46:3F:63:23:37:27:DC:1C:CA:0E:5E:CD:60:4F:AF:02:BD:92:12:AB:B0:42:06:BA:7D:1B:65:6A:43`이다. 날짜가 고정이라 **패키지에 들어 있는 고정 인증서**다. **SHA-1은 공개 자료에서 찾지 못했다.** — [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/1-installed.json); [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- To∗∗∗En n∗K∗y 자체는 루트 인증서를 추가하지 않는다. 인증서는 Cro∗∗∗X 쪽에서만 추가된다. — [GuraKilla compatibility-matrix.md](https://github.com/hjun1052/gurakilla/blob/main/research/compatibility-matrix.md)

**설치 프로그램 정적 분석 (b)** — GuraKilla, 실행 여부 미확인
- preinstall/postinstall이 셸 스크립트가 아니라 **컴파일된 x86_64 프로그램**이다. 안에 다음 문자열이 들어 있다. `installer -pkg /Library/Cro∗∗∗XService_Install.pkg`, `installer -pkg /Library/r∗∗n_to∗∗∗enex_Install.pkg`(중첩 설치), `cp -r /Library/T∗∗HD.kext /Library/Extensions/`, `/System/Library/Extensions/`, `kextload -b com.r∗∗n.to∗∗∗en.VirtualHIDDevice`, `sudo mount -uw /`(SIP가 켜진 macOS 11+에서는 막힘), `launchctl bootstrap/enable gui/%s …to∗∗∗en…`, `/Library/Internet Plug-Ins`에 `npr∗∗nto∗∗∗enex.plugin` 심볼릭 링크 생성. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- 신∗ pkg(1.0.0.18, 서버 Last-Modified 2025-05-15), 하∗ pkg(1.0.0.13, 2022-07-05), IB∗ pkg(2023-06-01, 서명 2023-02-27, **공증 티켓 미첨부**). pkg ID는 셋 다 `com.r∗∗nsecure.pkg.n∗k∗y 1.0`, 서명자 R∗∗nSecure Co., Ltd.(9TKT2BJHQF). — [GuraKilla products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json)
- 기존 설치본에서 `/Library/Extensions/T∗∗HD.kext`가 발견됐다(로드되지 않은 상태). 서명 팀은 **Z4BS3F3UYR**로, 앱의 팀(9TKT2BJHQF)과 다르다. GuraKilla 저장소는 `/Library/Extensions/TKU∗∗D.kext`도 To∗∗∗En kext로 등록해 두었다. 다만 VM 설치에서 관찰된 kext는 T∗∗HD 하나뿐이다. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md); [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift)
- 제작사 TKUn∗∗∗ta∗l.app의 한계: 문자열로 보면 kext를 `/System/Library/Extensions`에서만 지운다. 그래서 `/Library/Extensions/T∗∗HD.kext`는 남을 것으로 보인다(미검증). Cro∗∗∗X는 제거하지 않는다. pkg 기록과 인증서도 지우지 않는다. — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- Cro∗∗∗X 제거 앱은 두 개(`/Applications/Cro∗∗∗X/cro∗∗∗x/UnInstallCro∗∗∗XService.app`, `/Applications/Cro∗∗∗X/to∗∗∗enex/UnInstallCro∗∗∗X.app`)다. 둘 다 `kr.co.r∗∗n.to∗∗∗enex.firefox.json`과 `i∗iL∗∗E Cro∗∗∗X RootCA2`를 지우지 않는다. — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- 공용 폴더 주의: `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X`와 `/Applications/Cro∗∗∗X`는 To∗∗∗En n∗K∗y와 IN∗S∗∗E C∗o∗s∗eb EX가 함께 쓴다. 단 `Cro∗∗∗X/c∗o∗s∗ebex` 하위 폴더는 C∗o∗s∗eb EX의 pkg 기록에 속한다. — [GuraKilla cleanup-verification.md](https://github.com/hjun1052/gurakilla/blob/main/research/cleanup-verification.md)

**다른 사용자·도구 관찰 (b)**
- 실제 맥(macOS 26.5.2, 2026-10-04)의 `/Library/LaunchDaemons` 목록에서 `com.r∗∗n.to∗∗∗en.n∗k∗y.plist`가 관찰됐다(같은 목록에 `com.i∗∗∗re∗en.n∗∗daemon.plist`, `com.so∗t∗∗∗um.an∗s∗∗n.plist`도 있음). — [slack.green 글](https://slack.green/en/blog/how-to-check-if-work-mac-is-monitored)
- HoaxEliminator: 설치 프로그램이 `/Library`에 먼저 복사한 뒤 지우지 않는 사본 목록을 적었다. `/Library/T∗K_Daemon`, `/Library/T∗K_Daemon2`, `/Library/T∗K_Daemon3`, `/Library/T∗K_UserAgent.app`, `/Library/T∗∗HD.kext`, `/Library/TKU∗∗D.kext`, `/Library/com.r∗∗n.to∗∗∗en.UserAgent.plist`이고, Cro∗∗∗X 쪽은 `/Library/r∗∗n_to∗∗∗enex_Install.pkg`, `/Library/Cro∗∗∗XService_Install.pkg`다. 이 밖에 `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/n∗k∗y.json`, `~/Library/Preferences/com.r∗∗n.to∗∗∗en.n∗k∗y*`, `~/Library/Preferences/com.r∗∗n.to∗∗∗en.UserAgent*`(glob)도 있다. 이 저장소는 pkg 기록 접두사로 `com.r∗∗n.to∗∗∗en.n∗k∗y`도 찾는다(옛 버전으로 보이나 출처 없음). — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift); [v0.2 릴리스 노트](https://github.com/bambari0410/hoax-eliminator-for-mac/releases/tag/v0.2)
  - GuraKilla도 같은 현상을 기록했다. 작성자의 맥에서 `/Library`의 스테이징 사본(T∗K_Daemon*, *.pkg, *.kext)은 이미 정리돼 있었다고 한다. 즉 설치 직후에는 남아 있다가 나중에 정리되는 경우도 있다. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- 2018년 MacSAFER 목록의 제거 앱 경로: `/Applications/To∗∗∗En n∗K∗y/TKUn∗∗∗ta∗l.app/Contents/MacOS/TKUn∗∗∗ta∗l`, To∗∗∗EnEx `/Applications/Cro∗∗∗X/to∗∗∗enex/UnInstallCro∗∗∗X.app/Contents/MacOS/UnInstallCro∗∗∗X`. — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- Rosetta 호환성 사이트는 `TKP∗∗f`의 번들 ID를 `com.r∗∗nsecure.n∗k∗y`로 적는다. GuraKilla VM 관찰(`com.r∗∗nsecure.TKP∗∗f`)과 **다르다**. 버전 차이이거나 사이트의 오류일 수 있다. — [rosettacheck TKP∗∗f](https://rosettacheck.com/apps/r7meqmmk)
- banksec README 예시 출력에 "To∗∗∗En n∗K∗y 켜짐 (2/3)"이 있다. launchd 작업이 3개라는 점과 맞는다. 또 To∗∗∗En과 Cro∗∗∗X가 함께 설치한 브라우저 연결 파일은 To∗∗∗En만 지울 때 남긴다고 설명한다. — [banksec README](https://github.com/vedihi326/banksec)

**상충 정보**
- 익스트림매뉴얼(2026-04-15)은 To∗∗∗En n∗K∗y의 경로를 `/Applications/r∗∗nk/`로 적었다. — [익스트림매뉴얼](https://extrememanual.net/59812). 하지만 `/Applications/r∗∗nk`는 **라∗∗즈(R∗∗NWIZ)의 R∗∗N K**(대용량 파일 전송) 제품이다: MacSAFER는 "R∗∗nK: `/Applications/r∗∗nk/uninstall.app/Contents/MacOS/uninstall.sh`"로 적었다 — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json). HoaxEliminator도 R∗∗NWIZ 제품으로 분류하고 `/Applications/r∗∗nk`, 루트 인증서 `R∗∗N K CA`를 연결한다 — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift). GuraKilla의 레지스트리도 같다 — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift). **r∗∗nk를 n∗K∗y 흔적으로 묶으면 안 된다.**

### Inferences
- 제거 목록 후보(정확한 경로, b 근거): `/Applications/To∗∗∗En n∗K∗y`, `/Library/Application Support/r∗∗nsecure/To∗∗∗En n∗K∗y`, 위 plist 3개, `/Library/Internet Plug-Ins/npr∗∗nto∗∗∗enex.plugin`, pkg 기록 `com.r∗∗nsecure.pkg.n∗k∗y`. `/Library/Application Support/r∗∗nsecure`(상위 폴더)는 다른 라∗시∗어 제품(KSC∗∗∗∗elay `nx∗∗∗ele∗scert` 등)과 함께 쓸 수 있으므로 통째로 지우지 않는다(c).
- `T∗∗HD.kext`는 서명 팀이 앱과 다르다. 그래서 "팀 ID 9TKT2BJHQF인 것만 지운다" 같은 규칙으로는 잡히지 않는다. kext 삭제는 root 권한과 재시동이 필요하다. 로드된 상태라면 위험하므로 제작사 제거 프로그램에 맡기거나 "보고만" 하는 편이 안전하다(c, GuraKilla도 이 방식을 택함).
- Cro∗∗∗X Service는 C∗o∗s∗eb EX(기존 목록에 있음)도 의존한다. 그래서 To∗∗∗En n∗K∗y를 지울 때 Cro∗∗∗X까지 자동으로 지우면 C∗o∗s∗eb EX가 깨질 수 있다. C∗o∗s∗eb EX가 없을 때만 Cro∗∗∗X를 지우는 의존성 규칙이 필요하다(c).
- `~/Library/LaunchAgents/kr.co.i∗il∗∗e.cro∗∗∗x-service.plist`는 사용자 홈 폴더에 있다. 그래서 여러 계정이 있는 맥에서는 계정마다 확인해야 한다(c).

### Gaps
- `T∗∗l∗Cl∗an∗r.app`이 지우는 파일 목록은 공개되지 않았다.
- `TKU∗∗D.kext`는 실제 설치에서 관찰된 기록을 찾지 못했다. 문자열과 레지스트리 수준의 근거만 있다.
- `i∗iL∗∗E Cro∗∗∗X RootCA2`의 SHA-1이 없다(SHA-256만 공개). SHA-1 매칭을 쓰려면 실제 설치에서 추출해야 한다.
- `~/Library/Preferences/com.r∗∗n.to∗∗∗en.*` 같은 사용자 환경설정 파일의 정확한 이름은 확인하지 못했다(glob만 있음).
- SIP가 켜진 맥에서 kext 복사와 승인이 어떻게 되는지는 VM 기록(SIP 꺼짐)만으로 확정할 수 없다.

---

## 2. To∗∗∗En nx∗ir∗∗∗ll, To∗∗∗En n∗∗eb, 구형 To∗∗∗En Key (라∗시∗어)

### Takeaway
nx∗ir∗∗∗ll과 n∗∗eb의 맥판은 존재하는 것으로 보인다. 다만 근거는 제3자 도구 1~2개뿐이고, 제작사 FAQ 사이트에는 해당 페이지가 없다(404). 구형 To∗∗∗En Key(nx 이전)는 제작사 FAQ에 터미널 삭제 방법이 있다.

### Cited Findings
- **nx∗ir∗∗∗ll**: 2018~2019년 MacSAFER는 제작사 제거 수단으로 `/Applications/r∗∗nsecure/To∗∗∗Ennx∗ir∗∗∗ll/T∗∗W_Uninstaller.pkg`(pkg 형태의 제거 프로그램, `open`으로 실행)를 적었다. — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json) (b, 오래됨)
- **nx∗ir∗∗∗ll**: HoaxEliminator(2026-10) 기록은 다음과 같다. 경로 `/Applications/r∗∗nsecure/To∗∗∗Ennx∗ir∗∗∗ll`, `/Library/Extensions/T∗∗WNet.kext`. launchd plist 이름 glob `com.o∗xk∗∗∗el.T∗∗WNet*`. pkg 기록 접두사 `com.mygreatcompany.pkg.T∗∗WInstaller`(템플릿 이름 그대로). 사용처는 홈∗스이며, Cro∗∗∗X 공용 모듈을 함께 설치한다고 한다. — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift); [README](https://github.com/bambari0410/hoax-eliminator-for-mac) (b)
- `T∗∗WNet`, `com.o∗xk∗∗∗el.T∗∗WNet` 문자열은 웹 검색으로 다른 출처를 찾지 못했다(단일 출처).
- **n∗∗eb**(화면 캡처 방지): HoaxEliminator 기록은 다음과 같다. 경로 `/Applications/r∗∗nsecure/To∗∗∗Enn∗∗eb`, `~/Library/Preferences/com.r∗∗nsecure.To∗∗∗EN*`. launchd glob `com.r∗∗n.To∗∗∗EN_T∗∗eb*`. pkg 기록 `com.r∗∗nsecure.To∗∗∗EN-T∗∗eb`. 사용처는 국민건∗보험, 이파∗이다. `com.r∗∗n.to∗∗∗en*`처럼 넓은 glob을 쓰면 n∗∗eb의 `com.r∗∗n.To∗∗∗EN_T∗∗eb_Agent`까지 잡히니 주의하라는 주석도 있다. — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift) (b)
- 라∗시∗어 FAQ 사이트의 `nx∗ir∗∗∗ll/`, `n∗∗eb/` 경로는 모두 404였다(2026-12-07 확인). 제작사 문서를 찾지 못했다.
- **구형 To∗∗∗En Key**(맥용 키보드 보안, NPAPI): 제작사 FAQ는 터미널에서 `/Library/Internet Plug-Ins/`로 이동해 `k∗y∗roPlugIn.plugin`을 `rm -rf`로 지우라고 안내한다. 날짜 표기는 없다. — [라∗시∗어 FAQ: To∗∗∗En key 맥용 삭제](http://faq.to∗∗∗en.co.kr/page/mac_era.htm) (a, 오래됨)

### Inferences
- nx∗ir∗∗∗ll은 kext(`T∗∗WNet.kext`) 기반으로 보인다. 지금 macOS에서 동작하는지는 확인할 수 없다(c).
- `/Applications/r∗∗nsecure`는 nx∗ir∗∗∗ll과 n∗∗eb이 함께 쓰는 상위 폴더로 보인다. 하위 폴더만 지우고 상위는 비었을 때만 지워야 한다(c).
- `com.mygreatcompany.*`, `com.o∗xk∗∗∗el.*` 같은 템플릿 식별자는 다른 회사 제품과 겹칠 수 있다. 접두사 매칭은 피하고 정확한 이름으로만 매칭해야 한다(c).

### Gaps
- nx∗ir∗∗∗ll, n∗∗eb의 launchd plist 정확한 파일명, 프로세스 이름, 번들 ID, 인증서 추가 여부, 제작사 제거 프로그램이 지우는 항목: 모두 미확인. 실제 설치 관찰이 필요하다.
- 맥용 설치 파일 URL을 찾지 못했다.

---

## 3. nP∗o∗e∗t Online Security (잉∗인터넷) — 그리고 N∗ti∗∗n, S∗∗u∗og, Ke∗∗∗ypt

### Takeaway
n∗S 맥판은 `/Applications/nP∗o∗e∗t/nP∗o∗e∗t Online Security V1` 아래에 설치된다. 제작사 공식 제거 앱은 그 안의 `N∗S/n∗su∗∗∗st.app`이다. 루트 인증서 `I∗∗A Internet Co., Ltd. G3`(예전 G2)를 로그인 또는 시스템 키체인에 추가한다(제작사 FAQ가 확인). 제3자 기록에 따르면 root 데몬 `com.np∗o∗e∗t.n∗s∗∗t∗∗mn`, 네트워크 **시스템 확장** `com.np∗o∗e∗t.no∗∗w`, kext 패키지가 있고 pkg 기록은 **32개**(`com.np∗o∗e∗t.np∗o∗e∗tOnlineSecurityV1.*`)다. 블로그에서 흔히 권하는 `sudo rm -rf /Applications/nP∗o∗e∗t`는 시스템 확장, 데몬, 인증서, pkg 기록을 모두 남긴다.

### Cited Findings

**제작사 공식 (a)** — 잉∗인터넷 nP∗o∗e∗t 기술지원센터
- 맥 설치 파일: `https://update.np∗o∗e∗t.net/cs/n∗s/setup/mac/nP∗o∗e∗tOnlineSecurityV1.dmg`. 설치 순서는 dmg의 `nP∗o∗e∗tOnlineSecurityV1.pkg` 실행 → "계속" → 완료다. FAQ 본문의 dmg 이름은 "nP∗o∗e∗tOnlineSecurityV1.0.dmg"다. — [cs.np∗o∗e∗t.com](https://cs.np∗o∗e∗t.com/); [FAQ (MAC) 설치 방법](https://cs.np∗o∗e∗t.com/faq/1_3_3.html)
- 맥 제거 방법: 이동 → 응용프로그램 → "[nP∗o∗e∗t 폴더] - [nP∗o∗e∗t Online Security V1] - [N∗S] - n∗su∗∗∗st" 실행 → 확인 → "보조프로그램을 설치하려고 합니다" 메시지에서 맥 암호 입력 → 제거 완료. — [FAQ (MAC) 삭제 방법](https://cs.np∗o∗e∗t.com/faq/1_3_4.html)
- 루트 인증서: 설치 반복 문제는 "온라인 시큐리티 루트 인증서의 신뢰 설정"을 확인하라고 안내한다. 키체인 접근에서 "[로그인] 또는 [시스템]을 선택한 후, **I∗∗A Internet Co., Ltd. G3** 항목"을 [항상 신뢰]로 바꾸라는 내용이다. — [FAQ [MAC] 다시 설치하도록 나옵니다](https://cs.np∗o∗e∗t.com/faq/1_2_7.html)
- Rosetta 2 설치 FAQ가 따로 있다(인텔 전용). — [cs.np∗o∗e∗t.com](https://cs.np∗o∗e∗t.com/)
- 제품 페이지는 "Keyboard Security for macOS"(조달 식별번호 23003831)와 지원 OS "OS X / Ubuntu / Fedora"를 적고 있다. 방화벽 기능이 맥에서 동작하는지는 적혀 있지 않다. — [I∗∗A nP∗o∗e∗t Online Security](https://i∗∗a.co.kr/en/products/np∗o∗e∗t/online-security)

**제3자 관찰 (b)** — GuraKilla (설치본 관찰, 2026-11-08. 설치 파일 URL은 확인하지 못했고 VM 시험도 하지 않음)
- launchd: `system/com.np∗o∗e∗t.n∗s∗∗t∗∗mn`(system 데몬, RunAtLoad). 관찰 시점에는 실행 중이 아니었다. — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md); [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- 번들 ID: `com.np∗o∗e∗t.no∗∗∗in`, `com.np∗o∗e∗t.n∗sui∗∗t`. `no∗∗∗in.app` 1.0, 최소 macOS 10.15, x86_64 전용. 팀 ID `R2PBZJ465V`. — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift); [products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json)
- pkg 기록: `com.np∗o∗e∗t.np∗o∗e∗tOnlineSecurityV1.*` 32개(2026-08-12 설치). 테스트 코드에 예시로 `com.np∗o∗e∗t.np∗o∗e∗tOnlineSecurityV1.kernel.pkg`가 있다. — [products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json); [EngineTests.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKillaTests/EngineTests.swift)
- 시스템 확장: `com.np∗o∗e∗t.no∗∗w`(팀 R2PBZJ465V, 버전 1.0/1, 이름 `no∗∗w`, 상태 예 `[activated waiting for user]`). 네트워크 시스템 확장이며, kext 패키지도 설치한다. "제작사 앱만 비활성화할 수 있다." — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift); [ProductRegressionTests.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKillaTests/ProductRegressionTests.swift); [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- 인증서: subject `CN=I∗∗A Internet Co.\, Ltd. G3,OU=I∗∗A Internet Co.\, Ltd. - For Authorized use only,O=I∗∗A Internet Co.\, Ltd.,C=KR`(**사용자 도메인 신뢰**)와 로그인 키체인의 `PF∗ V2`. 고정 인증서인지 맥마다 생성되는지는 적혀 있지 않다. — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift); [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- 제작사 n∗su∗∗∗st는 컴파일된 프로그램이다. **인증서를 이름으로**(`security delete-certificate -c`) 시스템과 로그인 키체인에서 지운다. kext와 시스템 확장 처리 코드가 들어 있다. pkg 기록은 지우지 않는다. `com.np∗o∗e∗t.no∗∗w`에 주는 효과는 미검증이다. — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)

**인증서 이름의 버전 차이 (b)**
- 2025-04-03 블로그(농∗카드, 이∗∗스 결제창)는 로그인 키체인의 "I∗∗A Internet Co., Ltd. G2"를 신뢰로 바꾸라고 했다. — [choasin.net](https://choasin.net/2025/04/03/%EB%A7%A5%EB%B6%81-%EC%98%A8%EB%9D%BC%EC%9D%B8-%EC%B9%B4%EB%93%9C%EB%86%8D%ED%98%91%EA%B2%B0%EC%A0%9C%EC%8B%9C-%ED%82%A4%EB%B3%B4%EB%93%9C%EB%B3%B4%EC%95%88-%ED%94%84%EB%A1%9C%EA%B7%B8%EB%9E%A8/)
- 삼∗ 협력사 n∗S 오류 가이드는 "I∗∗A Internet Co., Ltd. G2"와 "PF∗" 인증서를 항상 신뢰로 바꾸라고 한다. — [삼∗ 협력사 PC 인증(n∗S) 가이드](https://cpc.sec.s∗∗su∗g.net/guidePcAuthorityKO.jsp)
- 2026-04 블로그는 "I∗∗A Internet Co., Ltd. G3"(농∗카드 등 nP∗o∗e∗t 계열)라고 적었다. — [익스트림매뉴얼](https://extrememanual.net/59812)
- 즉 G2와 G3가 버전에 따라 모두 존재한다. 현재 제작사 FAQ 기준은 G3다.

**프로세스와 사용자 보고 (b)**
- 프로세스 `n∗s∗∗t∗∗mn`이 CPU를 99.8%까지 사용했다는 보고가 있다(M1 맥북 에어, 2021-05-12). 해결 방법은 `n∗su∗∗∗st.app` 실행이었다. — [dobiho](https://dobiho.com/50126/)
- 블로그 여러 곳이 `cd /Applications; sudo rm -rf nP∗o∗e∗t`를 권한다(2021-07-25, 2022-11-07, 2023-04-19). 2021년 글은 n∗su∗∗∗st가 동작하지 않았다고 한다. 2023년 글은 '백그라운드 항목' 알림(I∗∗A Internet Co., Ltd)이 남는 문제를 `sfltool resetbtm`으로 정리했다. — [velog maliethy](https://velog.io/@maliethy/mac-nP∗o∗e∗t-terminal%EC%97%90%EC%84%9C-%EC%82%AD%EC%A0%9C%ED%95%98%EA%B8%B0); [velog songoori](https://velog.io/@songoori/Mac-Mac%EC%97%90%EC%84%9C-nP∗o∗e∗t-%EC%99%84%EC%A0%84-%EC%82%AD%EC%A0%9C%ED%95%98%EB%8A%94%EB%B2%95); [JuneTein](https://www.junetein.com/blog/%EB%A7%A5%EB%B6%81-%EB%B0%B1%EA%B7%B8%EB%9D%BC%EC%9A%B4%EB%93%9C-%ED%95%AD%EB%AA%A9%EC%9D%B4-%EC%B6%94%EA%B0%80%EB%90%A8-nP∗o∗e∗t-%EC%82%AD%EC%A0%9C)
- 2018년 MacSAFER: `nP∗o∗e∗t Online Security V1` 제거 앱 `/Applications/nP∗o∗e∗t/nP∗o∗e∗t Online Security V1/N∗S/n∗su∗∗∗st.app/Contents/MacOS/n∗su∗∗∗st`; `nP∗o∗e∗t N∗ti∗∗n` 제거 앱 `/Applications/nP∗o∗e∗t N∗ti∗∗n/n∗ti∗∗n Uninstaller.app/Contents/MacOS/n∗ti∗∗n Uninstaller`. — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- HoaxEliminator(glob 포함): `/Applications/nP∗o∗e∗t`, `/Library/Application Support/nP∗o∗e∗t`, `/Library/Application Support/I∗∗A*`, `/Library/PrivilegedHelperTools/com.np∗o∗e∗t.*`, `/tmp/nP∗o∗e∗t`, `~/Library/Caches/com.np∗o∗e∗t.*`, `~/Library/Caches/*.com.np∗o∗e∗t.*`, `~/Library/Preferences/com.np∗o∗e∗t.*`, `~/Library/Preferences/com.i∗∗a.*`. 구형 NPAPI 플러그인은 `/Library/Internet Plug-Ins/no∗s∗t60.plugin`, `/Library/Internet Plug-Ins/nP∗o∗e∗tNetizenNPI.bundle`. launchd glob은 `com.np∗o∗e∗t.*`, `com.i∗∗a.*`. — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
  - GuraKilla는 반대로 `/Library/PrivilegedHelperTools`에서 이 회사들의 파일을 "없음"으로 관찰했다. — [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- 캐시 `~/Library/Caches/com.np∗o∗e∗t.n∗su∗∗∗st`, `~/Library/Caches/43f89861.com.np∗o∗e∗t.n∗su∗∗∗st`: 앱 정보 집계 사이트에 나온 값이다(신뢰도 낮음). — [iboostup](https://www.iboostup.com/how-to-uninstall/com.np∗o∗e∗t.n∗su∗∗∗st)
- **N∗ti∗∗n(구형 개인방화벽)**: 2015년 글은 V∗∗ap∗rt, N∗ti∗∗n 제거 앱을 실행한 뒤 `/Library/Internet Plug-Ins`, `~/Library/Internet Plug-Ins`에서 `nP∗o∗e∗tNetizenNPI.plugin`이 지워졌는지 확인하라고 한다. 이름이 HoaxEliminator의 `.bundle`과 다르다. — [ssumer](https://ssumer.com/qa-%EA%B8%B0%EC%97%85%EC%9D%80%ED%96%89-%EB%A7%A5-%EC%82%AC%ED%8C%8C%EB%A6%AC-%EB%98%90%EB%9D%BC%EC%9D%B4-%ED%94%8C%EB%9F%AC%EA%B7%B8%EC%9D%B8-%EC%82%AD%EC%A0%9C-%EB%B0%A9%EB%B2%95/); 2015년 다른 글은 `/Applications`의 "nP∗o∗e∗t N∗ti∗∗n" 폴더를 언급한다 — [forteleaf](https://forteleaf.blogspot.com/2015/06/n∗s∗∗t∗∗mn.html)
- **nP∗o∗e∗t S∗∗u∗og(E∗∗S, 이상거래 탐지용 단말 로그)**: HoaxEliminator 기록은 `/Applications/nP∗o∗e∗t SLM`, `/Library/Internet Plug-Ins/npe∗∗s∗lu∗∗n.plugin`, `~/INC∗∗n∗e∗∗et`, pkg 기록 `com.np∗o∗e∗t.np∗o∗e∗tEfds`다. 사용처는 국∗은행, 신∗이다. — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift) (b, 단일 출처)
- **nP∗o∗e∗t Ke∗∗∗ypt**: 제작사 지원센터의 Ke∗∗∗ypt V5.0/V6.5 제거 도구는 Windows용이다. 맥판은 찾지 못했다. — [cs.np∗o∗e∗t.com](https://cs.np∗o∗e∗t.com/)

### Inferences
- 데몬 plist 경로는 레이블이 system 도메인이므로 `/Library/LaunchDaemons/com.np∗o∗e∗t.n∗s∗∗t∗∗mn.plist`일 가능성이 높다. 하지만 **공개된 경로는 없다(c)**. 구라청소기에 넣으려면 실제 설치로 확인해야 한다.
- 시스템 확장 `com.np∗o∗e∗t.no∗∗w`는 앱 폴더를 `rm -rf`로 지워도 활성 상태가 정리되지 않을 수 있다. 그래서 n∗su∗∗∗st를 먼저 실행하도록 안내하고, 남은 시스템 확장은 "보고만" 하는 편이 안전하다(c).
- `/Applications/nP∗o∗e∗t`(상위)에는 다른 I∗∗A 제품이 들어갈 수 있다. 블로그의 `rm -rf /Applications/nP∗o∗e∗t` 대신 `/Applications/nP∗o∗e∗t/nP∗o∗e∗t Online Security V1`만 지우고, 상위 폴더는 비었을 때만 지워야 한다(c, GuraKilla도 하위 경로만 등록).
- 인증서 매칭: 안전 규칙 5번(SHA-1 또는 DN 전체 일치 + 자체 서명)에 맞추려면 G3의 SHA-1이나 정확한 DN이 필요하다. DN은 GuraKilla 값이 있지만, 자체 서명 여부와 SHA-1은 확인하지 못했다. "I∗∗A Internet"이라는 이름만 보고 지우면 안 된다(c).
- 32개 pkg 기록은 접두사 `com.np∗o∗e∗t.np∗o∗e∗tOnlineSecurityV1.`로 묶여 있다. 정확한 ID 목록은 공개되지 않았으므로, `pkgutil --pkgs` 결과를 이 접두사로 거르는 방식이 필요하다(안전 규칙 2번과의 관계는 설계 판단이 필요함)(c).

### Gaps
- launchd plist 파일 경로, 32개 pkg ID 전체, kext 이름과 경로, `PF∗ V2` 인증서의 정체(DN, SHA-1), G3 인증서 SHA-1과 자체 서명 여부: 공개 자료에 없음.
- n∗su∗∗∗st가 실제로 지우는 파일 목록.
- 최신 설치 파일(dmg)이 은행마다 같은지 여부.

---

## 4. V∗∗ap∗rt (위∗∗라, 통합 설치 관리)

### Takeaway
V∗∗ap∗rt G3 맥판은 pkg 기록 `com.w∗z∗∗ra.vp∗0ha∗∗l∗r` 하나로 `/Applications/V∗∗ap∗rt`에 설치된다. 사용자 LaunchAgent `com.w∗z∗∗ra.v∗∗ap∗rt`(KeepAlive)는 `/Library/LaunchAgents`에 **앱 번들 안 plist를 가리키는 심볼릭 링크**로 만들어진다. 설치할 때마다 **새 루트 CA `V∗∗AP∗RT-CA`를 맥에서 생성**하고, 그 CA가 서명한 `127.0.0.1` 인증서와 함께 시스템 키체인에 신뢰로 추가한다. 제작사 제거 앱은 plist만 지우고 앱 폴더, pkg 기록, 인증서를 남긴다(VM 확인).

### Cited Findings
- **배포 은행 문서 (a)**: 부∗은행 V∗∗ap∗rt 안내 PDF(날짜 없음)는 맥에서 "v∗∗ap∗rt-2.pkg를 클릭 후 설치파일을 실행"하라고 한다. 삭제는 "[Finder] 선택 [응용프로그램] … V∗∗aP∗rt를 선택 … Uninstaller.app 을 클릭" → 확인 → 관리자 계정과 암호 승인 순서다. — [부∗은행 V∗∗aP∗rt 프로그램 안내 PDF](https://www.b∗s∗nb∗∗k.co.kr/vupload/csc/w∗z∗∗ra_V∗∗aP∗rt_%ED%94%84%EB%A1%9C%EA%B7%B8%EB%9E%A8%EC%95%88%EB%82%B4.pdf)
- **배포 URL (b)**: K∗ `download.k∗∗tar.com/security/w∗z∗∗ra/v∗∗ap∗rt/g3/v∗∗ap∗rt-g3.pkg`, 하∗ `keb∗∗∗a.com/w∗z∗∗ra/v∗∗ap∗rt/down/v∗∗ap∗rt-g3.pkg`(K∗와 바이트 단위로 같음), 신∗ `bizbank.s∗∗nh∗n.com/sw/w∗z∗∗ra/v∗∗ap∗rt/down/v∗∗ap∗rt-g3.pkg`(다른 빌드. 제거 앱 이름이 `V∗∗ap∗rtUninstaller.app`). 버전은 3,8,6,6(K∗ v∗∗ap∗rt20.js), 바이너리는 x86_64 전용, 팀 `C86MGS2A3T`. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md); [products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json)
- **VM 설치 관찰 (b)**, 2026-11-08:
  - pkg 기록 `com.w∗z∗∗ra.vp∗0ha∗∗l∗r`(location `Applications/V∗∗ap∗rt`). — [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run1/w∗z∗∗ra-v∗∗ap∗rt/1-installed.json)
  - 번들: `/Applications/V∗∗ap∗rt/v∗∗ap∗rt.app` = `com.w∗z∗∗ra.vp∗0ha∗∗l∗r` 3,8,6,6; `/Applications/V∗∗ap∗rt/Uninstaller.app` = `com.w∗z∗∗ra.uninstaller.Uninstaller` 1.0.
  - launchd: `/Library/LaunchAgents/com.w∗z∗∗ra.v∗∗ap∗rt.plist` → **심볼릭 링크**, 대상은 `/Applications/V∗∗ap∗rt/v∗∗ap∗rt.app/Contents/Resources/com.w∗z∗∗ra.v∗∗ap∗rt.plist`. 레이블 `com.w∗z∗∗ra.v∗∗ap∗rt`, gui 도메인, KeepAlive, 실행 파일 `/Applications/V∗∗ap∗rt/v∗∗ap∗rt.app/Contents/MacOS/v∗∗ap∗rt`. 프로세스 이름은 `v∗∗ap∗rt`(사용자 권한)다.
  - 인증서 (System.keychain, admin 도메인 신뢰): `CN=V∗∗AP∗RT-CA,O=W∗Z∗∗RA,C=KR`(자체 서명 CA, notBefore가 설치 시각과 같고 유효기간 20년)와 `CN=127.0.0.1,O=W∗Z∗∗RA,C=KR`(V∗∗AP∗RT-CA가 발급, CA 아님). SHA-256 값은 설치마다 다르다(예: V∗∗AP∗RT-CA `D4:29:22:93:…:D7:EB`).
  - 설치 전후 비교: [diff-install.md](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run1/w∗z∗∗ra-v∗∗ap∗rt/diff-install.md); 제거 계획: [plan.txt](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run1/w∗z∗∗ra-v∗∗ap∗rt/plan.txt)
- **설치 스크립트 (b)**: preinstall은 `/Library/Launch*/com.w∗z∗∗ra.v∗∗ap∗rt.plist`를 지운다. postinstall은 plist를 `/Library/LaunchAgents`에 심볼릭 링크로 만들고 `launchctl load`한 뒤, `security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain`로 V∗∗AP∗RT-CA를, `-r trustAsRoot`로 127.0.0.1 인증서를 신뢰로 추가한다. Firefox NSS DB에도 `certutil`로 넣는다. 재설치할 때마다 V∗∗AP∗RT-CA가 하나씩 더 쌓이고(작성자 맥에서 2개 관찰), 이전 것은 지워지지 않는다. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md); [cleanup-verification.md](https://github.com/hjun1052/gurakilla/blob/main/research/cleanup-verification.md)
- **제작사 제거 앱 (b, VM에서 스크립트 명령 실행)**: 앱과 셸 스크립트(`v∗∗ap∗rt.sh`) 구성이다. plist를 unload하고 지우는 것이 전부다. `/Applications/V∗∗ap∗rt`, V∗∗AP∗RT-CA, 127.0.0.1 인증서, pkg 기록은 남는다. 스크립트에는 잘못된 경로(`/Applications/Del∗∗∗o/v∗∗ap∗rt.app/...`)가 들어 있다. VM 로그에 `chmod: /Applications/Del∗∗∗o/v∗∗ap∗rt.app/Contents/Resources/com.w∗z∗∗ra.v∗∗ap∗rt.plist: No such file or directory`가 찍혔다. 같은 제거 앱(같은 스크립트)이 Del∗∗∗o에도 들어 있다. 위∗∗라 제거 스크립트에는 `k∗ys∗a∗pnxbiz.sh`(K∗yS∗a∗p NX Biz: `/Applications/k∗ys∗a∗pnxbiz`, 레이블 `com.w∗z∗∗ra.k∗ys∗a∗pbiz`)도 들어 있다. — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md); [vendor.log](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/vendor/vendor-w∗z∗∗ra-v∗∗ap∗rt/vendor.log); [diff-after-vendor.md](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/vendor/vendor-w∗z∗∗ra-v∗∗ap∗rt/diff-after-vendor.md); [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift)
- **동작 (b)**: 일반 종료(SIGTERM)해도 launchd가 5초 안에 다시 띄운다. 멈추려면 자동 실행을 꺼야 한다. — [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- **추가 경로 (b, VM 비교에는 나오지 않음)**: GuraKilla와 HoaxEliminator 모두 `/Library/Application Support/w∗z∗∗ra/v∗∗ap∗rt`를 설치 경로로 등록했다. GuraKilla의 "완전 제거 후 상태" 목록에도 있다. — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift); [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift); [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- **구형 NPAPI (b, 2015~2018)**: 2018-03 EtreCheck 보고에 `/Library/LaunchAgents/com.w∗z∗∗ra.v∗∗ap∗rt.plist`(서명 없음, 실행 중), 실행 파일 `/Applications/V∗∗ap∗rt/v∗∗ap∗rt.app/Contents/MacOS/v∗∗ap∗rt`, 인터넷 플러그인 "V∗∗ap∗rt"가 나온다. 같은 보고에 Del∗∗∗o(`com.w∗z∗∗ra.del∗∗∗o.plist`)와 `com.i∗∗∗re∗en.n∗∗daemon.plist`도 있다. — [MacRumors 스레드](https://forums.macrumors.com/threads/finder-minimizing-glitch-frequent-freezing.2109008/); `/Library/Internet Plug-Ins/V∗∗ap∗rt.plugin` — [ssumer 2015](https://ssumer.com/qa-%EA%B8%B0%EC%97%85%EC%9D%80%ED%96%89-%EB%A7%A5-%EC%82%AC%ED%8C%8C%EB%A6%AC-%EB%98%90%EB%9D%BC%EC%9D%B4-%ED%94%8C%EB%9F%AC%EA%B7%B8%EC%9D%B8-%EC%82%AD%EC%A0%9C-%EB%B0%A9%EB%B2%95/); [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- 앱 정보 집계 사이트는 번들 ID를 `com.w∗z∗∗ra.vp∗0ha∗∗l∗r`로 적는다. — [iboostup](https://www.iboostup.com/app/com.w∗z∗∗ra.vp∗0ha∗∗l∗r)

### Inferences
- V∗∗AP∗RT-CA는 **맥마다(설치마다) 생성되는 인증서**다. 따라서 안전 규칙 5번의 "subject DN 전체 일치(`CN=V∗∗AP∗RT-CA,O=W∗Z∗∗RA,C=KR`) + 자체 서명" 매칭이 맞다. 여러 개 있을 수 있으므로 모두 찾아야 한다(c).
- `127.0.0.1` 인증서는 자체 서명이 아니다(V∗∗AP∗RT-CA가 발급). 그래서 지금 규칙 5번으로는 매칭되지 않는다. "issuer DN이 V∗∗AP∗RT-CA이고 subject DN이 `CN=127.0.0.1,O=W∗Z∗∗RA,C=KR`" 같은 별도 규칙이 필요한지 설계 판단이 필요하다(c). DEL∗∗∗O-CA에도 같은 구조의 127.0.0.1 인증서가 있으므로 subject만으로 매칭하면 둘이 섞인다(c).
- LaunchAgents plist가 심볼릭 링크이므로, 앱 폴더를 먼저 지우면 깨진 링크가 남는다. 삭제 코드는 링크 자체를 지워야 하고(따라가지 않음), 경로 존재 확인에 `fileExists`처럼 링크를 따라가는 API를 쓰면 탐지가 빠질 수 있다(c).
- Firefox NSS DB에 넣은 인증서는 프로필별 파일 안에 있다. 경로 기반 삭제로는 정리할 수 없다(c).

### Gaps
- V∗∗AP∗RT-CA 생성 방식의 세부(키 길이, 유효기간 20년 외의 속성)와 Firefox NSS에 넣는 정확한 위치.
- `/Library/Application Support/w∗z∗∗ra/v∗∗ap∗rt`가 언제 생기는지(VM 설치 직후 비교에는 없음).
- V∗∗ap∗rt가 내려받아 설치하는 다른 제품 목록은 서버가 실행 중에 정한다. 그래서 어떤 제품이 깔리는지는 은행마다 다르다. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)

---

## 5. 기타 키보드 보안과 단말정보·FDS 에이전트

### Takeaway
K-∗e∗en∗e(킹∗정보통신), Sec∗re K∗∗S∗r∗∗e(소∗트∗프), IN∗S∗∗E K∗y∗ro(이니∗), nP∗o∗e∗t Ke∗∗∗ypt는 **맥판이 있다는 근거를 찾지 못했다**(소∗트∗프는 공식적으로 맥 미지원). K∗B의 Xec∗∗eKeypad는 맥 pkg URL이 오류 페이지를 돌려준다. IPin∗∗∗e 외 단말정보·FDS 에이전트 중 맥 설치 흔적이 보고된 것은 nP∗o∗e∗t S∗∗u∗og(E∗∗S) 하나다(단일 출처).

### Cited Findings
- **K-∗e∗en∗e**: 킹∗정보통신 기술지원 페이지는 Windows용 `KOS_Setup.exe` 수동 설치만 안내한다. — [K-∗e∗en∗e 기술지원](https://w4.ki∗∗s.co.kr/k/kr/index.html). 은행 설치 페이지(O∗B저축은행)도 K-∗e∗en∗e R6, N∗ti∗∗n v5.5(`nP∗o∗e∗t_N∗ti∗∗n55_Setup.exe`), IPin∗∗∗e만 있고 맥용 파일은 없다. — [O∗B 보안프로그램 설치 안내](https://ibs.o∗b.co.kr/bank/module/ki∗∗s/defense_install.html)
- **S∗∗tC∗mp Sec∗re K∗∗S∗r∗∗e**: 공식 제품 사양은 지원 OS를 Windows 2000/XP/Vista/7로 적고, '지원되지 않는 사용자 환경'에 맥북을 넣었다(Bootcamp Windows 7만 4.0.31.86부터 지원). — [S∗c∗∗eK∗yStr∗∗e 제품 사양](https://scsk.s∗∗tc∗mp.co.kr/main/productSpec.do)
- **IN∗S∗∗E K∗y∗ro**: 맥판 자료를 찾지 못했다. 참고로 `k∗y∗roPlugIn.plugin`은 라∗시∗어 FAQ에 "To∗∗∗En key 맥용 키보드 보안"으로 나온다(2절). 이름 때문에 IN∗S∗∗E K∗y∗ro로 오인하지 말 것. — [라∗시∗어 FAQ mac_era](http://faq.to∗∗∗en.co.kr/page/mac_era.htm)
- **Xec∗∗eKeypad (K∗B 산∗은행)**: 맥 pkg URL이 오류 페이지를 돌려줘 식별자를 확인하지 못했다(2026-11-08). — [GuraKilla README](https://github.com/hjun1052/gurakilla/blob/main/research/README.md)
- **Ah∗L∗b Online Security(구형 방화벽, 맥)**: 2018년 MacSAFER의 제거 앱 경로는 `/Applications/Ah∗L∗b/ASP/Firewall/Uninstaller.app/Contents/MacOS/ah∗l∗bfwUninstaller`다. — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json). HoaxEliminator(2026)는 `/Applications/Ah∗L∗b/ASP`, `/Library/Internet Plug-Ins/npa∗sm∗r.plugin`, launchd glob `com.ao∗.firewall*`, pkg 기록 `com.ah∗l∗b.firewall`(부∗은행 예전 버전)을 적었다. — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift) (b)
- **nP∗o∗e∗t S∗∗u∗og(E∗∗S)**: 3절 참고(`/Applications/nP∗o∗e∗t SLM`, `npe∗∗s∗lu∗∗n.plugin`, `~/INC∗∗n∗e∗∗et`, `com.np∗o∗e∗t.np∗o∗e∗tEfds`). (b, 단일 출처)
- **IPin∗∗∗e 구형 플러그인(참고)**: `/Library/Internet Plug-Ins/NPI3G∗a∗∗∗er.plugin`(I3G∗a∗∗∗er). — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- **에∗∗핀 e∗e∗s∗fe, SCL 등**: 맥에 설치되는 에이전트라는 자료를 찾지 못했다.

### Inferences
- 안∗ 구형 방화벽은 `/Applications/Ah∗L∗b/ASP` 아래에 있고, 현재 A∗∗x는 `/Applications/Ah∗L∗b/A∗∗x`에 있다. 상위 `/Applications/Ah∗L∗b`은 V3 등 다른 안∗ 제품과 함께 쓰므로 통째로 지우면 안 된다(c. GuraKilla도 "never the parent `/Applications/Ah∗L∗b`"이라고 적음 — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)).

### Gaps
- 킹∗, 소∗트∗프, 이니∗ 키보드 보안의 맥판이 정말 없는지 제작사에 확인하지 못했다(공개 자료로는 "없음").
- nP∗o∗e∗t S∗∗u∗og와 Ah∗L∗b Online Security(맥)의 정확한 launchd 이름과 인증서.

---

## 6. 제작사 제거 프로그램 요약 (무엇을 지우고 무엇을 남기나)

### Takeaway
보고된 맥용 제작사 제거 프로그램 가운데 **pkg 기록(`pkgutil --forget`)까지 지우는 것은 하나도 없다**. 루트 인증서를 지우는 것은 Ah∗L∗b(SHA-1로)과 nP∗o∗e∗t(이름으로)뿐이다. 위∗∗라 제거 앱은 launchd plist만 지운다.

### Cited Findings
| 제품 | 제작사 제거 프로그램 | 근거 | 지우는 것 / 남기는 것 |
|---|---|---|---|
| To∗∗∗En n∗K∗y | `/Applications/To∗∗∗En n∗K∗y/TKUn∗∗∗ta∗l.app` (번들 `com.r∗∗nsecure.TKUn∗∗∗ta∗l`), 강제 제거 `T∗∗l∗Cl∗an∗r.app` | (a) [라∗ FAQ](http://faq.to∗∗∗en.co.kr/n∗K∗y/page/damage_mac.htm) | pkg 기록·Cro∗∗∗X 남김. kext는 `/System/Library/Extensions`에서만 지움 → `/Library/Extensions/T∗∗HD.kext` 남을 가능성 (b) [GuraKilla](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) |
| Cro∗∗∗X Service | `/Applications/Cro∗∗∗X/cro∗∗∗x/UnInstallCro∗∗∗XService.app`, `/Applications/Cro∗∗∗X/to∗∗∗enex/UnInstallCro∗∗∗X.app` | (b) [GuraKilla](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) | `kr.co.r∗∗n.to∗∗∗enex.firefox.json`, `i∗iL∗∗E Cro∗∗∗X RootCA2`, pkg 기록 남김 |
| To∗∗∗En nx∗ir∗∗∗ll | `/Applications/r∗∗nsecure/To∗∗∗Ennx∗ir∗∗∗ll/T∗∗W_Uninstaller.pkg` | (b, 2018) [MacSAFER](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json) | 미확인 |
| nP∗o∗e∗t Online Security | `/Applications/nP∗o∗e∗t/nP∗o∗e∗t Online Security V1/N∗S/n∗su∗∗∗st.app` | (a) [I∗∗A FAQ](https://cs.np∗o∗e∗t.com/faq/1_3_4.html) | 인증서를 이름으로 시스템·로그인 키체인에서 지움, kext·시스템 확장 처리 코드 있음, pkg 기록 남김 (b) [GuraKilla](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) |
| nP∗o∗e∗t N∗ti∗∗n (구형) | `/Applications/nP∗o∗e∗t N∗ti∗∗n/n∗ti∗∗n Uninstaller.app` | (b, 2018) [MacSAFER](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json) | `nP∗o∗e∗tNetizenNPI.plugin` 잔존 여부 확인하라는 2015년 글 (b) [ssumer](https://ssumer.com/qa-%EA%B8%B0%EC%97%85%EC%9D%80%ED%96%89-%EB%A7%A5-%EC%82%AC%ED%8C%8C%EB%A6%AC-%EB%98%90%EB%9D%BC%EC%9D%B4-%ED%94%8C%EB%9F%AC%EA%B7%B8%EC%9D%B8-%EC%82%AD%EC%A0%9C-%EB%B0%A9%EB%B2%95/) |
| V∗∗ap∗rt | `/Applications/V∗∗ap∗rt/Uninstaller.app` (K∗·하∗) 또는 `V∗∗ap∗rtUninstaller.app` (신∗) | (a) [부∗은행 PDF](https://www.b∗s∗nb∗∗k.co.kr/vupload/csc/w∗z∗∗ra_V∗∗aP∗rt_%ED%94%84%EB%A1%9C%EA%B7%B8%EB%9E%A8%EC%95%88%EB%82%B4.pdf); (b) [GuraKilla](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) | plist만 지움. 앱 폴더, V∗∗AP∗RT-CA, 127.0.0.1 인증서, pkg 기록 남김 (VM 확인) |
| Ah∗L∗b Online Security (구형) | `/Applications/Ah∗L∗b/ASP/Firewall/Uninstaller.app` | (b, 2018) [MacSAFER](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json) | 미확인 |
| 구형 To∗∗∗En Key | 제거 앱 없음. `/Library/Internet Plug-Ins/k∗y∗roPlugIn.plugin` 수동 삭제 | (a) [라∗ FAQ](http://faq.to∗∗∗en.co.kr/page/mac_era.htm) | — |

### Inferences
- 거의 모든 제작사 제거 프로그램이 pkg 기록을 남긴다. 그래서 구라청소기가 `pkgutil --pkgs`로 탐지하면, 제작사 제거 후에도 "설치됨"으로 잘못 판정할 수 있다. 탐지는 pkg 기록이 아니라 실제 경로 존재 여부로 하고, pkg 기록은 "흔적"으로 따로 보여 주는 편이 맞다(c, 설계 문서 5.5절의 경로 기반 탐지 방침과 일치).

### Gaps
- TKUn∗∗∗ta∗l, n∗su∗∗∗st는 컴파일된 프로그램이라 실제로 지우는 파일 목록을 공개 자료로 확정할 수 없다(GuraKilla는 문자열만 읽음).

---

## 7. 키체인에 추가되는 루트·로컬 인증서 정리 (이 범위 제품)

### Takeaway
이 범위에서 인증서를 추가하는 제품은 Cro∗∗∗X Service(To∗∗∗En n∗K∗y가 함께 설치), V∗∗ap∗rt, nP∗o∗e∗t다. 각각 **고정**(Cro∗∗∗X RootCA2, 2099년 만료), **맥마다 생성**(V∗∗AP∗RT-CA, 설치마다 새로 생성되고 127.0.0.1 인증서 동반), **확인 안 됨**(I∗∗A G3, PF∗ V2)이다. 공개 자료에 SHA-1은 하나도 없다.

### Cited Findings
| 인증서 (CN) | 설치 제품 | 키체인과 신뢰 | 고정 / 생성 | 식별 정보 | 근거 |
|---|---|---|---|---|---|
| i∗iL∗∗E Cro∗∗∗X RootCA2 | Cro∗∗∗X Service (To∗∗∗En n∗K∗y, C∗o∗s∗eb EX가 설치) | System, admin 신뢰 | 고정 (2018-10-10 ~ 2099-12-31) | DN `CN=i∗iL∗∗E Cro∗∗∗X RootCA2,O=i∗iL∗∗E Co.\, Ltd.,L=Seoul,ST=Some-State,C=KR`; SHA-256 `22:EC:41:46:…:6A:43`; SHA-1 미공개 | (b) [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/1-installed.json) |
| V∗∗AP∗RT-CA | V∗∗ap∗rt | System, admin 신뢰 (+Firefox NSS) | **설치마다 생성** (유효기간 20년) | DN `CN=V∗∗AP∗RT-CA,O=W∗Z∗∗RA,C=KR`, 자체 서명 | (b) [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run1/w∗z∗∗ra-v∗∗ap∗rt/1-installed.json); [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md) |
| 127.0.0.1 | V∗∗ap∗rt | System, admin 신뢰 (trustAsRoot) | 설치마다 생성, V∗∗AP∗RT-CA가 발급 | DN `CN=127.0.0.1,O=W∗Z∗∗RA,C=KR` | (b) 같은 곳 |
| I∗∗A Internet Co., Ltd. G3 (예전 G2) | nP∗o∗e∗t Online Security | 로그인 또는 시스템 (제작사 FAQ). GuraKilla는 사용자 도메인 신뢰로 관찰 | 미확인 | DN `CN=I∗∗A Internet Co.\, Ltd. G3,OU=I∗∗A Internet Co.\, Ltd. - For Authorized use only,O=I∗∗A Internet Co.\, Ltd.,C=KR` | (a) [I∗∗A FAQ](https://cs.np∗o∗e∗t.com/faq/1_2_7.html); (b) [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift) |
| PF∗ (V2) | nP∗o∗e∗t Online Security | 로그인 키체인 | 미확인 | 이름만 | (b) [삼∗ 가이드](https://cpc.sec.s∗∗su∗g.net/guidePcAuthorityKO.jsp); [GuraKilla](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) |

- 참고: 사용자들이 "설치 반복" 해결책으로 이 루트 인증서들을 직접 "항상 신뢰"로 바꾸는 사례가 많다(익스트림매뉴얼은 `H∗n∗om Secure Root Authority`도 언급). 그래서 사용자가 직접 바꾼 신뢰 설정도 남는다. — [익스트림매뉴얼](https://extrememanual.net/59812)
- macOS에서 Admin 도메인 신뢰를 바꾸려면 root라도 GUI 관리자 인증(`com.apple.trust-settings.admin`)이 필요하다. 그래서 "인증서를 먼저 지운 뒤 신뢰 설정을 지우는" 순서가 안전하다고 GuraKilla가 VM에서 확인했다. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md); [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)

### Inferences
- 구라청소기 안전 규칙 5번 기준으로 보면, i∗iL∗∗E Cro∗∗∗X RootCA2는 고정 인증서이므로 실제 설치본에서 SHA-1을 뽑아 고정 지문으로 등록하는 것이 맞다. V∗∗AP∗RT-CA는 "DN 전체 일치 + 자체 서명"으로 매칭하는 것이 맞다(c).

### Gaps
- 모든 인증서의 SHA-1. I∗∗A G3와 PF∗의 자체 서명 여부와 생성 방식.

---

## 8. 이미 목록에 있는 제품(A∗∗x, C∗o∗s∗eb EX, IPin∗∗∗e, An∗S∗∗n)에 대한 보충·상충 정보 (간략)

### Takeaway
이번 조사에서 기존 목록을 보충할 만한 사실 몇 가지가 나왔다. Ah∗L∗b A∗∗x 데몬은 `ps`에 가짜 경로를 보이고 숨김 폴더를 만든다. C∗o∗s∗eb EX 제작사 제거 앱에는 경로 오타가 있다. An∗S∗∗n4PC는 Firefox 설정을 바꾸고, 제거 앱을 postinstall에서 만든다. IPin∗∗∗e는 앱을 열어 스스로 지우는 방식이 공식 안내다.

### Cited Findings
- A∗∗x root 데몬의 plist는 `Program=/Applications/Ah∗L∗b/A∗∗x/a∗∗xd`인데 `ProgramArguments[0]=/tmp/a∗∗xd`다. 그래서 `ps`와 활성 상태 보기에는 존재하지 않는 `/tmp/a∗∗xd`가 보인다. 설치 프로그램은 숨김 폴더 `/Library/Application Support/ah∗l∗b/.{0D02314D-EC55-4D53-95FD-41183118B518}`를 만들고, 이 폴더는 남는다. A∗∗xRoot2의 SHA-1은 `E6E5C1EB1E19E4F89A0C37DDCDA50C8B6EDDDD8F`이며, 제작사 제거 앱이 이 지문으로 인증서를 지운다. 제거 후 pkg 기록 3개(`com.ah∗l∗b.a∗∗xagent.pkg`, `com.ah∗l∗b.a∗∗xd.pkg`, `com.ah∗l∗b.a∗∗x.Ah∗L∗b.pkg`)는 남는다. — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md); [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md); [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift)
- C∗o∗s∗eb EX 제작사 제거 스크립트는 `NaviteMessagingHosts`로 오타가 나 있어 Firefox 매니페스트 `kr.co.i∗il∗∗e.c∗o∗s∗ebex.firefox.json`이 남는다. localhost 인증서는 빈 해시로 `security delete-certificate`를 호출해 지워지지 않는다(VM 확인). — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- IPin∗∗∗e: 우∗은행 공식 맥 제거 안내는 `/Applications/IPin∗∗∗e.app`을 열어 확인하고 암호를 넣는 방식이다(별도 제거 앱 없음). — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- An∗S∗∗n4PC postinstall은 모든 사용자의 Firefox `prefs.js`에 `security.enterprise_roots.enabled=true`를 추가한다. 이 설정은 아무 제거 프로그램도 되돌리지 않는다. `Uninstaller_An∗S∗∗n4PC.app`은 postinstall이 만드는 파일이라 pkg 기록에 없다. — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md); [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)

### Inferences
- `/tmp/a∗∗xd`처럼 argv[0]이 위조된 프로세스는 이름이나 경로로 프로세스를 찾는 로직(`pgrep`, `ps` 파싱)에서 빠질 수 있다. 실제 경로(`proc_pidpath`)로 확인해야 한다(c).

### Gaps
- 위 내용은 모두 GuraKilla 한 곳의 기록이다(b). 기존 구라청소기 목록과 다른 점이 있으면 실제 맥에서 다시 확인해야 한다.
