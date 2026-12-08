# 가상 맥 실측: 지금 목록은 다른 맥에서 C∗o∗s∗eb EX 인증서를 놓치고, 다섯 제품이 파일 아닌 설정을 바꾼다

2026-12-08 새벽에 macOS 27.2 가상 맥 9대(제품마다 새 복제본)에 보안 프로그램 8종을 실제로 설치하고, 설치 전·설치 직후·재시동 뒤 상태를 비교했다. 측정한 제품은 기존 목록의 A∗∗x·C∗o∗s∗eb EX·An∗S∗∗n과 새 후보인 V∗∗ap∗rt·Del∗∗∗o·To∗∗∗En n∗K∗y(+Cro∗∗∗X)·nP∗o∗e∗t·M∗∗kA∗y다. 결론은 다섯 가지다.

1. **C∗o∗s∗eb EX 루트 인증서는 설치마다 새로 만들어진다.** 지금 목록은 개발 맥에서 나온 SHA-1(`D7E9ECDC…`) 하나로 찾기 때문에 다른 사람 맥에서는 이 인증서를 못 찾는다. A∗∗xLocalCA·V∗∗AP∗RT-CA·DEL∗∗∗O-CA·Cro∗∗∗XService RootCA·I∗∗A G3도 모두 생성형이다. 생성형은 "DN 전체 일치 + 자체 서명"으로만 잡을 수 있다.
2. **지금 브랜치(fix/a∗∗x-shared-folders)의 A∗∗x 수정이 A∗∗x 데이터 폴더를 놓친다.** cf98537은 공용 `ah∗l∗b` 폴더 대신 `/Library/Application Support/Ah∗L∗b/A∗∗x`를 지우게 바꿨지만, 실제 설치본에는 그 경로가 없다. A∗∗x가 데이터를 쓰는 곳은 숨은 폴더 `/Library/Application Support/ah∗l∗b/.{0D02314D-EC55-4D53-95FD-41183118B518}`이고, 지금 목록으로는 남는다.
3. **측정한 8종 중 다섯 제품이 파일이 아닌 시스템 설정을 바꾼다.** 프록시 예외 목록(A∗∗x·V∗∗ap∗rt·An∗S∗∗n, 메인 맥 기록상 IPin∗∗∗e도), macOS 방화벽 앱 예외(A∗∗x), 기존 폴더 소유자(n∗K∗y `/Library/Google`), 사용자 기본 앱 설정 파일(M∗∗kA∗y)이다. 파일 삭제로는 되돌릴 수 없고, 지금 앱은 이것을 다루지 않는다. 메인 맥에도 2026-12-06 제거 이후 이 흔적이 그대로 남아 있다.
4. **기존 목록에서 빠진 흔적이 실측으로 확인됐다.** An∗S∗∗n LaunchDaemon, C∗o∗s∗eb EX의 브라우저 연결 파일·지원 폴더·프레임워크, 세 제품의 영수증이다. C∗o∗s∗eb EX 흔적 일부는 메인 맥에도 남아 있다.
5. **화면 설치기로 깔면 6개 제품 모두 관리자 신뢰가 실제로 생긴다.** macOS 27은 root 스크립트의 신뢰 변경을 사용자 확인 없이 막는다. 그래서 밤사이 SSH 설치에서는 이 단계가 모두 실패했다. 오전에 화면 설치기로 다시 설치했고, 설치 비밀번호와 별도로 신뢰 비밀번호 창이 떠서 입력하자 A∗∗x·C∗o∗s∗eb EX·An∗S∗∗n·V∗∗ap∗rt·Del∗∗∗o·n∗K∗y 모두 신뢰가 생겼다(8장). 사용자 신뢰는 하나도 없었다.

제품별 상세는 `2026-12-08-vm-measurement/` 폴더에 있다. 측정 스크립트도 `2026-12-08-vm-measurement/tools/`에 있다.

## 0. 방법과 한계

- **환경**: Tart 2.42.0. 기준 이미지는 `ghcr.io/cirruslabs/macos-golden-gate-vanilla:27.2`(digest `sha256:b35695ce…a873`, 애플 IPSW 27.2 26B123로 공개 레시피에 따라 만든 이미지)다. 여기에 Rosetta를 설치하고 Gatekeeper를 다시 켠 상태를 원본으로 삼았다. 제품마다 원본을 복제해 따로 측정했다.
- **기록 항목**: `/Applications`·`/Library`·`/Users`·`/usr/local`·`/opt`·`/private/etc`·`/private/var/root`·영수증 폴더의 파일 목록과 ctime 변경 목록, launchd(system·gui), 영수증, 시스템·로그인 키체인 인증서(SHA-1, PEM), 관리자·사용자 신뢰 설정, 시스템 확장, 적재된 커널 확장, 대기 포트, 백그라운드 항목(sfltool), 프로필, `/etc/hosts`, 프록시 설정(서비스별 예외 목록), 방화벽 앱 목록, 프로세스. 방화벽과 프록시 항목은 A∗∗x 측정 중에 발견해서 추가했다. 그래서 A∗∗x의 설치 전 기록에는 프록시 항목이 없지만, 기본값(`*.local`, `169.254/16`)은 같은 원본의 다른 측정에서 확인했다.
- **설치 방식**: SSH로 `sudo installer`를 실행했다. 이 때문에 생긴 차이가 셋 있다.
  - 관리자·사용자 신뢰 추가는 모두 `The authorization was denied since no user interaction was possible.`로 실패했다.
  - 설치 스크립트가 `$USER`·`$SUDO_USER`로 사용자를 정하는 제품(A∗∗x 에이전트, nP∗o∗e∗t 키체인 처리)은 root로 처리되었다.
  - 사용자 쪽 LaunchAgent는 재시동 뒤에야 정상적으로 gui 영역에 올라왔다. 그래서 모든 제품을 재시동한 뒤 한 번 더 기록했다.
