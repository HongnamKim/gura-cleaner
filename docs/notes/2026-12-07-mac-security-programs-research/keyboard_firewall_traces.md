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

## 1. TouchEn nxKey (라온시큐어, 키보드 보안) — 함께 설치되는 iniLINE CrossEX Service 포함

### Takeaway
TouchEn nxKey 맥판은 `/Applications/TouchEn nxKey`(제거 앱만 있음)와 `/Library/Application Support/raonsecure/TouchEn nxKey`(실제 실행 파일)에 설치된다. launchd 작업 3개(데몬 1, 에이전트 2), pkg 기록 `com.raonsecure.pkg.nxkey`, 가상 키보드 커널 확장 `TKVHD.kext`, NPAPI 플러그인 링크를 남긴다. 설치 과정에서 iniLINE **CrossEX Service**도 자동으로 깔린다. CrossEX는 따로 pkg 기록 2개와 사용자 LaunchAgent를 남기고, 2099년까지 유효한 고정 루트 인증서 `iniLINE CrossEX RootCA2`를 시스템 키체인에 신뢰로 추가한다. 제작사 제거 프로그램(TKUninstall.app)은 pkg 기록도 인증서도 지우지 않는 것으로 보고됐다.

### Cited Findings

**제작사 공식 (a)**
- 맥용 설치 파일: `https://download.raonsecure.com/TouchEnnxKey/current/mac/TouchEn_nxKey_Installer.pkg`. 라온시큐어 TouchEn nxKey FAQ 다운로드 페이지에 있는 링크다. — [TouchEn nxKey FAQ 다운로드](https://faq.touchen.co.kr/nxKey/download/download.html)
- 제작사 제거 방법: "OS X 루트디렉터리의 응용프로그램/TouchEn nxKey/TKUninstall.app"을 더블클릭 → "삭제" → 계정 암호 승인. 완료 메시지는 뜨지 않는다. 강제 제거용 `TKAllCleaner.app`(`https://download.raonsecure.com/TouchEnnxKey/current/TKAllCleaner.app`)은 "모든 키보드보안 파일"을 지운다고만 적혀 있다. 지우는 파일 목록은 공개되지 않았다. 날짜와 버전 표기는 없다. — [라온시큐어 FAQ: 키보드보안 삭제(Mac)](http://faq.touchen.co.kr/nxKey/page/damage_mac.htm)
- "macOS Mojave 버전부터 키보드보안 정상적인 동작을 위해 가상 키보드 드라이버 설치가 필요"하며, '보안 및 개인 정보 보호'에서 '허용'을 눌러야 한다. 커널 확장 승인 절차를 말한다. — [라온시큐어 FAQ: 시스템 확장 프로그램 차단됨](https://faq.touchen.co.kr/nxKey/page/driver_set.html)
- "macOS 27 … 버전부터 키보드보안 정상적인 설치를 위해서는 Rosetta 설치가 선행되어야" 한다(`softwareupdate --install-rosetta`). 인텔 전용 바이너리라는 뜻이다. — [라온시큐어 FAQ: Rosetta](https://faq.touchen.co.kr/nxKey/page/rosetta_set.html)
- Safari 11부터 "touchenex CrossEX NP Plugin" 플러그인 허용이 필요하다는 안내가 있다(구형 NPAPI 경로). — [라온시큐어 FAQ: Safari 플러그인](https://faq.touchen.co.kr/nxKey/page/plugin_set.htm)
- 제작사 FAQ의 맥 항목 목록: Safari 플러그인 활성화, 시스템 확장 차단, macOS 27 설치 실패. — [TouchEn nxKey FAQ Mac 목록](https://faq.touchen.co.kr/nxKey/list_mac.html)

**VM 설치 관찰 (b)** — GuraKilla, 2026-11-08, 신한 배포 pkg "TouchEn nxKey_1.0.0.18"
- 설치로 추가된 pkg 기록: `com.raonsecure.pkg.nxkey`(버전 1.0), `kr.co.iniline.pkg.CrossEXPackage`(1.0), `kr.co.iniline.pkg.CrossEXServicePackage`(1.0.1.11). — [GuraKilla VM diff-install](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/touchen-nxkey/diff-install.md); [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/touchen-nxkey/1-installed.json)
- launchd (plist 경로, 레이블, 실행 파일, 소유자 root, 모두 RunAtLoad+KeepAlive). [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/touchen-nxkey/1-installed.json); [plan.txt](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/touchen-nxkey/plan.txt)
  - `/Library/LaunchDaemons/com.raon.touchen.nxkey.plist` → 레이블 `com.raon.touchen.nxkey`, system 도메인, `/Library/Application Support/raonsecure/TouchEn nxKey/TEK_Daemon` (root로 실행)
  - `/Library/LaunchAgents/com.raon.agent.touchen.nxkey.plist` → 레이블 `com.raon.agent.touchen.nxkey`, gui 도메인, 같은 `TEK_Daemon`
  - `/Library/LaunchAgents/com.raon.touchen.UserAgent.plist` → 레이블 `com.raon.touchen.UserAgent`, gui 도메인, `/Library/Application Support/raonsecure/TouchEn nxKey/TEK_UserAgent.app/Contents/MacOS/TEK_UserAgent`
  - CrossEX: `~/Library/LaunchAgents/kr.co.iniline.crossex-service.plist` → 레이블 `kr.co.iniline.crossex-service`, `/Library/Application Support/iniLINE/CrossEX/crossex/CrossEXService` (사용자 홈 폴더 안. 사용자마다 있을 수 있음)
- 앱 번들과 번들 ID (팀 ID): `/Applications/TouchEn nxKey/TKUninstall.app` = `com.raonsecure.TKUninstall` 1.0.0.3; `…/raonsecure/TouchEn nxKey/TEK_UserAgent.app` = `com.raon.touchen.UserAgent` 1.0.0.2; `…/TKAgent.app` = `com.raonsecure.TKAgent` 1.0.0.3; `…/TKPref.app` = `com.raonsecure.TKPref` 1.0.0.1 (모두 팀 `9TKT2BJHQF`). `/Applications/CrossEX/crossex/UnInstallCrossEXService.app` = `com.yourcompany.UnInstallCrossEXService` 9.0.0.0; `/Applications/CrossEX/touchenex/UnInstallCrossEX.app` = `com.yourcompany.UnInstallCrossEX`; `/Library/Application Support/iniLINE/CrossEX/touchenex/CrossExChrome.app` = `iniLine.CrossExChrome` (모두 팀 `W77CBPNBYQ`). — [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/touchen-nxkey/1-installed.json)
  - CrossEX 번들 ID가 `com.yourcompany.*`(템플릿 그대로)다. 번들 ID만으로 제품을 판정하면 다른 앱과 겹칠 수 있다.
- 실행 중 프로세스: `TEK_Daemon`(root, 코드서명 Identifier `TEK_Daemon3`), `CrossEXService`(사용자, 부모와 자식 2개). — [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/touchen-nxkey/1-installed.json); 기존 설치본의 프로세스 목록은 `TEK_Daemon (root), TEK_UserAgent, TKAgent`. — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- 추가된 폴더와 파일: `/Applications/TouchEn nxKey`, `/Applications/CrossEX/crossex`, `/Applications/CrossEX/touchenex`, `/Library/Application Support/raonsecure/TouchEn nxKey`, `/Library/Application Support/iniLINE/CrossEX`, `/Library/Internet Plug-Ins/npraontouchenex.plugin`, `/Library/Extensions/TKVHD.kext`. — [diff-install.md](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/touchen-nxkey/diff-install.md)
- 브라우저 네이티브 메시징 매니페스트 (a의 "TouchEn PC보안" 확장과 연결):
  - `/Library/Google/Chrome/NativeMessagingHosts/kr.co.raon.touchenex.json` → 실행 파일 `/Library/Application Support/iniLINE/CrossEX/touchenex/CrossExChrome.app/Contents/MacOS/CrossExChrome`, 허용 확장 ID `dncepekefegjiljlfbihljgogephdhph`, `dcpajfpljdghlmibcekolainmngcbpmb`
  - `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.raon.touchenex.firefox.json` → 허용 `touchenex@raon.co.kr`
  — [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/touchen-nxkey/1-installed.json)
- 인증서: `iniLINE CrossEX RootCA2`가 `/Library/Keychains/System.keychain`에 admin 도메인 신뢰로 추가된다. subject는 `CN=iniLINE CrossEX RootCA2,O=iniLINE Co.\, Ltd.,L=Seoul,ST=Some-State,C=KR`, 자체 서명, notBefore 2018-10-10 08:28:15 GMT, notAfter 2099-12-31 08:28:15 GMT. SHA-256은 `22:EC:41:46:3F:63:23:37:27:DC:1C:CA:0E:5E:CD:60:4F:AF:02:BD:92:12:AB:B0:42:06:BA:7D:1B:65:6A:43`이다. 날짜가 고정이라 **패키지에 들어 있는 고정 인증서**다. **SHA-1은 공개 자료에서 찾지 못했다.** — [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/touchen-nxkey/1-installed.json); [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- TouchEn nxKey 자체는 루트 인증서를 추가하지 않는다. 인증서는 CrossEX 쪽에서만 추가된다. — [GuraKilla compatibility-matrix.md](https://github.com/hjun1052/gurakilla/blob/main/research/compatibility-matrix.md)

**설치 프로그램 정적 분석 (b)** — GuraKilla, 실행 여부 미확인
- preinstall/postinstall이 셸 스크립트가 아니라 **컴파일된 x86_64 프로그램**이다. 안에 다음 문자열이 들어 있다. `installer -pkg /Library/CrossEXService_Install.pkg`, `installer -pkg /Library/raon_touchenex_Install.pkg`(중첩 설치), `cp -r /Library/TKVHD.kext /Library/Extensions/`, `/System/Library/Extensions/`, `kextload -b com.raon.touchen.VirtualHIDDevice`, `sudo mount -uw /`(SIP가 켜진 macOS 11+에서는 막힘), `launchctl bootstrap/enable gui/%s …touchen…`, `/Library/Internet Plug-Ins`에 `npraontouchenex.plugin` 심볼릭 링크 생성. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- 신한 pkg(1.0.0.18, 서버 Last-Modified 2025-05-15), 하나 pkg(1.0.0.13, 2022-07-05), IBK pkg(2023-06-01, 서명 2023-02-27, **공증 티켓 미첨부**). pkg ID는 셋 다 `com.raonsecure.pkg.nxkey 1.0`, 서명자 RaonSecure Co., Ltd.(9TKT2BJHQF). — [GuraKilla products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json)
- 기존 설치본에서 `/Library/Extensions/TKVHD.kext`가 발견됐다(로드되지 않은 상태). 서명 팀은 **Z4BS3F3UYR**로, 앱의 팀(9TKT2BJHQF)과 다르다. GuraKilla 저장소는 `/Library/Extensions/TKUKMD.kext`도 TouchEn kext로 등록해 두었다. 다만 VM 설치에서 관찰된 kext는 TKVHD 하나뿐이다. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md); [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift)
- 제작사 TKUninstall.app의 한계: 문자열로 보면 kext를 `/System/Library/Extensions`에서만 지운다. 그래서 `/Library/Extensions/TKVHD.kext`는 남을 것으로 보인다(미검증). CrossEX는 제거하지 않는다. pkg 기록과 인증서도 지우지 않는다. — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- CrossEX 제거 앱은 두 개(`/Applications/CrossEX/crossex/UnInstallCrossEXService.app`, `/Applications/CrossEX/touchenex/UnInstallCrossEX.app`)다. 둘 다 `kr.co.raon.touchenex.firefox.json`과 `iniLINE CrossEX RootCA2`를 지우지 않는다. — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- 공용 폴더 주의: `/Library/Application Support/iniLINE/CrossEX`와 `/Applications/CrossEX`는 TouchEn nxKey와 INISAFE CrossWeb EX가 함께 쓴다. 단 `CrossEX/crosswebex` 하위 폴더는 CrossWeb EX의 pkg 기록에 속한다. — [GuraKilla cleanup-verification.md](https://github.com/hjun1052/gurakilla/blob/main/research/cleanup-verification.md)

**다른 사용자·도구 관찰 (b)**
- 실제 맥(macOS 26.5.2, 2026-10-04)의 `/Library/LaunchDaemons` 목록에서 `com.raon.touchen.nxkey.plist`가 관찰됐다(같은 목록에 `com.interezen.nwsdaemon.plist`, `com.softforum.anysign.plist`도 있음). — [slack.green 글](https://slack.green/en/blog/how-to-check-if-work-mac-is-monitored)
- HoaxEliminator: 설치 프로그램이 `/Library`에 먼저 복사한 뒤 지우지 않는 사본 목록을 적었다. `/Library/TEK_Daemon`, `/Library/TEK_Daemon2`, `/Library/TEK_Daemon3`, `/Library/TEK_UserAgent.app`, `/Library/TKVHD.kext`, `/Library/TKUKMD.kext`, `/Library/com.raon.touchen.UserAgent.plist`이고, CrossEX 쪽은 `/Library/raon_touchenex_Install.pkg`, `/Library/CrossEXService_Install.pkg`다. 이 밖에 `/Library/Application Support/iniLINE/CrossEX/touchenex/nxkey.json`, `~/Library/Preferences/com.raon.touchen.nxkey*`, `~/Library/Preferences/com.raon.touchen.UserAgent*`(glob)도 있다. 이 저장소는 pkg 기록 접두사로 `com.raon.touchen.nxkey`도 찾는다(옛 버전으로 보이나 출처 없음). — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift); [v0.2 릴리스 노트](https://github.com/bambari0410/hoax-eliminator-for-mac/releases/tag/v0.2)
  - GuraKilla도 같은 현상을 기록했다. 작성자의 맥에서 `/Library`의 스테이징 사본(TEK_Daemon*, *.pkg, *.kext)은 이미 정리돼 있었다고 한다. 즉 설치 직후에는 남아 있다가 나중에 정리되는 경우도 있다. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- 2018년 MacSAFER 목록의 제거 앱 경로: `/Applications/TouchEn nxKey/TKUninstall.app/Contents/MacOS/TKUninstall`, TouchEnEx `/Applications/CrossEX/touchenex/UnInstallCrossEX.app/Contents/MacOS/UnInstallCrossEX`. — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- Rosetta 호환성 사이트는 `TKPref`의 번들 ID를 `com.raonsecure.nxkey`로 적는다. GuraKilla VM 관찰(`com.raonsecure.TKPref`)과 **다르다**. 버전 차이이거나 사이트의 오류일 수 있다. — [rosettacheck TKPref](https://rosettacheck.com/apps/r7meqmmk)
- banksec README 예시 출력에 "TouchEn nxKey 켜짐 (2/3)"이 있다. launchd 작업이 3개라는 점과 맞는다. 또 TouchEn과 CrossEX가 함께 설치한 브라우저 연결 파일은 TouchEn만 지울 때 남긴다고 설명한다. — [banksec README](https://github.com/vedihi326/banksec)

**상충 정보**
- 익스트림매뉴얼(2026-04-15)은 TouchEn nxKey의 경로를 `/Applications/raonk/`로 적었다. — [익스트림매뉴얼](https://extrememanual.net/59812). 하지만 `/Applications/raonk`는 **라온위즈(RAONWIZ)의 RAON K**(대용량 파일 전송) 제품이다: MacSAFER는 "RaonK: `/Applications/raonk/uninstall.app/Contents/MacOS/uninstall.sh`"로 적었다 — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json). HoaxEliminator도 RAONWIZ 제품으로 분류하고 `/Applications/raonk`, 루트 인증서 `RAON K CA`를 연결한다 — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift). GuraKilla의 레지스트리도 같다 — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift). **raonk를 nxKey 흔적으로 묶으면 안 된다.**

### Inferences
- 제거 목록 후보(정확한 경로, b 근거): `/Applications/TouchEn nxKey`, `/Library/Application Support/raonsecure/TouchEn nxKey`, 위 plist 3개, `/Library/Internet Plug-Ins/npraontouchenex.plugin`, pkg 기록 `com.raonsecure.pkg.nxkey`. `/Library/Application Support/raonsecure`(상위 폴더)는 다른 라온시큐어 제품(KSCertRelay `nxwirelesscert` 등)과 함께 쓸 수 있으므로 통째로 지우지 않는다(c).
- `TKVHD.kext`는 서명 팀이 앱과 다르다. 그래서 "팀 ID 9TKT2BJHQF인 것만 지운다" 같은 규칙으로는 잡히지 않는다. kext 삭제는 root 권한과 재시동이 필요하다. 로드된 상태라면 위험하므로 제작사 제거 프로그램에 맡기거나 "보고만" 하는 편이 안전하다(c, GuraKilla도 이 방식을 택함).
- CrossEX Service는 CrossWeb EX(기존 목록에 있음)도 의존한다. 그래서 TouchEn nxKey를 지울 때 CrossEX까지 자동으로 지우면 CrossWeb EX가 깨질 수 있다. CrossWeb EX가 없을 때만 CrossEX를 지우는 의존성 규칙이 필요하다(c).
- `~/Library/LaunchAgents/kr.co.iniline.crossex-service.plist`는 사용자 홈 폴더에 있다. 그래서 여러 계정이 있는 맥에서는 계정마다 확인해야 한다(c).

### Gaps
- `TKAllCleaner.app`이 지우는 파일 목록은 공개되지 않았다.
- `TKUKMD.kext`는 실제 설치에서 관찰된 기록을 찾지 못했다. 문자열과 레지스트리 수준의 근거만 있다.
- `iniLINE CrossEX RootCA2`의 SHA-1이 없다(SHA-256만 공개). SHA-1 매칭을 쓰려면 실제 설치에서 추출해야 한다.
- `~/Library/Preferences/com.raon.touchen.*` 같은 사용자 환경설정 파일의 정확한 이름은 확인하지 못했다(glob만 있음).
- SIP가 켜진 맥에서 kext 복사와 승인이 어떻게 되는지는 VM 기록(SIP 꺼짐)만으로 확정할 수 없다.

---

## 2. TouchEn nxFirewall, TouchEn nxWeb, 구형 TouchEn Key (라온시큐어)

### Takeaway
nxFirewall과 nxWeb의 맥판은 존재하는 것으로 보인다. 다만 근거는 제3자 도구 1~2개뿐이고, 제작사 FAQ 사이트에는 해당 페이지가 없다(404). 구형 TouchEn Key(nx 이전)는 제작사 FAQ에 터미널 삭제 방법이 있다.

### Cited Findings
- **nxFirewall**: 2018~2019년 MacSAFER는 제작사 제거 수단으로 `/Applications/raonsecure/TouchEnnxFirewall/TEFW_Uninstaller.pkg`(pkg 형태의 제거 프로그램, `open`으로 실행)를 적었다. — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json) (b, 오래됨)
- **nxFirewall**: HoaxEliminator(2026-10) 기록은 다음과 같다. 경로 `/Applications/raonsecure/TouchEnnxFirewall`, `/Library/Extensions/TEFWNet.kext`. launchd plist 이름 glob `com.osxkernel.TEFWNet*`. pkg 기록 접두사 `com.mygreatcompany.pkg.TEFWInstaller`(템플릿 이름 그대로). 사용처는 홈택스이며, CrossEX 공용 모듈을 함께 설치한다고 한다. — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift); [README](https://github.com/bambari0410/hoax-eliminator-for-mac) (b)
- `TEFWNet`, `com.osxkernel.TEFWNet` 문자열은 웹 검색으로 다른 출처를 찾지 못했다(단일 출처).
- **nxWeb**(화면 캡처 방지): HoaxEliminator 기록은 다음과 같다. 경로 `/Applications/raonsecure/TouchEnnxWeb`, `~/Library/Preferences/com.raonsecure.TouchEN*`. launchd glob `com.raon.TouchEN_TEWeb*`. pkg 기록 `com.raonsecure.TouchEN-TEWeb`. 사용처는 국민건강보험, 이파인이다. `com.raon.touchen*`처럼 넓은 glob을 쓰면 nxWeb의 `com.raon.TouchEN_TEWeb_Agent`까지 잡히니 주의하라는 주석도 있다. — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift) (b)
- 라온시큐어 FAQ 사이트의 `nxFirewall/`, `nxWeb/` 경로는 모두 404였다(2026-12-07 확인). 제작사 문서를 찾지 못했다.
- **구형 TouchEn Key**(맥용 키보드 보안, NPAPI): 제작사 FAQ는 터미널에서 `/Library/Internet Plug-Ins/`로 이동해 `keyproPlugIn.plugin`을 `rm -rf`로 지우라고 안내한다. 날짜 표기는 없다. — [라온시큐어 FAQ: TouchEn key 맥용 삭제](http://faq.touchen.co.kr/page/mac_era.htm) (a, 오래됨)

### Inferences
- nxFirewall은 kext(`TEFWNet.kext`) 기반으로 보인다. 지금 macOS에서 동작하는지는 확인할 수 없다(c).
- `/Applications/raonsecure`는 nxFirewall과 nxWeb이 함께 쓰는 상위 폴더로 보인다. 하위 폴더만 지우고 상위는 비었을 때만 지워야 한다(c).
- `com.mygreatcompany.*`, `com.osxkernel.*` 같은 템플릿 식별자는 다른 회사 제품과 겹칠 수 있다. 접두사 매칭은 피하고 정확한 이름으로만 매칭해야 한다(c).

### Gaps
- nxFirewall, nxWeb의 launchd plist 정확한 파일명, 프로세스 이름, 번들 ID, 인증서 추가 여부, 제작사 제거 프로그램이 지우는 항목: 모두 미확인. 실제 설치 관찰이 필요하다.
- 맥용 설치 파일 URL을 찾지 못했다.

---

## 3. nProtect Online Security (잉카인터넷) — 그리고 Netizen, SecuLog, KeyCrypt

### Takeaway
nOS 맥판은 `/Applications/nProtect/nProtect Online Security V1` 아래에 설치된다. 제작사 공식 제거 앱은 그 안의 `NOS/nosuninst.app`이다. 루트 인증서 `INCA Internet Co., Ltd. G3`(예전 G2)를 로그인 또는 시스템 키체인에 추가한다(제작사 FAQ가 확인). 제3자 기록에 따르면 root 데몬 `com.nprotect.nosintgdmn`, 네트워크 **시스템 확장** `com.nprotect.nosfw`, kext 패키지가 있고 pkg 기록은 **32개**(`com.nprotect.nprotectOnlineSecurityV1.*`)다. 블로그에서 흔히 권하는 `sudo rm -rf /Applications/nProtect`는 시스템 확장, 데몬, 인증서, pkg 기록을 모두 남긴다.

### Cited Findings

**제작사 공식 (a)** — 잉카인터넷 nProtect 기술지원센터
- 맥 설치 파일: `https://update.nprotect.net/cs/nos/setup/mac/nProtectOnlineSecurityV1.dmg`. 설치 순서는 dmg의 `nProtectOnlineSecurityV1.pkg` 실행 → "계속" → 완료다. FAQ 본문의 dmg 이름은 "nProtectOnlineSecurityV1.0.dmg"다. — [cs.nprotect.com](https://cs.nprotect.com/); [FAQ (MAC) 설치 방법](https://cs.nprotect.com/faq/1_3_3.html)
- 맥 제거 방법: 이동 → 응용프로그램 → "[nProtect 폴더] - [nProtect Online Security V1] - [NOS] - nosuninst" 실행 → 확인 → "보조프로그램을 설치하려고 합니다" 메시지에서 맥 암호 입력 → 제거 완료. — [FAQ (MAC) 삭제 방법](https://cs.nprotect.com/faq/1_3_4.html)
- 루트 인증서: 설치 반복 문제는 "온라인 시큐리티 루트 인증서의 신뢰 설정"을 확인하라고 안내한다. 키체인 접근에서 "[로그인] 또는 [시스템]을 선택한 후, **INCA Internet Co., Ltd. G3** 항목"을 [항상 신뢰]로 바꾸라는 내용이다. — [FAQ [MAC] 다시 설치하도록 나옵니다](https://cs.nprotect.com/faq/1_2_7.html)
- Rosetta 2 설치 FAQ가 따로 있다(인텔 전용). — [cs.nprotect.com](https://cs.nprotect.com/)
- 제품 페이지는 "Keyboard Security for macOS"(조달 식별번호 23003831)와 지원 OS "OS X / Ubuntu / Fedora"를 적고 있다. 방화벽 기능이 맥에서 동작하는지는 적혀 있지 않다. — [INCA nProtect Online Security](https://inca.co.kr/en/products/nprotect/online-security)

**제3자 관찰 (b)** — GuraKilla (설치본 관찰, 2026-11-08. 설치 파일 URL은 확인하지 못했고 VM 시험도 하지 않음)
- launchd: `system/com.nprotect.nosintgdmn`(system 데몬, RunAtLoad). 관찰 시점에는 실행 중이 아니었다. — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md); [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- 번들 ID: `com.nprotect.nosmain`, `com.nprotect.nosuiagt`. `nosmain.app` 1.0, 최소 macOS 10.15, x86_64 전용. 팀 ID `R2PBZJ465V`. — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift); [products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json)
- pkg 기록: `com.nprotect.nprotectOnlineSecurityV1.*` 32개(2026-08-12 설치). 테스트 코드에 예시로 `com.nprotect.nprotectOnlineSecurityV1.kernel.pkg`가 있다. — [products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json); [EngineTests.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKillaTests/EngineTests.swift)
- 시스템 확장: `com.nprotect.nosfw`(팀 R2PBZJ465V, 버전 1.0/1, 이름 `nosfw`, 상태 예 `[activated waiting for user]`). 네트워크 시스템 확장이며, kext 패키지도 설치한다. "제작사 앱만 비활성화할 수 있다." — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift); [ProductRegressionTests.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKillaTests/ProductRegressionTests.swift); [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- 인증서: subject `CN=INCA Internet Co.\, Ltd. G3,OU=INCA Internet Co.\, Ltd. - For Authorized use only,O=INCA Internet Co.\, Ltd.,C=KR`(**사용자 도메인 신뢰**)와 로그인 키체인의 `PFS V2`. 고정 인증서인지 맥마다 생성되는지는 적혀 있지 않다. — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift); [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- 제작사 nosuninst는 컴파일된 프로그램이다. **인증서를 이름으로**(`security delete-certificate -c`) 시스템과 로그인 키체인에서 지운다. kext와 시스템 확장 처리 코드가 들어 있다. pkg 기록은 지우지 않는다. `com.nprotect.nosfw`에 주는 효과는 미검증이다. — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)

**인증서 이름의 버전 차이 (b)**
- 2025-04-03 블로그(농협카드, 이니시스 결제창)는 로그인 키체인의 "INCA Internet Co., Ltd. G2"를 신뢰로 바꾸라고 했다. — [choasin.net](https://choasin.net/2025/04/03/%EB%A7%A5%EB%B6%81-%EC%98%A8%EB%9D%BC%EC%9D%B8-%EC%B9%B4%EB%93%9C%EB%86%8D%ED%98%91%EA%B2%B0%EC%A0%9C%EC%8B%9C-%ED%82%A4%EB%B3%B4%EB%93%9C%EB%B3%B4%EC%95%88-%ED%94%84%EB%A1%9C%EA%B7%B8%EB%9E%A8/)
- 삼성 협력사 nOS 오류 가이드는 "INCA Internet Co., Ltd. G2"와 "PFS" 인증서를 항상 신뢰로 바꾸라고 한다. — [삼성 협력사 PC 인증(nOS) 가이드](https://cpc.sec.samsung.net/guidePcAuthorityKO.jsp)
- 2026-04 블로그는 "INCA Internet Co., Ltd. G3"(농협카드 등 nProtect 계열)라고 적었다. — [익스트림매뉴얼](https://extrememanual.net/59812)
- 즉 G2와 G3가 버전에 따라 모두 존재한다. 현재 제작사 FAQ 기준은 G3다.

**프로세스와 사용자 보고 (b)**
- 프로세스 `nosintgdmn`이 CPU를 99.8%까지 사용했다는 보고가 있다(M1 맥북 에어, 2021-05-12). 해결 방법은 `nosuninst.app` 실행이었다. — [dobiho](https://dobiho.com/50126/)
- 블로그 여러 곳이 `cd /Applications; sudo rm -rf nProtect`를 권한다(2021-07-25, 2022-11-07, 2023-04-19). 2021년 글은 nosuninst가 동작하지 않았다고 한다. 2023년 글은 '백그라운드 항목' 알림(INCA Internet Co., Ltd)이 남는 문제를 `sfltool resetbtm`으로 정리했다. — [velog maliethy](https://velog.io/@maliethy/mac-nProtect-terminal%EC%97%90%EC%84%9C-%EC%82%AD%EC%A0%9C%ED%95%98%EA%B8%B0); [velog songoori](https://velog.io/@songoori/Mac-Mac%EC%97%90%EC%84%9C-nProtect-%EC%99%84%EC%A0%84-%EC%82%AD%EC%A0%9C%ED%95%98%EB%8A%94%EB%B2%95); [JuneTein](https://www.junetein.com/blog/%EB%A7%A5%EB%B6%81-%EB%B0%B1%EA%B7%B8%EB%9D%BC%EC%9A%B4%EB%93%9C-%ED%95%AD%EB%AA%A9%EC%9D%B4-%EC%B6%94%EA%B0%80%EB%90%A8-nProtect-%EC%82%AD%EC%A0%9C)
- 2018년 MacSAFER: `nProtect Online Security V1` 제거 앱 `/Applications/nProtect/nProtect Online Security V1/NOS/nosuninst.app/Contents/MacOS/nosuninst`; `nProtect Netizen` 제거 앱 `/Applications/nProtect Netizen/netizen Uninstaller.app/Contents/MacOS/netizen Uninstaller`. — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- HoaxEliminator(glob 포함): `/Applications/nProtect`, `/Library/Application Support/nProtect`, `/Library/Application Support/INCA*`, `/Library/PrivilegedHelperTools/com.nprotect.*`, `/tmp/nProtect`, `~/Library/Caches/com.nprotect.*`, `~/Library/Caches/*.com.nprotect.*`, `~/Library/Preferences/com.nprotect.*`, `~/Library/Preferences/com.inca.*`. 구형 NPAPI 플러그인은 `/Library/Internet Plug-Ins/nosstt60.plugin`, `/Library/Internet Plug-Ins/nProtectNetizenNPI.bundle`. launchd glob은 `com.nprotect.*`, `com.inca.*`. — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)
  - GuraKilla는 반대로 `/Library/PrivilegedHelperTools`에서 이 회사들의 파일을 "없음"으로 관찰했다. — [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- 캐시 `~/Library/Caches/com.nprotect.nosuninst`, `~/Library/Caches/43f89861.com.nprotect.nosuninst`: 앱 정보 집계 사이트에 나온 값이다(신뢰도 낮음). — [iboostup](https://www.iboostup.com/how-to-uninstall/com.nprotect.nosuninst)
- **Netizen(구형 개인방화벽)**: 2015년 글은 Veraport, Netizen 제거 앱을 실행한 뒤 `/Library/Internet Plug-Ins`, `~/Library/Internet Plug-Ins`에서 `nProtectNetizenNPI.plugin`이 지워졌는지 확인하라고 한다. 이름이 HoaxEliminator의 `.bundle`과 다르다. — [ssumer](https://ssumer.com/qa-%EA%B8%B0%EC%97%85%EC%9D%80%ED%96%89-%EB%A7%A5-%EC%82%AC%ED%8C%8C%EB%A6%AC-%EB%98%90%EB%9D%BC%EC%9D%B4-%ED%94%8C%EB%9F%AC%EA%B7%B8%EC%9D%B8-%EC%82%AD%EC%A0%9C-%EB%B0%A9%EB%B2%95/); 2015년 다른 글은 `/Applications`의 "nProtect Netizen" 폴더를 언급한다 — [forteleaf](https://forteleaf.blogspot.com/2015/06/nosintgdmn.html)
- **nProtect SecuLog(EFDS, 이상거래 탐지용 단말 로그)**: HoaxEliminator 기록은 `/Applications/nProtect SLM`, `/Library/Internet Plug-Ins/npefdsplugin.plugin`, `~/INCAInternet`, pkg 기록 `com.nprotect.nprotectEfds`다. 사용처는 국민은행, 신협이다. — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift) (b, 단일 출처)
- **nProtect KeyCrypt**: 제작사 지원센터의 KeyCrypt V5.0/V6.5 제거 도구는 Windows용이다. 맥판은 찾지 못했다. — [cs.nprotect.com](https://cs.nprotect.com/)

### Inferences
- 데몬 plist 경로는 레이블이 system 도메인이므로 `/Library/LaunchDaemons/com.nprotect.nosintgdmn.plist`일 가능성이 높다. 하지만 **공개된 경로는 없다(c)**. 구라청소기에 넣으려면 실제 설치로 확인해야 한다.
- 시스템 확장 `com.nprotect.nosfw`는 앱 폴더를 `rm -rf`로 지워도 활성 상태가 정리되지 않을 수 있다. 그래서 nosuninst를 먼저 실행하도록 안내하고, 남은 시스템 확장은 "보고만" 하는 편이 안전하다(c).
- `/Applications/nProtect`(상위)에는 다른 INCA 제품이 들어갈 수 있다. 블로그의 `rm -rf /Applications/nProtect` 대신 `/Applications/nProtect/nProtect Online Security V1`만 지우고, 상위 폴더는 비었을 때만 지워야 한다(c, GuraKilla도 하위 경로만 등록).
- 인증서 매칭: 안전 규칙 5번(SHA-1 또는 DN 전체 일치 + 자체 서명)에 맞추려면 G3의 SHA-1이나 정확한 DN이 필요하다. DN은 GuraKilla 값이 있지만, 자체 서명 여부와 SHA-1은 확인하지 못했다. "INCA Internet"이라는 이름만 보고 지우면 안 된다(c).
- 32개 pkg 기록은 접두사 `com.nprotect.nprotectOnlineSecurityV1.`로 묶여 있다. 정확한 ID 목록은 공개되지 않았으므로, `pkgutil --pkgs` 결과를 이 접두사로 거르는 방식이 필요하다(안전 규칙 2번과의 관계는 설계 판단이 필요함)(c).

### Gaps
- launchd plist 파일 경로, 32개 pkg ID 전체, kext 이름과 경로, `PFS V2` 인증서의 정체(DN, SHA-1), G3 인증서 SHA-1과 자체 서명 여부: 공개 자료에 없음.
- nosuninst가 실제로 지우는 파일 목록.
- 최신 설치 파일(dmg)이 은행마다 같은지 여부.

---

## 4. Veraport (위즈베라, 통합 설치 관리)

### Takeaway
Veraport G3 맥판은 pkg 기록 `com.wizvera.vp20handler` 하나로 `/Applications/Veraport`에 설치된다. 사용자 LaunchAgent `com.wizvera.veraport`(KeepAlive)는 `/Library/LaunchAgents`에 **앱 번들 안 plist를 가리키는 심볼릭 링크**로 만들어진다. 설치할 때마다 **새 루트 CA `VERAPORT-CA`를 맥에서 생성**하고, 그 CA가 서명한 `127.0.0.1` 인증서와 함께 시스템 키체인에 신뢰로 추가한다. 제작사 제거 앱은 plist만 지우고 앱 폴더, pkg 기록, 인증서를 남긴다(VM 확인).

### Cited Findings
- **배포 은행 문서 (a)**: 부산은행 Veraport 안내 PDF(날짜 없음)는 맥에서 "veraport-2.pkg를 클릭 후 설치파일을 실행"하라고 한다. 삭제는 "[Finder] 선택 [응용프로그램] … VeraPort를 선택 … Uninstaller.app 을 클릭" → 확인 → 관리자 계정과 암호 승인 순서다. — [부산은행 VeraPort 프로그램 안내 PDF](https://www.busanbank.co.kr/vupload/csc/wizvera_VeraPort_%ED%94%84%EB%A1%9C%EA%B7%B8%EB%9E%A8%EC%95%88%EB%82%B4.pdf)
- **배포 URL (b)**: KB `download.kbstar.com/security/wizvera/veraport/g3/veraport-g3.pkg`, 하나 `kebhana.com/wizvera/veraport/down/veraport-g3.pkg`(KB와 바이트 단위로 같음), 신한 `bizbank.shinhan.com/sw/wizvera/veraport/down/veraport-g3.pkg`(다른 빌드. 제거 앱 이름이 `VeraportUninstaller.app`). 버전은 3,8,6,6(KB veraport20.js), 바이너리는 x86_64 전용, 팀 `C86MGS2A3T`. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md); [products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json)
- **VM 설치 관찰 (b)**, 2026-11-08:
  - pkg 기록 `com.wizvera.vp20handler`(location `Applications/Veraport`). — [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run1/wizvera-veraport/1-installed.json)
  - 번들: `/Applications/Veraport/veraport.app` = `com.wizvera.vp20handler` 3,8,6,6; `/Applications/Veraport/Uninstaller.app` = `com.wizvera.uninstaller.Uninstaller` 1.0.
  - launchd: `/Library/LaunchAgents/com.wizvera.veraport.plist` → **심볼릭 링크**, 대상은 `/Applications/Veraport/veraport.app/Contents/Resources/com.wizvera.veraport.plist`. 레이블 `com.wizvera.veraport`, gui 도메인, KeepAlive, 실행 파일 `/Applications/Veraport/veraport.app/Contents/MacOS/veraport`. 프로세스 이름은 `veraport`(사용자 권한)다.
  - 인증서 (System.keychain, admin 도메인 신뢰): `CN=VERAPORT-CA,O=WIZVERA,C=KR`(자체 서명 CA, notBefore가 설치 시각과 같고 유효기간 20년)와 `CN=127.0.0.1,O=WIZVERA,C=KR`(VERAPORT-CA가 발급, CA 아님). SHA-256 값은 설치마다 다르다(예: VERAPORT-CA `D4:29:22:93:…:D7:EB`).
  - 설치 전후 비교: [diff-install.md](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run1/wizvera-veraport/diff-install.md); 제거 계획: [plan.txt](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run1/wizvera-veraport/plan.txt)
- **설치 스크립트 (b)**: preinstall은 `/Library/Launch*/com.wizvera.veraport.plist`를 지운다. postinstall은 plist를 `/Library/LaunchAgents`에 심볼릭 링크로 만들고 `launchctl load`한 뒤, `security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain`로 VERAPORT-CA를, `-r trustAsRoot`로 127.0.0.1 인증서를 신뢰로 추가한다. Firefox NSS DB에도 `certutil`로 넣는다. 재설치할 때마다 VERAPORT-CA가 하나씩 더 쌓이고(작성자 맥에서 2개 관찰), 이전 것은 지워지지 않는다. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md); [cleanup-verification.md](https://github.com/hjun1052/gurakilla/blob/main/research/cleanup-verification.md)
- **제작사 제거 앱 (b, VM에서 스크립트 명령 실행)**: 앱과 셸 스크립트(`veraport.sh`) 구성이다. plist를 unload하고 지우는 것이 전부다. `/Applications/Veraport`, VERAPORT-CA, 127.0.0.1 인증서, pkg 기록은 남는다. 스크립트에는 잘못된 경로(`/Applications/Delfino/veraport.app/...`)가 들어 있다. VM 로그에 `chmod: /Applications/Delfino/veraport.app/Contents/Resources/com.wizvera.veraport.plist: No such file or directory`가 찍혔다. 같은 제거 앱(같은 스크립트)이 Delfino에도 들어 있다. 위즈베라 제거 스크립트에는 `keysharpnxbiz.sh`(KeySharp NX Biz: `/Applications/keysharpnxbiz`, 레이블 `com.wizvera.keysharpbiz`)도 들어 있다. — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md); [vendor.log](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/vendor/vendor-wizvera-veraport/vendor.log); [diff-after-vendor.md](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/vendor/vendor-wizvera-veraport/diff-after-vendor.md); [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift)
- **동작 (b)**: 일반 종료(SIGTERM)해도 launchd가 5초 안에 다시 띄운다. 멈추려면 자동 실행을 꺼야 한다. — [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)
- **추가 경로 (b, VM 비교에는 나오지 않음)**: GuraKilla와 HoaxEliminator 모두 `/Library/Application Support/wizvera/veraport`를 설치 경로로 등록했다. GuraKilla의 "완전 제거 후 상태" 목록에도 있다. — [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift); [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift); [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- **구형 NPAPI (b, 2015~2018)**: 2018-03 EtreCheck 보고에 `/Library/LaunchAgents/com.wizvera.veraport.plist`(서명 없음, 실행 중), 실행 파일 `/Applications/Veraport/veraport.app/Contents/MacOS/veraport`, 인터넷 플러그인 "Veraport"가 나온다. 같은 보고에 Delfino(`com.wizvera.delfino.plist`)와 `com.interezen.nwsdaemon.plist`도 있다. — [MacRumors 스레드](https://forums.macrumors.com/threads/finder-minimizing-glitch-frequent-freezing.2109008/); `/Library/Internet Plug-Ins/Veraport.plugin` — [ssumer 2015](https://ssumer.com/qa-%EA%B8%B0%EC%97%85%EC%9D%80%ED%96%89-%EB%A7%A5-%EC%82%AC%ED%8C%8C%EB%A6%AC-%EB%98%90%EB%9D%BC%EC%9D%B4-%ED%94%8C%EB%9F%AC%EA%B7%B8%EC%9D%B8-%EC%82%AD%EC%A0%9C-%EB%B0%A9%EB%B2%95/); [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- 앱 정보 집계 사이트는 번들 ID를 `com.wizvera.vp20handler`로 적는다. — [iboostup](https://www.iboostup.com/app/com.wizvera.vp20handler)

### Inferences
- VERAPORT-CA는 **맥마다(설치마다) 생성되는 인증서**다. 따라서 안전 규칙 5번의 "subject DN 전체 일치(`CN=VERAPORT-CA,O=WIZVERA,C=KR`) + 자체 서명" 매칭이 맞다. 여러 개 있을 수 있으므로 모두 찾아야 한다(c).
- `127.0.0.1` 인증서는 자체 서명이 아니다(VERAPORT-CA가 발급). 그래서 지금 규칙 5번으로는 매칭되지 않는다. "issuer DN이 VERAPORT-CA이고 subject DN이 `CN=127.0.0.1,O=WIZVERA,C=KR`" 같은 별도 규칙이 필요한지 설계 판단이 필요하다(c). DELFINO-CA에도 같은 구조의 127.0.0.1 인증서가 있으므로 subject만으로 매칭하면 둘이 섞인다(c).
- LaunchAgents plist가 심볼릭 링크이므로, 앱 폴더를 먼저 지우면 깨진 링크가 남는다. 삭제 코드는 링크 자체를 지워야 하고(따라가지 않음), 경로 존재 확인에 `fileExists`처럼 링크를 따라가는 API를 쓰면 탐지가 빠질 수 있다(c).
- Firefox NSS DB에 넣은 인증서는 프로필별 파일 안에 있다. 경로 기반 삭제로는 정리할 수 없다(c).

### Gaps
- VERAPORT-CA 생성 방식의 세부(키 길이, 유효기간 20년 외의 속성)와 Firefox NSS에 넣는 정확한 위치.
- `/Library/Application Support/wizvera/veraport`가 언제 생기는지(VM 설치 직후 비교에는 없음).
- Veraport가 내려받아 설치하는 다른 제품 목록은 서버가 실행 중에 정한다. 그래서 어떤 제품이 깔리는지는 은행마다 다르다. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)

---

## 5. 기타 키보드 보안과 단말정보·FDS 에이전트

### Takeaway
K-Defense(킹스정보통신), Secure KeyStroke(소프트캠프), INISAFE KeyPro(이니텍), nProtect KeyCrypt는 **맥판이 있다는 근거를 찾지 못했다**(소프트캠프는 공식적으로 맥 미지원). KDB의 XecureKeypad는 맥 pkg URL이 오류 페이지를 돌려준다. IPinside 외 단말정보·FDS 에이전트 중 맥 설치 흔적이 보고된 것은 nProtect SecuLog(EFDS) 하나다(단일 출처).

### Cited Findings
- **K-Defense**: 킹스정보통신 기술지원 페이지는 Windows용 `KOS_Setup.exe` 수동 설치만 안내한다. — [K-Defense 기술지원](https://w4.kings.co.kr/k/kr/index.html). 은행 설치 페이지(OSB저축은행)도 K-Defense R6, Netizen v5.5(`nProtect_Netizen55_Setup.exe`), IPinside만 있고 맥용 파일은 없다. — [OSB 보안프로그램 설치 안내](https://ibs.osb.co.kr/bank/module/kings/defense_install.html)
- **SoftCamp Secure KeyStroke**: 공식 제품 사양은 지원 OS를 Windows 2000/XP/Vista/7로 적고, '지원되지 않는 사용자 환경'에 맥북을 넣었다(Bootcamp Windows 7만 4.0.31.86부터 지원). — [SecureKeyStroke 제품 사양](https://scsk.softcamp.co.kr/main/productSpec.do)
- **INISAFE KeyPro**: 맥판 자료를 찾지 못했다. 참고로 `keyproPlugIn.plugin`은 라온시큐어 FAQ에 "TouchEn key 맥용 키보드 보안"으로 나온다(2절). 이름 때문에 INISAFE KeyPro로 오인하지 말 것. — [라온시큐어 FAQ mac_era](http://faq.touchen.co.kr/page/mac_era.htm)
- **XecureKeypad (KDB 산업은행)**: 맥 pkg URL이 오류 페이지를 돌려줘 식별자를 확인하지 못했다(2026-11-08). — [GuraKilla README](https://github.com/hjun1052/gurakilla/blob/main/research/README.md)
- **AhnLab Online Security(구형 방화벽, 맥)**: 2018년 MacSAFER의 제거 앱 경로는 `/Applications/AhnLab/ASP/Firewall/Uninstaller.app/Contents/MacOS/ahnlabfwUninstaller`다. — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json). HoaxEliminator(2026)는 `/Applications/AhnLab/ASP`, `/Library/Internet Plug-Ins/npaosmgr.plugin`, launchd glob `com.aos.firewall*`, pkg 기록 `com.ahnlab.firewall`(부산은행 예전 버전)을 적었다. — [HoaxEliminator Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift) (b)
- **nProtect SecuLog(EFDS)**: 3절 참고(`/Applications/nProtect SLM`, `npefdsplugin.plugin`, `~/INCAInternet`, `com.nprotect.nprotectEfds`). (b, 단일 출처)
- **IPinside 구형 플러그인(참고)**: `/Library/Internet Plug-Ins/NPI3GManager.plugin`(I3GManager). — [MacSAFER plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)
- **에버스핀 eversafe, SCL 등**: 맥에 설치되는 에이전트라는 자료를 찾지 못했다.

### Inferences
- 안랩 구형 방화벽은 `/Applications/AhnLab/ASP` 아래에 있고, 현재 ASTx는 `/Applications/AhnLab/ASTx`에 있다. 상위 `/Applications/AhnLab`은 V3 등 다른 안랩 제품과 함께 쓰므로 통째로 지우면 안 된다(c. GuraKilla도 "never the parent `/Applications/AhnLab`"이라고 적음 — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)).

### Gaps
- 킹스, 소프트캠프, 이니텍 키보드 보안의 맥판이 정말 없는지 제작사에 확인하지 못했다(공개 자료로는 "없음").
- nProtect SecuLog와 AhnLab Online Security(맥)의 정확한 launchd 이름과 인증서.

---

## 6. 제작사 제거 프로그램 요약 (무엇을 지우고 무엇을 남기나)

### Takeaway
보고된 맥용 제작사 제거 프로그램 가운데 **pkg 기록(`pkgutil --forget`)까지 지우는 것은 하나도 없다**. 루트 인증서를 지우는 것은 AhnLab(SHA-1로)과 nProtect(이름으로)뿐이다. 위즈베라 제거 앱은 launchd plist만 지운다.

### Cited Findings
| 제품 | 제작사 제거 프로그램 | 근거 | 지우는 것 / 남기는 것 |
|---|---|---|---|
| TouchEn nxKey | `/Applications/TouchEn nxKey/TKUninstall.app` (번들 `com.raonsecure.TKUninstall`), 강제 제거 `TKAllCleaner.app` | (a) [라온 FAQ](http://faq.touchen.co.kr/nxKey/page/damage_mac.htm) | pkg 기록·CrossEX 남김. kext는 `/System/Library/Extensions`에서만 지움 → `/Library/Extensions/TKVHD.kext` 남을 가능성 (b) [GuraKilla](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) |
| CrossEX Service | `/Applications/CrossEX/crossex/UnInstallCrossEXService.app`, `/Applications/CrossEX/touchenex/UnInstallCrossEX.app` | (b) [GuraKilla](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) | `kr.co.raon.touchenex.firefox.json`, `iniLINE CrossEX RootCA2`, pkg 기록 남김 |
| TouchEn nxFirewall | `/Applications/raonsecure/TouchEnnxFirewall/TEFW_Uninstaller.pkg` | (b, 2018) [MacSAFER](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json) | 미확인 |
| nProtect Online Security | `/Applications/nProtect/nProtect Online Security V1/NOS/nosuninst.app` | (a) [INCA FAQ](https://cs.nprotect.com/faq/1_3_4.html) | 인증서를 이름으로 시스템·로그인 키체인에서 지움, kext·시스템 확장 처리 코드 있음, pkg 기록 남김 (b) [GuraKilla](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) |
| nProtect Netizen (구형) | `/Applications/nProtect Netizen/netizen Uninstaller.app` | (b, 2018) [MacSAFER](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json) | `nProtectNetizenNPI.plugin` 잔존 여부 확인하라는 2015년 글 (b) [ssumer](https://ssumer.com/qa-%EA%B8%B0%EC%97%85%EC%9D%80%ED%96%89-%EB%A7%A5-%EC%82%AC%ED%8C%8C%EB%A6%AC-%EB%98%90%EB%9D%BC%EC%9D%B4-%ED%94%8C%EB%9F%AC%EA%B7%B8%EC%9D%B8-%EC%82%AD%EC%A0%9C-%EB%B0%A9%EB%B2%95/) |
| Veraport | `/Applications/Veraport/Uninstaller.app` (KB·하나) 또는 `VeraportUninstaller.app` (신한) | (a) [부산은행 PDF](https://www.busanbank.co.kr/vupload/csc/wizvera_VeraPort_%ED%94%84%EB%A1%9C%EA%B7%B8%EB%9E%A8%EC%95%88%EB%82%B4.pdf); (b) [GuraKilla](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) | plist만 지움. 앱 폴더, VERAPORT-CA, 127.0.0.1 인증서, pkg 기록 남김 (VM 확인) |
| AhnLab Online Security (구형) | `/Applications/AhnLab/ASP/Firewall/Uninstaller.app` | (b, 2018) [MacSAFER](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json) | 미확인 |
| 구형 TouchEn Key | 제거 앱 없음. `/Library/Internet Plug-Ins/keyproPlugIn.plugin` 수동 삭제 | (a) [라온 FAQ](http://faq.touchen.co.kr/page/mac_era.htm) | — |

### Inferences
- 거의 모든 제작사 제거 프로그램이 pkg 기록을 남긴다. 그래서 구라청소기가 `pkgutil --pkgs`로 탐지하면, 제작사 제거 후에도 "설치됨"으로 잘못 판정할 수 있다. 탐지는 pkg 기록이 아니라 실제 경로 존재 여부로 하고, pkg 기록은 "흔적"으로 따로 보여 주는 편이 맞다(c, 설계 문서 5.5절의 경로 기반 탐지 방침과 일치).

### Gaps
- TKUninstall, nosuninst는 컴파일된 프로그램이라 실제로 지우는 파일 목록을 공개 자료로 확정할 수 없다(GuraKilla는 문자열만 읽음).

---

## 7. 키체인에 추가되는 루트·로컬 인증서 정리 (이 범위 제품)

### Takeaway
이 범위에서 인증서를 추가하는 제품은 CrossEX Service(TouchEn nxKey가 함께 설치), Veraport, nProtect다. 각각 **고정**(CrossEX RootCA2, 2099년 만료), **맥마다 생성**(VERAPORT-CA, 설치마다 새로 생성되고 127.0.0.1 인증서 동반), **확인 안 됨**(INCA G3, PFS V2)이다. 공개 자료에 SHA-1은 하나도 없다.

### Cited Findings
| 인증서 (CN) | 설치 제품 | 키체인과 신뢰 | 고정 / 생성 | 식별 정보 | 근거 |
|---|---|---|---|---|---|
| iniLINE CrossEX RootCA2 | CrossEX Service (TouchEn nxKey, CrossWeb EX가 설치) | System, admin 신뢰 | 고정 (2018-10-10 ~ 2099-12-31) | DN `CN=iniLINE CrossEX RootCA2,O=iniLINE Co.\, Ltd.,L=Seoul,ST=Some-State,C=KR`; SHA-256 `22:EC:41:46:…:6A:43`; SHA-1 미공개 | (b) [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/touchen-nxkey/1-installed.json) |
| VERAPORT-CA | Veraport | System, admin 신뢰 (+Firefox NSS) | **설치마다 생성** (유효기간 20년) | DN `CN=VERAPORT-CA,O=WIZVERA,C=KR`, 자체 서명 | (b) [1-installed.json](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run1/wizvera-veraport/1-installed.json); [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md) |
| 127.0.0.1 | Veraport | System, admin 신뢰 (trustAsRoot) | 설치마다 생성, VERAPORT-CA가 발급 | DN `CN=127.0.0.1,O=WIZVERA,C=KR` | (b) 같은 곳 |
| INCA Internet Co., Ltd. G3 (예전 G2) | nProtect Online Security | 로그인 또는 시스템 (제작사 FAQ). GuraKilla는 사용자 도메인 신뢰로 관찰 | 미확인 | DN `CN=INCA Internet Co.\, Ltd. G3,OU=INCA Internet Co.\, Ltd. - For Authorized use only,O=INCA Internet Co.\, Ltd.,C=KR` | (a) [INCA FAQ](https://cs.nprotect.com/faq/1_2_7.html); (b) [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift) |
| PFS (V2) | nProtect Online Security | 로그인 키체인 | 미확인 | 이름만 | (b) [삼성 가이드](https://cpc.sec.samsung.net/guidePcAuthorityKO.jsp); [GuraKilla](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) |

- 참고: 사용자들이 "설치 반복" 해결책으로 이 루트 인증서들을 직접 "항상 신뢰"로 바꾸는 사례가 많다(익스트림매뉴얼은 `Hancom Secure Root Authority`도 언급). 그래서 사용자가 직접 바꾼 신뢰 설정도 남는다. — [익스트림매뉴얼](https://extrememanual.net/59812)
- macOS에서 Admin 도메인 신뢰를 바꾸려면 root라도 GUI 관리자 인증(`com.apple.trust-settings.admin`)이 필요하다. 그래서 "인증서를 먼저 지운 뒤 신뢰 설정을 지우는" 순서가 안전하다고 GuraKilla가 VM에서 확인했다. — [GuraKilla installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md); [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)

### Inferences
- 구라청소기 안전 규칙 5번 기준으로 보면, iniLINE CrossEX RootCA2는 고정 인증서이므로 실제 설치본에서 SHA-1을 뽑아 고정 지문으로 등록하는 것이 맞다. VERAPORT-CA는 "DN 전체 일치 + 자체 서명"으로 매칭하는 것이 맞다(c).

### Gaps
- 모든 인증서의 SHA-1. INCA G3와 PFS의 자체 서명 여부와 생성 방식.

---

## 8. 이미 목록에 있는 제품(ASTx, CrossWeb EX, IPinside, AnySign)에 대한 보충·상충 정보 (간략)

### Takeaway
이번 조사에서 기존 목록을 보충할 만한 사실 몇 가지가 나왔다. AhnLab ASTx 데몬은 `ps`에 가짜 경로를 보이고 숨김 폴더를 만든다. CrossWeb EX 제작사 제거 앱에는 경로 오타가 있다. AnySign4PC는 Firefox 설정을 바꾸고, 제거 앱을 postinstall에서 만든다. IPinside는 앱을 열어 스스로 지우는 방식이 공식 안내다.

### Cited Findings
- ASTx root 데몬의 plist는 `Program=/Applications/AhnLab/ASTx/astxd`인데 `ProgramArguments[0]=/tmp/astxd`다. 그래서 `ps`와 활성 상태 보기에는 존재하지 않는 `/tmp/astxd`가 보인다. 설치 프로그램은 숨김 폴더 `/Library/Application Support/ahnlab/.{0D02314D-EC55-4D53-95FD-41183118B518}`를 만들고, 이 폴더는 남는다. ASTxRoot2의 SHA-1은 `E6E5C1EB1E19E4F89A0C37DDCDA50C8B6EDDDD8F`이며, 제작사 제거 앱이 이 지문으로 인증서를 지운다. 제거 후 pkg 기록 3개(`com.ahnlab.astxagent.pkg`, `com.ahnlab.astxd.pkg`, `com.ahnlab.astx.AhnLab.pkg`)는 남는다. — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md); [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md); [Registry.swift](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift)
- CrossWeb EX 제작사 제거 스크립트는 `NaviteMessagingHosts`로 오타가 나 있어 Firefox 매니페스트 `kr.co.iniline.crosswebex.firefox.json`이 남는다. localhost 인증서는 빈 해시로 `security delete-certificate`를 호출해 지워지지 않는다(VM 확인). — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- IPinside: 우리은행 공식 맥 제거 안내는 `/Applications/IPinside.app`을 열어 확인하고 암호를 넣는 방식이다(별도 제거 앱 없음). — [GuraKilla uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)
- AnySign4PC postinstall은 모든 사용자의 Firefox `prefs.js`에 `security.enterprise_roots.enabled=true`를 추가한다. 이 설정은 아무 제거 프로그램도 되돌리지 않는다. `Uninstaller_AnySign4PC.app`은 postinstall이 만드는 파일이라 pkg 기록에 없다. — [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md); [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)

### Inferences
- `/tmp/astxd`처럼 argv[0]이 위조된 프로세스는 이름이나 경로로 프로세스를 찾는 로직(`pgrep`, `ps` 파싱)에서 빠질 수 있다. 실제 경로(`proc_pidpath`)로 확인해야 한다(c).

### Gaps
- 위 내용은 모두 GuraKilla 한 곳의 기록이다(b). 기존 구라청소기 목록과 다른 점이 있으면 실제 맥에서 다시 확인해야 한다.