- **설치 파일 출처**: A∗∗x·To∗∗∗En n∗K∗y·nP∗o∗e∗t는 조사 노트에 있던 제작사 주소다. V∗∗ap∗rt·Del∗∗∗o(K∗), C∗o∗s∗eb EX(신∗), An∗S∗∗n(소프∗∗럼)은 GuraKilla `research/products.json`에 적힌 은행·제작사 도메인 주소다. M∗∗kA∗y는 건∗보험 EDI 설치 페이지(`install_pc.jsp`)에 적힌 주소다. 모든 pkg가 제작사 Developer ID Installer로 서명되고 애플 공증을 받은 것을 확인했다.
- **측정하지 못한 것**:
  - IPin∗∗∗e, Mag∗∗∗i∗e4NX, To∗∗∗En n∗∗eb: 받을 수 있는 주소를 찾지 못했다. n∗∗eb은 건∗보험 주소가 오류 페이지로 넘어간다.
  - 파이어폭스 NSS DB 변경: 가상 맥에 파이어폭스가 없다.
  - n∗K∗y 커널 확장 적재, nP∗o∗e∗t 시스템 확장 활성화: 사람의 승인이 필요하다.
  - 제작사 제거 앱: A∗∗x 제거 앱은 GUI로만 동작했다.

## 1. 지금 목록 4종에서 고칠 것

| 제품 | 문제 | 근거 | 제안 |
|---|---|---|---|
| C∗o∗s∗eb EX | 루트 인증서를 고정 SHA-1(`D7E9ECDC…2F45`)로 찾는다. 실제로는 설치마다 생성된다(`.res/CertGen`, notBefore = 설치일 0시, 10년). | 가상 맥 SHA-1 `1F49B983…1F94` ≠ 목록 값 | `CN=In∗∗∗ch Root Authority - C∗o∗s∗eb EX, OU=PKI_DEV, O=IN∗∗∗CH, C=kr` + 자체 서명으로 바꾼다. leaf `CN=localhost`는 issuer 규칙(설계 5.2.1)으로 잡는다. |
| C∗o∗s∗eb EX | 빠진 경로: `/Library/Application Support/i∗iL∗∗E/C∗o∗s∗ebEX`, `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/c∗o∗s∗ebex`, `/Library/Frameworks/C∗o∗s∗ebEXFramework.framework`, 크롬·파이어폭스 `NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex*.json`. 영수증 `kr.co.in∗∗∗ch.pkg.C∗o∗s∗ebEX` | 실측. 메인 맥에도 남아 있음(2장) | 목록에 추가한다. `i∗iL∗∗E/Cro∗∗∗X`는 To∗∗∗En n∗K∗y의 Cro∗∗∗X와 함께 쓰므로 하위 `c∗o∗s∗ebex`만 지운다. |
| C∗o∗s∗eb EX | 목록의 "추정" Label·프로세스 경로 | `com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc`, `…/IN∗S∗∗EC∗o∗s∗ebEXSvc.app/Contents/MacOS/IN∗S∗∗EC∗o∗s∗ebEXSvc` 실측 일치 | 주석의 "추정"을 지운다. |
| A∗∗x | `/Library/Application Support/Ah∗L∗b/A∗∗x`는 설치본에 없다. 실제 데이터는 숨은 폴더 `ah∗l∗b/.{0D02314D-…}`(amb.log, common.air, db.air, bak/)에 있다. | 실측. cf98537 이전에는 상위 폴더 삭제로 지워졌다. | 숨은 폴더를 정확한 경로로 추가할지 결정한다(5장 D4). |
| A∗∗x | 방화벽 앱 예외 `/Applications/Ah∗L∗b/A∗∗x/a∗∗xAgent.app` | postinstall `socketfilterfw --add`. 제작사 제거 프로그램 문자열에 `remove_app_socketfilterfw` | 5장 D2 |
| A∗∗x | 프록시 예외 `lx.a∗∗xsvc.com`(모든 네트워크 서비스) | 실측. 메인 맥에도 남아 있음 | 5장 D1 |
| A∗∗x | 일치 항목 | launchd 2개(Label `com.a∗∗x.firewall.Daemon`/`.Agent`), 영수증 3개(이 브랜치 abc91fc 값과 일치), A∗∗xLocalCA(`O=Ah∗L∗b A∗∗x, CN=A∗∗xLocalCA`, 자체 서명, 설치마다 생성, 10년), `~/Library/Application Support/Ah∗L∗b/A∗∗x` | 유지한다. |
| An∗S∗∗n | LaunchDaemon 누락: `/Library/LaunchDaemons/com.so∗t∗∗∗um.an∗s∗∗n.plist`(Label `com.so∗t∗∗∗um.an∗s∗∗n`, `An∗S∗∗n.ex`가 root로 실행) | 실측(조사 노트 지적 확인) | 목록에 추가한다. |
| An∗S∗∗n | 영수증 `com.so∗t∗∗∗um.an∗s∗∗n4pc`. 새 루트 `CN=H∗n∗om With Root Authority, OU=Research and development office, O=H∗n∗om With Inc., C=KR`은 **고정** 인증서이고 SHA-1은 `D4E067B2944B7E098A5A7B4ABCADE95B4705435A`(2025-12-23~2045) | 실측 | SHA-1로 추가한다. |
| An∗S∗∗n | root 홈 `/private/var/root/.An∗S∗∗n4PC/`, `/private/var/root/.so∗t∗∗∗um/certstorage/`, `/private/var/root/.npki_pkcs11.cnf`. 프록시 예외 `localhost` | 실측 | 5장 D1·D3 |
| IPin∗∗∗e | 측정 못 함 | 메인 맥 프록시 예외에 `127.0.0.1:21300`(IPin∗∗∗e LWS 포트, 조사 노트 banks.md)이 남아 있음 | 설치 파일 주소를 찾으면 측정한다. |

## 2. 메인 맥에 남은 흔적 (2026-12-06 구라청소기 제거 이후)

읽기만 했고 아무것도 바꾸지 않았다.

| 흔적 | 위치 | 출처 |
|---|---|---|
| 프록시 예외 `lx.a∗∗xsvc.com` | USB LAN 3개, Thunderbolt 브리지, Wi-Fi, iPhone USB, NordVPN 2개 | A∗∗x |
| 프록시 예외 `127.0.0.1:21300` | 위와 같음(Thunderbolt 브리지 제외) | IPin∗∗∗e |
| 프록시 예외 `localhost` | Wi-Fi, iPhone USB | An∗S∗∗n(가상 맥 실측과 같은 동작. An∗S∗∗n 스크립트는 서비스 이름의 공백 때문에 일부 서비스만 처리한다) |
| `/Library/Google/Chrome/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.json` | | C∗o∗s∗eb EX |
| `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.firefox.json` | | C∗o∗s∗eb EX |
| `/Library/Application Support/i∗iL∗∗E/C∗o∗s∗ebEX/`, `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/c∗o∗s∗ebex/` | | C∗o∗s∗eb EX |

메인 맥의 `/Library/Google` 소유자는 정상(root)이다. 3장의 n∗K∗y 버그는 이 맥과 관련이 없다.

## 3. 새 후보 실측 요약

| 제품 | 앱·지원 폴더 | launchd | 영수증 | 인증서 | 그 밖에 바꾸는 것 |
|---|---|---|---|---|---|
| V∗∗ap∗rt G3 | `/Applications/V∗∗ap∗rt`, **`~/.w∗z∗∗ra/`**(GuraKilla 레지스트리의 `/Library/Application Support/w∗z∗∗ra/v∗∗ap∗rt`는 없음) | `com.w∗z∗∗ra.v∗∗ap∗rt`(gui, plist는 앱 안을 가리키는 심볼릭 링크) | `com.w∗z∗∗ra.vp∗0ha∗∗l∗r` | `CN=V∗∗AP∗RT-CA, O=W∗Z∗∗RA, C=KR` 자체 서명 CA + `CN=127.0.0.1` leaf. 설치마다 생성, 20년. 신뢰 trustRoot/trustAsRoot | **프록시 예외 `127.0.0.1:16105` 추가. 이때 기존 항목을 한 덩어리로 합치는 버그**(`[*.local, 169.254/16]` → `["*.local 169.254/16", …]`). 파이어폭스를 종료하고 NSS DB를 고친 뒤 다시 실행. 포트 16105·16115 |
| Del∗∗∗o G3 | `/Applications/Del∗∗∗o`, `/Library/Application Support/w∗z∗∗ra/del∗∗∗o/`, **`~/.del∗∗∗o.conf`** | `com.w∗z∗∗ra.del∗∗∗o`(gui, 심볼릭 링크) | `com.w∗z∗∗ra.del∗∗∗o` | `CN=DEL∗∗∗O-CA, O=W∗Z∗∗RA, C=KR` + `CN=127.0.0.1` leaf. 설치마다 생성, 20년 | 파이어폭스 NSS DB. 포트 16107·16117 |
| To∗∗∗En n∗K∗y 1.0.0.20 (+Cro∗∗∗X) | `/Applications/To∗∗∗En n∗K∗y`, `/Library/Application Support/r∗∗nsecure/To∗∗∗En n∗K∗y/`, `/Applications/Cro∗∗∗X`, `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/{cro∗∗∗x,to∗∗∗enex}`, 커널 확장 `/Library/Extensions/T∗∗HD.kext`(미적재) | `com.r∗∗n.to∗∗∗en.n∗k∗y`(system), `com.r∗∗n.agent.to∗∗∗en.n∗k∗y`·`com.r∗∗n.to∗∗∗en.UserAgent`(gui), `~/Library/LaunchAgents/kr.co.i∗il∗∗e.cro∗∗∗x-service.plist` | `com.r∗∗nsecure.pkg.n∗k∗y`, **`kr.co.i∗il∗∗e.pkg.Cro∗∗∗XPackage`, `kr.co.i∗il∗∗e.pkg.Cro∗∗∗XServicePackage`** | `CN=i∗iL∗∗E Cro∗∗∗XService RootCA, O=i∗iL∗∗E Co., Ltd., L=Seoul, ST=Seoul, C=KR` 자체 서명, **설치마다 생성**(조사 노트의 고정 "Cro∗∗∗X RootCA2"와 다름), 20년 | **`/Library/Google` 전체 소유자를 UID 755로 바꾸는 버그**(`chown -R 755 root:wheel /Library/Google`). 애플 iCloud 암호 연결 링크도 포함된다. 크롬·파이어폭스 연결 파일, `/Library/Internet Plug-Ins/npr∗∗nto∗∗∗enex.plugin` 심볼릭 링크. 포트 34581 |
| nP∗o∗e∗t Online Security V1 | `/Applications/nP∗o∗e∗t/nP∗o∗e∗t Online Security V1`(부팅마다 GUID 이름 파일이 늘어남) | `com.np∗o∗e∗t.n∗s∗∗t∗∗mn`(system, `/Library/LaunchDaemons/com.np∗o∗e∗t.n∗s∗∗t∗∗mn.plist`: 조사 노트 추정 경로가 맞음), **`com.np∗o∗e∗t.n∗∗∗sg∗ox`**(gui, `/Library/LaunchAgents/com.np∗o∗e∗t.n∗∗∗sg∗ox.plist`) | 32개 전체 ID 확보(`np∗o∗e∗t-receipt-ids.txt`). 하위 pkg가 모두 `/tmp/nP∗o∗e∗t/update`에 풀리므로 영수증의 파일 목록은 쓸 수 없다 | `CN=I∗∗A Internet Co., Ltd. G3, OU=I∗∗A Internet Co., Ltd. - For Authorized use only, O=I∗∗A Internet Co., Ltd., C=KR`. **로그인 키체인, 유효 1년, 신뢰가 없으면 재시동마다 새로 만들어 교체** | 로그인하면 `n∗∗∗sg∗ox`가 G3에 사용자 신뢰를 걸려고 비밀번호 창을 띄운다(authd `com.apple.trust-settings.user`). 시스템 확장 `com.np∗o∗e∗t.no∗∗w`는 `no∗∗∗in.app` 안에 있고 이번에는 활성화 요청이 없었다. 커널 확장은 Darwin 13~19용이다 |
| M∗∗kA∗y M∗Sa∗eViewer 1.0.4 | `/Applications/M∗Sa∗eViewer.app`, `/Applications/M∗∗∗ro∗er.app` | 없음 | `com.m∗∗ka∗y.pkg.M∗Sa∗eViewer` | 없음 | **사용자 LaunchServices 설정 파일에 `.mdm2` 처리 앱을 추가하고 그 파일 권한을 777로 바꿈.** 설치 파일은 2017년 서명이고 애플 공증이 없다. 조사 노트 B만 적은 `M∗∗kA∗yEPS`·`/Library/m∗∗ka∗y*`는 생기지 않음 |

## 4. 지금 앱이 다루지 못하는 흔적 유형

1. **프록시 예외 목록**(A∗∗x `lx.a∗∗xsvc.com`, V∗∗ap∗rt `127.0.0.1:16105`, An∗S∗∗n `localhost`, IPin∗∗∗e `127.0.0.1:21300`): 네트워크 서비스마다 저장되는 시스템 설정이다. 정확한 값 하나를 목록에서 빼는 방식이면 안전 규칙 2(정확한 대상만)와 맞는다. 다만 `localhost`는 사용자가 직접 넣었을 수도 있다.
2. **방화벽 앱 예외**(A∗∗x): `socketfilterfw --remove <정확한 앱 경로>`로 지울 수 있다.
3. **홈 폴더의 점 파일·점 폴더와 root 홈**: `~/.w∗z∗∗ra/`, `~/.del∗∗∗o.conf`, `/private/var/root/.An∗S∗∗n4PC/`, `/private/var/root/.so∗t∗∗∗um/`, `/private/var/root/.npki_pkcs11.cnf`. 지금 앱은 실행한 사용자 홈만 다룬다. root 홈은 범위 밖이다.
4. **설치마다 생성되는 인증서**: 대부분이 여기에 속한다. 고정 SHA-1로 잡을 수 있는 것은 An∗S∗∗n의 H∗n∗om With Root, A∗∗xRoot2 정도다. CA가 발급한 leaf(127.0.0.1, localhost)는 issuer 규칙이 필요하다(조사 노트 D1).
5. **기존 폴더·파일의 권한·소유자·내용 변경**(n∗K∗y `/Library/Google` 소유자, M∗∗kA∗y LaunchServices 설정 파일 777과 `.mdm2` 처리 앱 항목): 지워서 되돌릴 수 없다. 원래 값을 확실히 알 때만 복구할 수 있다.
6. **파이어폭스 NSS DB**(V∗∗ap∗rt·Del∗∗∗o·An∗S∗∗n): 설계상 1차 범위 밖이다(README에 안내).
7. **공동인증서 폴더 생성**(C∗o∗s∗eb EX가 `~/Library/Preferences/NPKI/KISA/`에 KISA 루트 2개를 복사): 안전 규칙 1을 그대로 유지한다. 지우지 않는다.

## 5. 결정할 것 (제안 포함)

> **2026-12-08 소유자 결정**(11장에서 구현·검증): D1 넣는다. V∗∗ap∗rt가 합친 항목은 나눠서 되돌리고 내장 값만 뺀다. `localhost`는 An∗S∗∗n의 다른 흔적이 있을 때만 뺀다. V∗∗ap∗rt 값 `127.0.0.1:16105`는 V∗∗ap∗rt가 목록에 없어 아직 다루지 않는다. D2 지운다. D3 설정(`.An∗S∗∗n4PC`, `.npki_pkcs11.cnf`, C∗o∗s∗eb EX의 root 설정 plist)만 지우고 `.so∗t∗∗∗um/certstorage`는 남긴다. D5 발급 인증서는 같은 실행에서 찾은 CA의 공개키로 서명이 검증될 때만 지운다(CLAUDE.md 규칙 5).

- **D1. 프록시 예외 정리 기능을 넣을까?** 주의: V∗∗ap∗rt는 설치할 때 기존 항목을 공백으로 이어 한 덩어리로 만든다. 다른 제품 항목도 여기에 합쳐진다(8장). 그래서 V∗∗ap∗rt가 깔린 적 있는 맥에서는 `lx.a∗∗xsvc.com`이 독립 항목으로 남지 않는다. 제안: 넣는다. 범위는 목록에 내장한 정확한 값(`lx.a∗∗xsvc.com`, `127.0.0.1:16105`, `127.0.0.1:21300`)을 모든 네트워크 서비스에서 빼는 것까지로 한다. `localhost`는 사용자 항목일 수 있으니 빼지 않는다. V∗∗ap∗rt가 합쳐 놓은 `"*.local 169.254/16"` 항목은 원래 두 항목으로 되돌리지 않고 안내만 한다. 설계 문서 2장 목표에 "시스템 설정 되돌리기"를 추가해야 한다.
- **D2. A∗∗x 방화벽 예외를 지울까?** 제안: 지운다. 앱 경로가 정확히 일치하는 항목만 지운다.
- **D3. root 홈의 흔적을 지울까?** 제안: `/private/var/root/.An∗S∗∗n4PC`와 `.npki_pkcs11.cnf`는 지운다. `.so∗t∗∗∗um/certstorage`는 `user/` 아래에 개인 키가 있는 저장소라 보류한다. 다른 사용자 인증서가 들어갈 수 있는 자리라서다.
- **D4. A∗∗x 숨은 폴더 `.{0D02314D-…}`를 지울까?** 제작사 제거 앱은 폴더와 `amb.log`·`common.air`를 남기고 `db.air`만 지웠다(9장). 그래서 다른 안∗ 제품과 공용인 데이터로 본다. 제안: 폴더는 남긴다. 그러면 cf98537의 방향(공용 `ah∗l∗b` 폴더를 건드리지 않음)이 맞다. 다만 목록의 `/Library/Application Support/Ah∗L∗b/A∗∗x`는 실제로 생기지 않는 경로라서 남겨도 해는 없지만 쓸모도 없다. `db.air` 두 파일을 정확한 경로로 지울지는 선택이다.
- **D5. 생성형 인증서 규칙**: C∗o∗s∗eb EX를 DN + 자체 서명으로 바꾸는 것은 지금 규칙 5 안에서 할 수 있으니 바로 고치기를 제안한다. CA가 발급한 leaf(127.0.0.1, localhost)를 issuer로 매칭하는 규칙은 CLAUDE.md 규칙 5에 명시하기를 제안한다. 조건은 같은 실행에서 그 CA가 매칭됐을 때만 leaf를 지우는 것이다. V∗∗ap∗rt·Del∗∗∗o·C∗o∗s∗eb EX 세 제품이 모두 이 구조다(조사 노트 D1과 같은 결정).
- **D6. n∗K∗y `/Library/Google` 소유자**: 제안: 고치지 않는다. 탐지했을 때 안내만 한다. 원래 소유자를 확실히 알 수 없고, 그 안에 Google 업데이트 도구가 있기 때문이다.

## 6. 사람 손이 필요한 일

| # | 할 일 | 가상 맥 |
|---|---|---|
| 1 | A∗∗x 제작사 제거 앱(Uninstaller.app)을 GUI로 실행해 무엇이 남는지 본다(D4 근거) | gg-a∗∗x-vendor |
| 2 | A∗∗x를 GUI 설치기로 설치한다. 비밀번호를 입력해 A∗∗xLocalCA 관리자 신뢰가 생기는지, root 홈 `a∗∗xcfg.dat`가 GUI 설치에서도 생기는지 본다 | gg-base 복제 |
| 3 | 구라청소기로 A∗∗x를 지우는 시험(비밀번호 창, 신뢰가 있으면 확인 창) | gg-a∗∗x 복제 |
| 4 | n∗K∗y 커널 확장 승인(시스템 설정 허용 + 복구 모드 보안 낮추기). 가상 맥에서 되는지 자체가 확인 대상이다 | gg-n∗k∗y |
| 5 | Cro∗∗∗XService·V∗∗ap∗rt·Del∗∗∗o·C∗o∗s∗eb EX·An∗S∗∗n 관리자 신뢰가 GUI 설치에서 생기는지(비밀번호 창) | gg-base 복제 |
| 6 | nP∗o∗e∗t: 로그인 직후 뜨는 비밀번호 창 입력 → 신뢰가 생긴 뒤 G3 재생성이 멈추는지 | gg-np∗o∗e∗t |
| 7 | nP∗o∗e∗t 시스템 확장 활성화(`no∗∗∗in.app` 실행 → 허용) | gg-np∗o∗e∗t |

## 7. 가상 맥과 메인 맥 정리 상태

- 가상 맥: gg-golden(받은 원본), gg-base(Rosetta+Gatekeeper), gg-a∗∗x, gg-a∗∗x-vendor, gg-n∗k∗y, gg-np∗o∗e∗t, gg-v∗∗ap∗rt, gg-del∗∗∗o, gg-c∗o∗s∗ebex, gg-an∗s∗∗n, gg-m∗∗ka∗y. 모두 `~/.tart` 아래에 있고, 이 폴더는 타임머신에서 제외했다.
- 메인 맥에 생긴 것: `~/.tart`, `~/gura-vm-research`(측정 원자료·스크립트·시작 전 기록), Homebrew 저장소 `cirruslabs/cli`·`openai/tools`, 프로그램 tart·softnet, `~/.homebrew/trust.json`의 신뢰 항목 2개, Homebrew 다운로드 캐시, `/var/db/dhcpd_leases`의 가상 맥 주소 기록.
- 정리는 위 6장을 마친 뒤 한 번에 하고, `~/gura-vm-research/host-before`와 비교해 남은 것을 확인한다.

## 8. 오전 화면 설치 결과 (묶음 1)

gg-base를 복제한 가상 맥 하나(gg-gui)에 화면 설치기로 6개 제품을 차례로 설치했다. 설치 파일은 밤사이와 같다(SHA-256 일치). 상세는 `2026-12-08-vm-measurement/gui-install.md`에 있다.

| 제품 | 생긴 관리자 신뢰 |
|---|---|
| A∗∗x | A∗∗xLocalCA (trustRoot) |
| C∗o∗s∗eb EX | In∗∗∗ch Root CA (trustRoot) + localhost leaf (trustAsRoot) |
| An∗S∗∗n | H∗n∗om With Root Authority `D4E067B2…435A` (trustRoot, 고정 인증서라 밤사이 값과 같음) |
| V∗∗ap∗rt | V∗∗AP∗RT-CA + 127.0.0.1 leaf (trustAsRoot) |
| Del∗∗∗o | DEL∗∗∗O-CA + 127.0.0.1 leaf (trustAsRoot) |
| To∗∗∗En n∗K∗y | i∗iL∗∗E Cro∗∗∗XService RootCA (trustRoot) |

- 신뢰를 걸 때마다 `com.apple.trust-settings.admin` 승인이 기록됐다. 사용자가 보기에는 설치 비밀번호와 별도로 비밀번호 창이 한 번 더 뜬다.
- 생성형 인증서의 SHA-1은 밤사이 측정본과 모두 달랐다. 설치마다 생성된다는 것이 다시 확인됐다.
- A∗∗x의 `a∗∗xcfg.dat`는 화면 설치에서는 사용자 홈에 생겼다. 밤사이 root 홈에 생긴 것은 SSH 설치 탓이다. 숨은 폴더 `ah∗l∗b/.{0D02314D-…}`와 방화벽 예외는 화면 설치에서도 같다.
- **V∗∗ap∗rt가 기존 프록시 예외를 한 문자열로 합쳤다.** 설치 전 `*.local` / `169.254/16` / `lx.a∗∗xsvc.com` / `localhost` 네 항목이 설치 후 `"*.local 169.254/16 lx.a∗∗xsvc.com localhost"` 한 항목과 `127.0.0.1:16105`가 됐다. 기본 항목까지 망가지는 버그이고, 정확한 값을 빼는 방식만으로는 정리할 수 없다(D1).

## 9. A∗∗x 제거 비교: 제작사 제거 앱 vs 구라청소기 (묶음 2)

묶음 1의 가상 맥(A∗∗x 신뢰까지 걸린 상태)에서 비교했다. A는 그 가상 맥에서 제작사 제거 앱(`Uninstaller.app`)을 실행했고, B는 복제본에서 지금 브랜치(11fb7cb)로 빌드한 구라청소기를 실행했다. 상세는 `2026-12-08-vm-measurement/a∗∗x-removal-compare.md`에 있다.

| 흔적 | 제작사 제거 앱 | 구라청소기 |
|---|---|---|
| 앱 폴더, 데몬·에이전트, 사용자 `a∗∗xcfg.dat` | 지움(빈 상위 `Ah∗L∗b` 폴더까지) | 지움(빈 상위 폴더 2개 남음) |
| A∗∗xLocalCA와 관리자 신뢰 | 지움 | 지움 |
| 숨은 폴더 `ah∗l∗b/.{0D02314D-…}` | `db.air`만 지우고 폴더는 남김 | 손대지 않음 |
| 방화벽 예외 | 지움 | **남음** |
| 프록시 예외 `lx.a∗∗xsvc.com` | 지움(V∗∗ap∗rt가 합친 항목도 나눔) | **남음** |
| 영수증 3개 | **남김** | 지움 |

- 구라청소기는 제작사 제거 앱보다 영수증을 더 지우고, 방화벽·프록시는 덜 지운다. 방화벽·프록시가 남는 것은 D1·D2 결정과 이어진다.
- 재시동하면 A∗∗x 데몬이 프록시 예외 목록을 다시 쓴다. 합쳐진 항목을 나누고 `lx.a∗∗xsvc.com`을 또 추가해서 중복이 생겼다. 그래서 프록시 정리는 A∗∗x 데몬을 멈춘 뒤에 해야 한다.

## 10. nP∗o∗e∗t 화면 설치 (묶음 3)

새 복제본에 화면 설치기로 설치하고 재시동을 두 번 했다. 상세는 `2026-12-08-vm-measurement/np∗o∗e∗t-gui.md`에 있다.

- **G3 인증서 사용자 신뢰는 설치 중에 생긴다.** `n∗∗∗sg∗ox`가 `com.apple.trust-settings.user`를 요청하고, 설치 비밀번호와 별도로 비밀번호 창이 한 번 뜬다. 신뢰가 생긴 뒤에는 재시동해도 창이 뜨지 않고 G3도 다시 만들지 않는다. 밤사이 SSH 설치에서 재시동마다 G3를 새로 만든 것은 신뢰가 없었기 때문이다.
- **실행 파일이 모두 인텔 전용이다.** 제작사 제거 앱도 마찬가지다. macOS 27.2는 "macOS 28에서 열리지 않음" 알림을 띄운다. macOS 28에서는 nP∗o∗e∗t도, 그 제거 앱도 실행되지 않을 것이다. 남은 파일과 인증서를 지울 다른 수단이 필요해진다는 점에서 구라청소기의 쓸모가 커진다.
- **dmg 안의 pkg에 제작사 쪽 격리 표시(Chrome)가 박혀 있다.** 이 가상 맥의 Gatekeeper는 이 표시가 있는 pkg를 공증본이어도 거부했다. 같은 표시를 붙인 An∗S∗∗n pkg도 거부됐으니 가상 맥 쪽 동작일 수 있다. 실제 맥에서 그런지는 확인하지 않았다.
- **시스템 확장은 이번에도 활성화되지 않았다.** `no∗∗∗in`은 열어도 활성화를 요청하지 않는다. 은행 사이트에서 보호를 시작할 때 요청하는 것으로 보여 재현하지 않았다.

## 11. 새 구라청소기 검증 (묶음 4~6)

1·5장 결정(목록 보강, 발급 인증서 서명 검증, 방화벽·프록시 정리)을 구현한 앱을 가상 맥 세 곳에서 돌렸다. 사용자는 프로그램을 고르고 확인 창·비밀번호 창에 입력만 했다. 상세는 `2026-12-08-vm-measurement/verify-cleaner.md`에 있다.

| 가상 맥 | 지운 프로그램 | 결과 |
|---|---|---|
| gg-verify (gg-gui-cleaner 복제) | C∗o∗s∗eb EX, An∗S∗∗n | 목록 경로 14개, root 홈 설정 3개, 인증서 3개와 신뢰, 영수증 2개, 서비스·프로세스 모두 지움. 남겨야 할 것(`.so∗t∗∗∗um/certstorage`, n∗K∗y와 함께 쓰는 `i∗iL∗∗E/Cro∗∗∗X`, NPKI, V∗∗ap∗rt·Del∗∗∗o·n∗K∗y)은 그대로 |
| gg-verify-a∗∗x (gg-a∗∗x 복제, A∗∗x 실행 중) | A∗∗x | 방화벽 예외, 프록시 예외 `lx.a∗∗xsvc.com`, 앱·plist·사용자 폴더, A∗∗xLocalCA와 신뢰, 영수증 3개, 서비스 13개 모두 지움. 재시동 뒤에도 다시 생기지 않음 |
| gg-verify-merge (gg-gui-cleaner 복제) | A∗∗x, C∗o∗s∗eb EX, IPin∗∗∗e, An∗S∗∗n | 프록시 예외 `"*.local 169.254/16 lx.a∗∗xsvc.com localhost"`, `127.0.0.1:16105`, `lx.a∗∗xsvc.com`, `127.0.0.1:21300` → `*.local`, `169.254/16`, `127.0.0.1:16105`. 합쳐진 항목을 나누고 세 프로그램 값만 뺌 |

- **남은 것**: 사용자 launchd 설정의 `com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc => enabled` 한 줄(켜기/끄기 기록, 지우는 명령이 없음), 안∗ 공용 숨은 폴더(설계대로 남김).
- **복제본을 부팅하면 지운 앱의 방화벽 예외가 사라졌다.** 묶음 2에서 예전 구라청소기가 앱만 지우고 남긴 `a∗∗xAgent.app` 예외가 다음 부팅에 없어졌다. macOS가 부팅 때 없는 앱의 항목을 정리하는 것으로 보인다(앱이 남아 있는 gg-a∗∗x 복제본에서는 예외가 유지됨).
- **gg-gui-cleaner 계열은 재시동 뒤 프록시 예외 목록이 빈 목록으로 바뀌어 있었다.** 원본과 같은 MAC 주소로 복제해도 같았다. 설정 파일은 묶음 2 다음 부팅 약 1분 뒤에 바뀌었고, 어느 프로그램이 썼는지는 찾지 못했다. 그래서 gg-verify-merge에서는 묶음 1에서 잰 상태를 `networksetup`으로 다시 넣고 시험했다.
- 가상 맥 안에서는 화면 캡처가 막혀 앱의 결과 화면은 기록하지 못했다. 판정은 지우기 전후 상태 기록으로 했다.

## 12. 실측 5개 제품 목록 추가 검증 (묶음 7)

V∗∗ap∗rt, Del∗∗∗o, To∗∗∗En n∗K∗y(To∗∗∗En EX·Cro∗∗∗X Service로 나눔), nP∗o∗e∗t, M∗Sa∗eViewer를 목록에 넣은 앱을 설치 상태 복제본 세 곳에서 돌렸다. 삭제 범위는 `docs/removal-scope.md`에 있다. 상세 기록은 `2026-12-08-vm-measurement/verify-cleaner.md` 끝에 있다.

| 가상 맥 | 지운 프로그램 | 결과 |
|---|---|---|
| gg-verify-5 (gg-verify-merge 복제) | V∗∗ap∗rt, Del∗∗∗o, To∗∗∗En n∗K∗y, To∗∗∗En EX, Cro∗∗∗X Service | 목록 경로 27개(커널 확장 `T∗∗HD.kext`, `~/.w∗z∗∗ra`의 V∗∗ap∗rt 파일 3개 포함), 인증서 5개(CA 3개 + 서명 검증으로 찾은 127.0.0.1 둘)와 관리자 신뢰, 영수증 5개, launchd 6개, 프로세스 7개 모두 지움. 프록시 예외는 `127.0.0.1:16105`만 빠지고 `*.local`, `169.254/16` 유지. 공용 상위 폴더(`~/.w∗z∗∗ra`, `w∗z∗∗ra`, `r∗∗nsecure`, `Cro∗∗∗X` 둘), NPKI, 애플 암호 연결 파일은 그대로. `/Library/Google`은 UID 755 소유 그대로(안내만) |
| gg-verify-np∗o∗e∗t (gg-gui-np∗o∗e∗t 복제) | nP∗o∗e∗t | 앱 폴더, LaunchDaemon, 영수증 32개, 데몬·no∗∗∗in 프로세스, 로그인 키체인 G3와 사용자 신뢰를 지움. **G3가 발급한 `I∗∗A Internet Co., Ltd. PF∗ V2`(127.0.0.1·pf∗.np∗o∗e∗t.com 서버 인증서)가 로그인 키체인에 함께 있었고, G3 공개키로 서명이 검증되어 함께 지워졌다.** 상위 `/Applications/nP∗o∗e∗t`는 남김. 시스템 launchd 설정에 `com.np∗o∗e∗t.n∗s∗∗t∗∗mn => enabled` 한 줄이 남음(지우는 명령 없음). 화면 설치에서는 `com.np∗o∗e∗t.n∗∗∗sg∗ox.plist`가 생기지 않았다 |
| gg-verify-m∗∗ka∗y (gg-m∗∗ka∗y 복제) | M∗Sa∗eViewer | 앱 둘과 영수증을 지움. LaunchServices 설정 파일은 777 그대로(안내만) |

- 세 곳 모두 안내 문구가 검사 화면에 보였다(사용자 확인).
- n∗K∗y를 깐 적 없는 가상 맥의 `/Library/Google`은 `root:wheel`이었다. n∗K∗y가 소유자를 root에서 UID 755로 바꾼다는 것이 확인됐다.
- 지우기 전후 파일 비교에서 목록 밖으로 지워진 것은 Spotlight·Trial·XProtect 갱신 같은 macOS 자체 변경뿐이었다.

## 13. 홈∗스 설치 파일 실측 (묶음 8)

홈∗스 "프로그램 설치안내" 페이지의 맥 설치 파일 다섯 개를 밤사이와 같은 SSH 설치로 측정했다. 상세는 `2026-12-08-vm-measurement/h∗m∗∗ax-batch.md`에 있다.

| 제품 | 결과 |
|---|---|
| IPin∗∗∗e LWS | 지금 목록에 없던 영수증 `com.i∗∗∗re∗en.IPin∗∗∗e`, 프록시 예외 `127.0.0.1:21400`, 예전 데몬 `com.n∗∗deamond.launchd`, 설치 후 스크립트가 지문으로 지우는 예전 인증서 둘을 찾았다. `I∗∗∗RE∗EN CA`는 설치마다 openssl로 새로 만든다(목록의 DN 규칙과 맞음) |
| Mag∗∗∗i∗e4NX | 앱 폴더, LaunchAgent, 영수증, 고정 루트 D∗∗∗mse∗urity ROOT CA(`0BAFEC00…`, fake-root 값과 같음). 예전 홈∗스판 NTSMag∗∗∗i∗eNP를 설치 전 스크립트가 지운다 |
| R∗∗N K | 앱 폴더, LaunchAgent, 영수증(설치 도구 예시 ID `com.mygreatcompany.pkg.k∗p∗∗adrelease`), 고정 루트 R∗∗N K CA, **프록시 예외 10개** |
| NTSM∗g∗c∗MLSecurityNP, N∗S∗∗∗eC∗∗ptNP | 2017년판, 서명 인증서 만료. 시스템 볼륨에 쓰려다 설치 실패. 지금 macOS에는 깔리지 않아 목록에서 뺐다 |

이어서 묶음 9로 두 설치 파일을 더 측정했다.

| 제품 | 결과 |
|---|---|
| Ah∗L∗b Online Security 방화벽(`a∗s∗ire∗∗ll.dmg`, K∗손보 안내) | 2017-08 서명, 공증 없음. 지금 macOS에 설치되고 데몬 `com.ao∗.firewalld`(root)와 에이전트 `com.ao∗.firewallAgent`가 돈다. 설치 기록 5개, 웹 플러그인 `npa∗sm∗r.plugin`. 인증서·프록시·방화벽 예외 변경 없음. 제작사 제거 앱이 지우는 사용자 홈 경로 둘도 목록에 넣었다 |
| Mag∗∗∗i∗e4NX 나∗∗터판(`Mag∗∗∗i∗e4NX_230913.pkg`) | 2023-07 서명. 경로·레이블·설치 기록·루트 인증서가 홈∗스판과 같다. 따로 항목을 둘 필요가 없다 |

- 네 제품(IPin∗∗∗e 보강, Mag∗∗∗i∗e4NX, R∗∗N K, AO∗ 방화벽)을 목록에 넣고 `docs/removal-scope.md`를 갱신했다. 제거 검증은 `verify-cleaner.md` 묶음 10에 적었다. 네 제품 모두 지워졌고, 명령줄로 설치한 AO∗ 에이전트가 시스템 영역에 올라가는 경우를 찾아 목록에 반영했다.

## 14. 하∗은행 설치 파일 실측 (묶음 11·12)

하∗은행 기업·개인 사이트의 보안 프로그램 설치 페이지에 적힌 맥 설치 파일을 같은 방식으로 측정했다. 상세는 `2026-12-08-vm-measurement/h∗∗a-batch.md`에 있다.

| 제품 | 결과 |
|---|---|
| KSC∗∗∗∗elay nx(라∗시∗어) | 목록에 넣었다. 앱 폴더, `r∗∗nsecure/nx∗∗∗ele∗scert`, Cro∗∗∗X 설정 `nx∗∗∗ele∗scert.json`, 설치 기록. Cro∗∗∗X Service를 함께 설치하고, 2024판은 To∗∗∗En EX까지 설치한다. 둘 다 기존 항목으로 잡힌다 |
| IPin∗∗∗e 예전판 3.0.0.19 | 지금 목록으로 모두 잡힌다(프록시 예외는 21300 하나) |
| 쿠∗ i∗∗SService | 앱과 설치 기록뿐. 보안 프로그램은 아니지만 소유자가 범위를 필수 설치 프로그램으로 넓혀 목록에 넣었다. 설치 때 넣는 로그인 항목은 화면 안내 |
| Xec∗∗eWeb, ePa∗e∗A∗∗R 맥판 | 설치 파일 주소가 404 |

- 제거 검증: KSC∗∗∗∗elay nx 2024판(To∗∗∗En EX·Cro∗∗∗X Service 포함)을 구라청소기로 지웠다. 세 항목 모두 지워지고 공용 폴더는 남았다(`verify-cleaner.md` 묶음 13).

## 15. 우∗은행 설치 파일 실측 (묶음 15)

우∗은행 통합 설치 안내의 맥 설치 파일 둘을 측정했다. 상세는 `2026-12-08-vm-measurement/w∗o∗i-batch.md`에 있다.

| 제품 | 결과 |
|---|---|
| IPin∗∗∗e LWS 3.0.0.23(2026-07 서명) | 지금 목록과 같다 |
| Ah∗L∗b Safe Transaction(2022-01 서명) | 목록에 없던 설치 기록 `com.ah∗l∗b.a∗∗x.integrity.pkg`. 에이전트가 AO∗ 방화벽처럼 명령줄 설치에서 시스템 영역에 올라간다. 둘 다 목록에 반영하고, 에이전트 내리기를 가상 맥에서 두 경우 모두 확인했다 |


## 16. 증권사 설치 파일 실측 (묶음 16·17)

유안∗증권의 S∗g∗∗∗rea SK∗∗rtService 설치 파일을 화면 설치로 측정했다. pkg가 아니라 설치 앱이라, 가상 맥을 화면 있게 띄우고 데스크톱 앱의 computer use로 클릭했다(비밀번호는 소유자 입력). 상세는 `2026-12-08-vm-measurement/securities-batch.md`에 있다.

| 제품 | 결과 |
|---|---|
| S∗g∗∗∗rea SK∗∗rtService 2.5.33(설치 앱 2024-02 서명) | 관리자 비밀번호 없이 사용자 권한으로 설치. 앱·사용자 폴더 셋·설치마다 만드는 루트(로그인 키체인, 사용자 신뢰)·로그인 항목. 공동인증서 폴더에 기관 루트 24개를 넣는다(지우지 않음). 목록에 넣고 가상 맥에서 제거 검증(`verify-cleaner.md` 묶음 17) |

## 17. 예전 판 비교 (묶음 18·19)

은행 사이트가 아직 내려주는 예전 판 다섯 개를 가상 맥 안에서 받아 풀어 보고, 목록에 없는 흔적이 나온 V∗∗ap∗rt만 설치해 측정했다. 상세는 `2026-12-08-vm-measurement/old-versions.md`.

| 제품 | 결과 |
|---|---|
| V∗∗ap∗rt G3 2022판(하∗ 기업), NPAPI 플러그인판(부∗은행) | 목록에 없는 흔적: 설치 기록 3개, `/Library/Internet Plug-Ins/V∗∗ap∗rt.plugin`, 모든 맥에 같은 고정 루트 `W∗Z∗∗RA-CA-SHA2`와 127.0.0.1 인증서(시스템 키체인). 지금 판 설치 스크립트가 이 인증서를 못 지워 업그레이드한 맥에도 남는다. 목록에 넣고 제거 검증(`verify-cleaner.md` 묶음 19) |
| Del∗∗∗o 2023판(하∗ 기업) | 경로·설치 기록은 목록과 같다. 고정 인증서는 V∗∗ap∗rt 2022판과 같은 둘이라 V∗∗ap∗rt 항목에서 지운다 |
| IPin∗∗∗e 3.0.0.12, i∗∗SService 2.3.7(하∗ 기업) | 목록과 같다 |

## 18. 한∗∗자증권 V∗∗ap∗rt 4.0.1.0 (묶음 20·21)

한∗∗자증권은 자동화 브라우저를 막아 소유자가 가상 맥 Safari로 직접 설치 안내까지 들어가 설치 파일을 받았다. 상세는 `2026-12-08-vm-measurement/securities-batch.md`.

| 제품 | 결과 |
|---|---|
| V∗∗ap∗rt 4.0.1.0(2025-10 서명) | 설치 기록·LaunchAgent·인증서 이름·프록시 예외는 목록과 같다. 인증서 파일 폴더가 `~/.w∗z∗∗ra`에서 `/Library/Application Support/w∗z∗∗ra/v∗∗ap∗rt`로 바뀌어 이 폴더를 목록에 넣고 제거 검증(`verify-cleaner.md` 묶음 21) |
