# 가상 맥 실측: 지금 목록은 다른 맥에서 CrossWeb EX 인증서를 놓치고, 다섯 제품이 파일 아닌 설정을 바꾼다

2026-12-08 새벽에 macOS 27.2 가상 맥 9대(제품마다 새 복제본)에 보안 프로그램 8종을 실제로 설치하고, 설치 전·설치 직후·재시동 뒤 상태를 비교했다. 측정한 제품은 기존 목록의 ASTx·CrossWeb EX·AnySign과 새 후보인 Veraport·Delfino·TouchEn nxKey(+CrossEX)·nProtect·MarkAny다. 결론은 다섯 가지다.

1. **CrossWeb EX 루트 인증서는 설치마다 새로 만들어진다.** 지금 목록은 개발 맥에서 나온 SHA-1(`D7E9ECDC…`) 하나로 찾기 때문에 다른 사람 맥에서는 이 인증서를 못 찾는다. ASTxLocalCA·VERAPORT-CA·DELFINO-CA·CrossEXService RootCA·INCA G3도 모두 생성형이다. 생성형은 "DN 전체 일치 + 자체 서명"으로만 잡을 수 있다.
2. **지금 브랜치(fix/astx-shared-folders)의 ASTx 수정이 ASTx 데이터 폴더를 놓친다.** cf98537은 공용 `ahnlab` 폴더 대신 `/Library/Application Support/AhnLab/ASTx`를 지우게 바꿨지만, 실제 설치본에는 그 경로가 없다. ASTx가 데이터를 쓰는 곳은 숨은 폴더 `/Library/Application Support/ahnlab/.{0D02314D-EC55-4D53-95FD-41183118B518}`이고, 지금 목록으로는 남는다.
3. **측정한 8종 중 다섯 제품이 파일이 아닌 시스템 설정을 바꾼다.** 프록시 예외 목록(ASTx·Veraport·AnySign, 메인 맥 기록상 IPinside도), macOS 방화벽 앱 예외(ASTx), 기존 폴더 소유자(nxKey `/Library/Google`), 사용자 기본 앱 설정 파일(MarkAny)이다. 파일 삭제로는 되돌릴 수 없고, 지금 앱은 이것을 다루지 않는다. 메인 맥에도 2026-12-06 제거 이후 이 흔적이 그대로 남아 있다.
4. **기존 목록에서 빠진 흔적이 실측으로 확인됐다.** AnySign LaunchDaemon, CrossWeb EX의 브라우저 연결 파일·지원 폴더·프레임워크, 세 제품의 영수증이다. CrossWeb EX 흔적 일부는 메인 맥에도 남아 있다.
5. **화면 설치기로 깔면 6개 제품 모두 관리자 신뢰가 실제로 생긴다.** macOS 27은 root 스크립트의 신뢰 변경을 사용자 확인 없이 막는다. 그래서 밤사이 SSH 설치에서는 이 단계가 모두 실패했다. 오전에 화면 설치기로 다시 설치했고, 설치 비밀번호와 별도로 신뢰 비밀번호 창이 떠서 입력하자 ASTx·CrossWeb EX·AnySign·Veraport·Delfino·nxKey 모두 신뢰가 생겼다(8장). 사용자 신뢰는 하나도 없었다.

제품별 상세는 `2026-12-08-vm-measurement/` 폴더에 있다. 측정 스크립트도 `2026-12-08-vm-measurement/tools/`에 있다.

## 0. 방법과 한계

- **환경**: Tart 2.42.0. 기준 이미지는 `ghcr.io/cirruslabs/macos-golden-gate-vanilla:27.2`(digest `sha256:b35695ce…a873`, 애플 IPSW 27.2 26B123로 공개 레시피에 따라 만든 이미지)다. 여기에 Rosetta를 설치하고 Gatekeeper를 다시 켠 상태를 원본으로 삼았다. 제품마다 원본을 복제해 따로 측정했다.
- **기록 항목**: `/Applications`·`/Library`·`/Users`·`/usr/local`·`/opt`·`/private/etc`·`/private/var/root`·영수증 폴더의 파일 목록과 ctime 변경 목록, launchd(system·gui), 영수증, 시스템·로그인 키체인 인증서(SHA-1, PEM), 관리자·사용자 신뢰 설정, 시스템 확장, 적재된 커널 확장, 대기 포트, 백그라운드 항목(sfltool), 프로필, `/etc/hosts`, 프록시 설정(서비스별 예외 목록), 방화벽 앱 목록, 프로세스. 방화벽과 프록시 항목은 ASTx 측정 중에 발견해서 추가했다. 그래서 ASTx의 설치 전 기록에는 프록시 항목이 없지만, 기본값(`*.local`, `169.254/16`)은 같은 원본의 다른 측정에서 확인했다.
- **설치 방식**: SSH로 `sudo installer`를 실행했다. 이 때문에 생긴 차이가 셋 있다.
  - 관리자·사용자 신뢰 추가는 모두 `The authorization was denied since no user interaction was possible.`로 실패했다.
  - 설치 스크립트가 `$USER`·`$SUDO_USER`로 사용자를 정하는 제품(ASTx 에이전트, nProtect 키체인 처리)은 root로 처리되었다.
  - 사용자 쪽 LaunchAgent는 재시동 뒤에야 정상적으로 gui 영역에 올라왔다. 그래서 모든 제품을 재시동한 뒤 한 번 더 기록했다.
- **설치 파일 출처**: ASTx·TouchEn nxKey·nProtect는 조사 노트에 있던 제작사 주소다. Veraport·Delfino(KB), CrossWeb EX(신한), AnySign(소프트포럼)은 GuraKilla `research/products.json`에 적힌 은행·제작사 도메인 주소다. MarkAny는 건강보험 EDI 설치 페이지(`install_pc.jsp`)에 적힌 주소다. 모든 pkg가 제작사 Developer ID Installer로 서명되고 애플 공증을 받은 것을 확인했다.
- **측정하지 못한 것**:
  - IPinside, MagicLine4NX, TouchEn nxWeb: 받을 수 있는 주소를 찾지 못했다. nxWeb은 건강보험 주소가 오류 페이지로 넘어간다.
  - 파이어폭스 NSS DB 변경: 가상 맥에 파이어폭스가 없다.
  - nxKey 커널 확장 적재, nProtect 시스템 확장 활성화: 사람의 승인이 필요하다.
  - 제작사 제거 앱: ASTx 제거 앱은 GUI로만 동작했다.

## 1. 지금 목록 4종에서 고칠 것

| 제품 | 문제 | 근거 | 제안 |
|---|---|---|---|
| CrossWeb EX | 루트 인증서를 고정 SHA-1(`D7E9ECDC…2F45`)로 찾는다. 실제로는 설치마다 생성된다(`.res/CertGen`, notBefore = 설치일 0시, 10년). | 가상 맥 SHA-1 `1F49B983…1F94` ≠ 목록 값 | `CN=Initech Root Authority - CrossWeb EX, OU=PKI_DEV, O=INITECH, C=kr` + 자체 서명으로 바꾼다. leaf `CN=localhost`는 issuer 규칙(설계 5.2.1)으로 잡는다. |
| CrossWeb EX | 빠진 경로: `/Library/Application Support/iniLINE/CrossWebEX`, `/Library/Application Support/iniLINE/CrossEX/crosswebex`, `/Library/Frameworks/CrossWebEXFramework.framework`, 크롬·파이어폭스 `NativeMessagingHosts/kr.co.iniline.crosswebex*.json`. 영수증 `kr.co.initech.pkg.CrossWebEX` | 실측. 메인 맥에도 남아 있음(2장) | 목록에 추가한다. `iniLINE/CrossEX`는 TouchEn nxKey의 CrossEX와 함께 쓰므로 하위 `crosswebex`만 지운다. |
| CrossWeb EX | 목록의 "추정" Label·프로세스 경로 | `com.initech.INISAFECrossWebEXSvc`, `…/INISAFECrossWebEXSvc.app/Contents/MacOS/INISAFECrossWebEXSvc` 실측 일치 | 주석의 "추정"을 지운다. |
| ASTx | `/Library/Application Support/AhnLab/ASTx`는 설치본에 없다. 실제 데이터는 숨은 폴더 `ahnlab/.{0D02314D-…}`(amb.log, common.air, db.air, bak/)에 있다. | 실측. cf98537 이전에는 상위 폴더 삭제로 지워졌다. | 숨은 폴더를 정확한 경로로 추가할지 결정한다(5장 D4). |
| ASTx | 방화벽 앱 예외 `/Applications/AhnLab/ASTx/astxAgent.app` | postinstall `socketfilterfw --add`. 제작사 제거 프로그램 문자열에 `remove_app_socketfilterfw` | 5장 D2 |
| ASTx | 프록시 예외 `lx.astxsvc.com`(모든 네트워크 서비스) | 실측. 메인 맥에도 남아 있음 | 5장 D1 |
| ASTx | 일치 항목 | launchd 2개(Label `com.astx.firewall.Daemon`/`.Agent`), 영수증 3개(이 브랜치 abc91fc 값과 일치), ASTxLocalCA(`O=AhnLab ASTx, CN=ASTxLocalCA`, 자체 서명, 설치마다 생성, 10년), `~/Library/Application Support/AhnLab/ASTx` | 유지한다. |
| AnySign | LaunchDaemon 누락: `/Library/LaunchDaemons/com.softforum.anysign.plist`(Label `com.softforum.anysign`, `AnySign.ex`가 root로 실행) | 실측(조사 노트 지적 확인) | 목록에 추가한다. |
| AnySign | 영수증 `com.softforum.anysign4pc`. 새 루트 `CN=Hancom With Root Authority, OU=Research and development office, O=Hancom With Inc., C=KR`은 **고정** 인증서이고 SHA-1은 `D4E067B2944B7E098A5A7B4ABCADE95B4705435A`(2025-12-23~2045) | 실측 | SHA-1로 추가한다. |
| AnySign | root 홈 `/private/var/root/.AnySign4PC/`, `/private/var/root/.softforum/certstorage/`, `/private/var/root/.npki_pkcs11.cnf`. 프록시 예외 `localhost` | 실측 | 5장 D1·D3 |
| IPinside | 측정 못 함 | 메인 맥 프록시 예외에 `127.0.0.1:21300`(IPinside LWS 포트, 조사 노트 banks.md)이 남아 있음 | 설치 파일 주소를 찾으면 측정한다. |

## 2. 메인 맥에 남은 흔적 (2026-12-06 구라청소기 제거 이후)

읽기만 했고 아무것도 바꾸지 않았다.

| 흔적 | 위치 | 출처 |
|---|---|---|
| 프록시 예외 `lx.astxsvc.com` | USB LAN 3개, Thunderbolt 브리지, Wi-Fi, iPhone USB, NordVPN 2개 | ASTx |
| 프록시 예외 `127.0.0.1:21300` | 위와 같음(Thunderbolt 브리지 제외) | IPinside |
| 프록시 예외 `localhost` | Wi-Fi, iPhone USB | AnySign(가상 맥 실측과 같은 동작. AnySign 스크립트는 서비스 이름의 공백 때문에 일부 서비스만 처리한다) |
| `/Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json` | | CrossWeb EX |
| `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json` | | CrossWeb EX |
| `/Library/Application Support/iniLINE/CrossWebEX/`, `/Library/Application Support/iniLINE/CrossEX/crosswebex/` | | CrossWeb EX |

메인 맥의 `/Library/Google` 소유자는 정상(root)이다. 3장의 nxKey 버그는 이 맥과 관련이 없다.

## 3. 새 후보 실측 요약

| 제품 | 앱·지원 폴더 | launchd | 영수증 | 인증서 | 그 밖에 바꾸는 것 |
|---|---|---|---|---|---|
| Veraport G3 | `/Applications/Veraport`, **`~/.wizvera/`**(GuraKilla 레지스트리의 `/Library/Application Support/wizvera/veraport`는 없음) | `com.wizvera.veraport`(gui, plist는 앱 안을 가리키는 심볼릭 링크) | `com.wizvera.vp20handler` | `CN=VERAPORT-CA, O=WIZVERA, C=KR` 자체 서명 CA + `CN=127.0.0.1` leaf. 설치마다 생성, 20년. 신뢰 trustRoot/trustAsRoot | **프록시 예외 `127.0.0.1:16105` 추가. 이때 기존 항목을 한 덩어리로 합치는 버그**(`[*.local, 169.254/16]` → `["*.local 169.254/16", …]`). 파이어폭스를 종료하고 NSS DB를 고친 뒤 다시 실행. 포트 16105·16115 |
| Delfino G3 | `/Applications/Delfino`, `/Library/Application Support/wizvera/delfino/`, **`~/.delfino.conf`** | `com.wizvera.delfino`(gui, 심볼릭 링크) | `com.wizvera.delfino` | `CN=DELFINO-CA, O=WIZVERA, C=KR` + `CN=127.0.0.1` leaf. 설치마다 생성, 20년 | 파이어폭스 NSS DB. 포트 16107·16117 |
| TouchEn nxKey 1.0.0.20 (+CrossEX) | `/Applications/TouchEn nxKey`, `/Library/Application Support/raonsecure/TouchEn nxKey/`, `/Applications/CrossEX`, `/Library/Application Support/iniLINE/CrossEX/{crossex,touchenex}`, 커널 확장 `/Library/Extensions/TKVHD.kext`(미적재) | `com.raon.touchen.nxkey`(system), `com.raon.agent.touchen.nxkey`·`com.raon.touchen.UserAgent`(gui), `~/Library/LaunchAgents/kr.co.iniline.crossex-service.plist` | `com.raonsecure.pkg.nxkey`, **`kr.co.iniline.pkg.CrossEXPackage`, `kr.co.iniline.pkg.CrossEXServicePackage`** | `CN=iniLINE CrossEXService RootCA, O=iniLINE Co., Ltd., L=Seoul, ST=Seoul, C=KR` 자체 서명, **설치마다 생성**(조사 노트의 고정 "CrossEX RootCA2"와 다름), 20년 | **`/Library/Google` 전체 소유자를 UID 755로 바꾸는 버그**(`chown -R 755 root:wheel /Library/Google`). 애플 iCloud 암호 연결 링크도 포함된다. 크롬·파이어폭스 연결 파일, `/Library/Internet Plug-Ins/npraontouchenex.plugin` 심볼릭 링크. 포트 34581 |
| nProtect Online Security V1 | `/Applications/nProtect/nProtect Online Security V1`(부팅마다 GUID 이름 파일이 늘어남) | `com.nprotect.nosintgdmn`(system, `/Library/LaunchDaemons/com.nprotect.nosintgdmn.plist`: 조사 노트 추정 경로가 맞음), **`com.nprotect.nosmsgbox`**(gui, `/Library/LaunchAgents/com.nprotect.nosmsgbox.plist`) | 32개 전체 ID 확보(`nprotect-receipt-ids.txt`). 하위 pkg가 모두 `/tmp/nProtect/update`에 풀리므로 영수증의 파일 목록은 쓸 수 없다 | `CN=INCA Internet Co., Ltd. G3, OU=INCA Internet Co., Ltd. - For Authorized use only, O=INCA Internet Co., Ltd., C=KR`. **로그인 키체인, 유효 1년, 신뢰가 없으면 재시동마다 새로 만들어 교체** | 로그인하면 `nosmsgbox`가 G3에 사용자 신뢰를 걸려고 비밀번호 창을 띄운다(authd `com.apple.trust-settings.user`). 시스템 확장 `com.nprotect.nosfw`는 `nosmain.app` 안에 있고 이번에는 활성화 요청이 없었다. 커널 확장은 Darwin 13~19용이다 |
| MarkAny MaSafeViewer 1.0.4 | `/Applications/MaSafeViewer.app`, `/Applications/MDMBroker.app` | 없음 | `com.markany.pkg.MaSafeViewer` | 없음 | **사용자 LaunchServices 설정 파일에 `.mdm2` 처리 앱을 추가하고 그 파일 권한을 777로 바꿈.** 설치 파일은 2017년 서명이고 애플 공증이 없다. 조사 노트 B만 적은 `MarkAnyEPS`·`/Library/markany*`는 생기지 않음 |

## 4. 지금 앱이 다루지 못하는 흔적 유형

1. **프록시 예외 목록**(ASTx `lx.astxsvc.com`, Veraport `127.0.0.1:16105`, AnySign `localhost`, IPinside `127.0.0.1:21300`): 네트워크 서비스마다 저장되는 시스템 설정이다. 정확한 값 하나를 목록에서 빼는 방식이면 안전 규칙 2(정확한 대상만)와 맞는다. 다만 `localhost`는 사용자가 직접 넣었을 수도 있다.
2. **방화벽 앱 예외**(ASTx): `socketfilterfw --remove <정확한 앱 경로>`로 지울 수 있다.
3. **홈 폴더의 점 파일·점 폴더와 root 홈**: `~/.wizvera/`, `~/.delfino.conf`, `/private/var/root/.AnySign4PC/`, `/private/var/root/.softforum/`, `/private/var/root/.npki_pkcs11.cnf`. 지금 앱은 실행한 사용자 홈만 다룬다. root 홈은 범위 밖이다.
4. **설치마다 생성되는 인증서**: 대부분이 여기에 속한다. 고정 SHA-1로 잡을 수 있는 것은 AnySign의 Hancom With Root, ASTxRoot2 정도다. CA가 발급한 leaf(127.0.0.1, localhost)는 issuer 규칙이 필요하다(조사 노트 D1).
5. **기존 폴더·파일의 권한·소유자·내용 변경**(nxKey `/Library/Google` 소유자, MarkAny LaunchServices 설정 파일 777과 `.mdm2` 처리 앱 항목): 지워서 되돌릴 수 없다. 원래 값을 확실히 알 때만 복구할 수 있다.
6. **파이어폭스 NSS DB**(Veraport·Delfino·AnySign): 설계상 1차 범위 밖이다(README에 안내).
7. **공동인증서 폴더 생성**(CrossWeb EX가 `~/Library/Preferences/NPKI/KISA/`에 KISA 루트 2개를 복사): 안전 규칙 1을 그대로 유지한다. 지우지 않는다.

## 5. 결정할 것 (제안 포함)

> **2026-12-08 소유자 결정**(11장에서 구현·검증): D1 넣는다. Veraport가 합친 항목은 나눠서 되돌리고 내장 값만 뺀다. `localhost`는 AnySign의 다른 흔적이 있을 때만 뺀다. Veraport 값 `127.0.0.1:16105`는 Veraport가 목록에 없어 아직 다루지 않는다. D2 지운다. D3 설정(`.AnySign4PC`, `.npki_pkcs11.cnf`, CrossWeb EX의 root 설정 plist)만 지우고 `.softforum/certstorage`는 남긴다. D5 발급 인증서는 같은 실행에서 찾은 CA의 공개키로 서명이 검증될 때만 지운다(CLAUDE.md 규칙 5).

- **D1. 프록시 예외 정리 기능을 넣을까?** 주의: Veraport는 설치할 때 기존 항목을 공백으로 이어 한 덩어리로 만든다. 다른 제품 항목도 여기에 합쳐진다(8장). 그래서 Veraport가 깔린 적 있는 맥에서는 `lx.astxsvc.com`이 독립 항목으로 남지 않는다. 제안: 넣는다. 범위는 목록에 내장한 정확한 값(`lx.astxsvc.com`, `127.0.0.1:16105`, `127.0.0.1:21300`)을 모든 네트워크 서비스에서 빼는 것까지로 한다. `localhost`는 사용자 항목일 수 있으니 빼지 않는다. Veraport가 합쳐 놓은 `"*.local 169.254/16"` 항목은 원래 두 항목으로 되돌리지 않고 안내만 한다. 설계 문서 2장 목표에 "시스템 설정 되돌리기"를 추가해야 한다.
- **D2. ASTx 방화벽 예외를 지울까?** 제안: 지운다. 앱 경로가 정확히 일치하는 항목만 지운다.
- **D3. root 홈의 흔적을 지울까?** 제안: `/private/var/root/.AnySign4PC`와 `.npki_pkcs11.cnf`는 지운다. `.softforum/certstorage`는 `user/` 아래에 개인 키가 있는 저장소라 보류한다. 다른 사용자 인증서가 들어갈 수 있는 자리라서다.
- **D4. ASTx 숨은 폴더 `.{0D02314D-…}`를 지울까?** 제작사 제거 앱은 폴더와 `amb.log`·`common.air`를 남기고 `db.air`만 지웠다(9장). 그래서 다른 안랩 제품과 공용인 데이터로 본다. 제안: 폴더는 남긴다. 그러면 cf98537의 방향(공용 `ahnlab` 폴더를 건드리지 않음)이 맞다. 다만 목록의 `/Library/Application Support/AhnLab/ASTx`는 실제로 생기지 않는 경로라서 남겨도 해는 없지만 쓸모도 없다. `db.air` 두 파일을 정확한 경로로 지울지는 선택이다.
- **D5. 생성형 인증서 규칙**: CrossWeb EX를 DN + 자체 서명으로 바꾸는 것은 지금 규칙 5 안에서 할 수 있으니 바로 고치기를 제안한다. CA가 발급한 leaf(127.0.0.1, localhost)를 issuer로 매칭하는 규칙은 CLAUDE.md 규칙 5에 명시하기를 제안한다. 조건은 같은 실행에서 그 CA가 매칭됐을 때만 leaf를 지우는 것이다. Veraport·Delfino·CrossWeb EX 세 제품이 모두 이 구조다(조사 노트 D1과 같은 결정).
- **D6. nxKey `/Library/Google` 소유자**: 제안: 고치지 않는다. 탐지했을 때 안내만 한다. 원래 소유자를 확실히 알 수 없고, 그 안에 Google 업데이트 도구가 있기 때문이다.

## 6. 사람 손이 필요한 일

| # | 할 일 | 가상 맥 |
|---|---|---|
| 1 | ASTx 제작사 제거 앱(Uninstaller.app)을 GUI로 실행해 무엇이 남는지 본다(D4 근거) | gg-astx-vendor |
| 2 | ASTx를 GUI 설치기로 설치한다. 비밀번호를 입력해 ASTxLocalCA 관리자 신뢰가 생기는지, root 홈 `astxcfg.dat`가 GUI 설치에서도 생기는지 본다 | gg-base 복제 |
| 3 | 구라청소기로 ASTx를 지우는 시험(비밀번호 창, 신뢰가 있으면 확인 창) | gg-astx 복제 |
| 4 | nxKey 커널 확장 승인(시스템 설정 허용 + 복구 모드 보안 낮추기). 가상 맥에서 되는지 자체가 확인 대상이다 | gg-nxkey |
| 5 | CrossEXService·Veraport·Delfino·CrossWeb EX·AnySign 관리자 신뢰가 GUI 설치에서 생기는지(비밀번호 창) | gg-base 복제 |
| 6 | nProtect: 로그인 직후 뜨는 비밀번호 창 입력 → 신뢰가 생긴 뒤 G3 재생성이 멈추는지 | gg-nprotect |
| 7 | nProtect 시스템 확장 활성화(`nosmain.app` 실행 → 허용) | gg-nprotect |

## 7. 가상 맥과 메인 맥 정리 상태

- 가상 맥: gg-golden(받은 원본), gg-base(Rosetta+Gatekeeper), gg-astx, gg-astx-vendor, gg-nxkey, gg-nprotect, gg-veraport, gg-delfino, gg-crosswebex, gg-anysign, gg-markany. 모두 `~/.tart` 아래에 있고, 이 폴더는 타임머신에서 제외했다.
- 메인 맥에 생긴 것: `~/.tart`, `~/gura-vm-research`(측정 원자료·스크립트·시작 전 기록), Homebrew 저장소 `cirruslabs/cli`·`openai/tools`, 프로그램 tart·softnet, `~/.homebrew/trust.json`의 신뢰 항목 2개, Homebrew 다운로드 캐시, `/var/db/dhcpd_leases`의 가상 맥 주소 기록.
- 정리는 위 6장을 마친 뒤 한 번에 하고, `~/gura-vm-research/host-before`와 비교해 남은 것을 확인한다.

## 8. 오전 화면 설치 결과 (묶음 1)

gg-base를 복제한 가상 맥 하나(gg-gui)에 화면 설치기로 6개 제품을 차례로 설치했다. 설치 파일은 밤사이와 같다(SHA-256 일치). 상세는 `2026-12-08-vm-measurement/gui-install.md`에 있다.

| 제품 | 생긴 관리자 신뢰 |
|---|---|
| ASTx | ASTxLocalCA (trustRoot) |
| CrossWeb EX | Initech Root CA (trustRoot) + localhost leaf (trustAsRoot) |
| AnySign | Hancom With Root Authority `D4E067B2…435A` (trustRoot, 고정 인증서라 밤사이 값과 같음) |
| Veraport | VERAPORT-CA + 127.0.0.1 leaf (trustAsRoot) |
| Delfino | DELFINO-CA + 127.0.0.1 leaf (trustAsRoot) |
| TouchEn nxKey | iniLINE CrossEXService RootCA (trustRoot) |

- 신뢰를 걸 때마다 `com.apple.trust-settings.admin` 승인이 기록됐다. 사용자가 보기에는 설치 비밀번호와 별도로 비밀번호 창이 한 번 더 뜬다.
- 생성형 인증서의 SHA-1은 밤사이 측정본과 모두 달랐다. 설치마다 생성된다는 것이 다시 확인됐다.
- ASTx의 `astxcfg.dat`는 화면 설치에서는 사용자 홈에 생겼다. 밤사이 root 홈에 생긴 것은 SSH 설치 탓이다. 숨은 폴더 `ahnlab/.{0D02314D-…}`와 방화벽 예외는 화면 설치에서도 같다.
- **Veraport가 기존 프록시 예외를 한 문자열로 합쳤다.** 설치 전 `*.local` / `169.254/16` / `lx.astxsvc.com` / `localhost` 네 항목이 설치 후 `"*.local 169.254/16 lx.astxsvc.com localhost"` 한 항목과 `127.0.0.1:16105`가 됐다. 기본 항목까지 망가지는 버그이고, 정확한 값을 빼는 방식만으로는 정리할 수 없다(D1).

## 9. ASTx 제거 비교: 제작사 제거 앱 vs 구라청소기 (묶음 2)

묶음 1의 가상 맥(ASTx 신뢰까지 걸린 상태)에서 비교했다. A는 그 가상 맥에서 제작사 제거 앱(`Uninstaller.app`)을 실행했고, B는 복제본에서 지금 브랜치(11fb7cb)로 빌드한 구라청소기를 실행했다. 상세는 `2026-12-08-vm-measurement/astx-removal-compare.md`에 있다.

| 흔적 | 제작사 제거 앱 | 구라청소기 |
|---|---|---|
| 앱 폴더, 데몬·에이전트, 사용자 `astxcfg.dat` | 지움(빈 상위 `AhnLab` 폴더까지) | 지움(빈 상위 폴더 2개 남음) |
| ASTxLocalCA와 관리자 신뢰 | 지움 | 지움 |
| 숨은 폴더 `ahnlab/.{0D02314D-…}` | `db.air`만 지우고 폴더는 남김 | 손대지 않음 |
| 방화벽 예외 | 지움 | **남음** |
| 프록시 예외 `lx.astxsvc.com` | 지움(Veraport가 합친 항목도 나눔) | **남음** |
| 영수증 3개 | **남김** | 지움 |

- 구라청소기는 제작사 제거 앱보다 영수증을 더 지우고, 방화벽·프록시는 덜 지운다. 방화벽·프록시가 남는 것은 D1·D2 결정과 이어진다.
- 재시동하면 ASTx 데몬이 프록시 예외 목록을 다시 쓴다. 합쳐진 항목을 나누고 `lx.astxsvc.com`을 또 추가해서 중복이 생겼다. 그래서 프록시 정리는 ASTx 데몬을 멈춘 뒤에 해야 한다.

## 10. nProtect 화면 설치 (묶음 3)

새 복제본에 화면 설치기로 설치하고 재시동을 두 번 했다. 상세는 `2026-12-08-vm-measurement/nprotect-gui.md`에 있다.

- **G3 인증서 사용자 신뢰는 설치 중에 생긴다.** `nosmsgbox`가 `com.apple.trust-settings.user`를 요청하고, 설치 비밀번호와 별도로 비밀번호 창이 한 번 뜬다. 신뢰가 생긴 뒤에는 재시동해도 창이 뜨지 않고 G3도 다시 만들지 않는다. 밤사이 SSH 설치에서 재시동마다 G3를 새로 만든 것은 신뢰가 없었기 때문이다.
- **실행 파일이 모두 인텔 전용이다.** 제작사 제거 앱도 마찬가지다. macOS 27.2는 "macOS 28에서 열리지 않음" 알림을 띄운다. macOS 28에서는 nProtect도, 그 제거 앱도 실행되지 않을 것이다. 남은 파일과 인증서를 지울 다른 수단이 필요해진다는 점에서 구라청소기의 쓸모가 커진다.
- **dmg 안의 pkg에 제작사 쪽 격리 표시(Chrome)가 박혀 있다.** 이 가상 맥의 Gatekeeper는 이 표시가 있는 pkg를 공증본이어도 거부했다. 같은 표시를 붙인 AnySign pkg도 거부됐으니 가상 맥 쪽 동작일 수 있다. 실제 맥에서 그런지는 확인하지 않았다.
- **시스템 확장은 이번에도 활성화되지 않았다.** `nosmain`은 열어도 활성화를 요청하지 않는다. 은행 사이트에서 보호를 시작할 때 요청하는 것으로 보여 재현하지 않았다.

## 11. 새 구라청소기 검증 (묶음 4~6)

1·5장 결정(목록 보강, 발급 인증서 서명 검증, 방화벽·프록시 정리)을 구현한 앱을 가상 맥 세 곳에서 돌렸다. 사용자는 프로그램을 고르고 확인 창·비밀번호 창에 입력만 했다. 상세는 `2026-12-08-vm-measurement/verify-cleaner.md`에 있다.

| 가상 맥 | 지운 프로그램 | 결과 |
|---|---|---|
| gg-verify (gg-gui-cleaner 복제) | CrossWeb EX, AnySign | 목록 경로 14개, root 홈 설정 3개, 인증서 3개와 신뢰, 영수증 2개, 서비스·프로세스 모두 지움. 남겨야 할 것(`.softforum/certstorage`, nxKey와 함께 쓰는 `iniLINE/CrossEX`, NPKI, Veraport·Delfino·nxKey)은 그대로 |
| gg-verify-astx (gg-astx 복제, ASTx 실행 중) | ASTx | 방화벽 예외, 프록시 예외 `lx.astxsvc.com`, 앱·plist·사용자 폴더, ASTxLocalCA와 신뢰, 영수증 3개, 서비스 13개 모두 지움. 재시동 뒤에도 다시 생기지 않음 |
| gg-verify-merge (gg-gui-cleaner 복제) | ASTx, CrossWeb EX, IPinside, AnySign | 프록시 예외 `"*.local 169.254/16 lx.astxsvc.com localhost"`, `127.0.0.1:16105`, `lx.astxsvc.com`, `127.0.0.1:21300` → `*.local`, `169.254/16`, `127.0.0.1:16105`. 합쳐진 항목을 나누고 세 프로그램 값만 뺌 |

- **남은 것**: 사용자 launchd 설정의 `com.initech.INISAFECrossWebEXSvc => enabled` 한 줄(켜기/끄기 기록, 지우는 명령이 없음), 안랩 공용 숨은 폴더(설계대로 남김).
- **복제본을 부팅하면 지운 앱의 방화벽 예외가 사라졌다.** 묶음 2에서 예전 구라청소기가 앱만 지우고 남긴 `astxAgent.app` 예외가 다음 부팅에 없어졌다. macOS가 부팅 때 없는 앱의 항목을 정리하는 것으로 보인다(앱이 남아 있는 gg-astx 복제본에서는 예외가 유지됨).
- **gg-gui-cleaner 계열은 재시동 뒤 프록시 예외 목록이 빈 목록으로 바뀌어 있었다.** 원본과 같은 MAC 주소로 복제해도 같았다. 설정 파일은 묶음 2 다음 부팅 약 1분 뒤에 바뀌었고, 어느 프로그램이 썼는지는 찾지 못했다. 그래서 gg-verify-merge에서는 묶음 1에서 잰 상태를 `networksetup`으로 다시 넣고 시험했다.
- 가상 맥 안에서는 화면 캡처가 막혀 앱의 결과 화면은 기록하지 못했다. 판정은 지우기 전후 상태 기록으로 했다.

## 12. 실측 5개 제품 목록 추가 검증 (묶음 7)

Veraport, Delfino, TouchEn nxKey(TouchEn EX·CrossEX Service로 나눔), nProtect, MaSafeViewer를 목록에 넣은 앱을 설치 상태 복제본 세 곳에서 돌렸다. 삭제 범위는 `docs/removal-scope.md`에 있다. 상세 기록은 `2026-12-08-vm-measurement/verify-cleaner.md` 끝에 있다.

| 가상 맥 | 지운 프로그램 | 결과 |
|---|---|---|
| gg-verify-5 (gg-verify-merge 복제) | Veraport, Delfino, TouchEn nxKey, TouchEn EX, CrossEX Service | 목록 경로 27개(커널 확장 `TKVHD.kext`, `~/.wizvera`의 Veraport 파일 3개 포함), 인증서 5개(CA 3개 + 서명 검증으로 찾은 127.0.0.1 둘)와 관리자 신뢰, 영수증 5개, launchd 6개, 프로세스 7개 모두 지움. 프록시 예외는 `127.0.0.1:16105`만 빠지고 `*.local`, `169.254/16` 유지. 공용 상위 폴더(`~/.wizvera`, `wizvera`, `raonsecure`, `CrossEX` 둘), NPKI, 애플 암호 연결 파일은 그대로. `/Library/Google`은 UID 755 소유 그대로(안내만) |
| gg-verify-nprotect (gg-gui-nprotect 복제) | nProtect | 앱 폴더, LaunchDaemon, 영수증 32개, 데몬·nosmain 프로세스, 로그인 키체인 G3와 사용자 신뢰를 지움. **G3가 발급한 `INCA Internet Co., Ltd. PFS V2`(127.0.0.1·pfs.nprotect.com 서버 인증서)가 로그인 키체인에 함께 있었고, G3 공개키로 서명이 검증되어 함께 지워졌다.** 상위 `/Applications/nProtect`는 남김. 시스템 launchd 설정에 `com.nprotect.nosintgdmn => enabled` 한 줄이 남음(지우는 명령 없음). 화면 설치에서는 `com.nprotect.nosmsgbox.plist`가 생기지 않았다 |
| gg-verify-markany (gg-markany 복제) | MaSafeViewer | 앱 둘과 영수증을 지움. LaunchServices 설정 파일은 777 그대로(안내만) |

- 세 곳 모두 안내 문구가 검사 화면에 보였다(사용자 확인).
- nxKey를 깐 적 없는 가상 맥의 `/Library/Google`은 `root:wheel`이었다. nxKey가 소유자를 root에서 UID 755로 바꾼다는 것이 확인됐다.
- 지우기 전후 파일 비교에서 목록 밖으로 지워진 것은 Spotlight·Trial·XProtect 갱신 같은 macOS 자체 변경뿐이었다.

## 13. 홈택스 설치 파일 실측 (묶음 8)

홈택스 "프로그램 설치안내" 페이지의 맥 설치 파일 다섯 개를 밤사이와 같은 SSH 설치로 측정했다. 상세는 `2026-12-08-vm-measurement/hometax-batch.md`에 있다.

| 제품 | 결과 |
|---|---|
| IPinside LWS | 지금 목록에 없던 영수증 `com.interezen.IPinside`, 프록시 예외 `127.0.0.1:21400`, 예전 데몬 `com.nwsdeamond.launchd`, 설치 후 스크립트가 지문으로 지우는 예전 인증서 둘을 찾았다. `INTEREZEN CA`는 설치마다 openssl로 새로 만든다(목록의 DN 규칙과 맞음) |
| MagicLine4NX | 앱 폴더, LaunchAgent, 영수증, 고정 루트 Dreamsecurity ROOT CA(`0BAFEC00…`, fake-root 값과 같음). 예전 홈택스판 NTSMagicLineNP를 설치 전 스크립트가 지운다 |
| RAON K | 앱 폴더, LaunchAgent, 영수증(설치 도구 예시 ID `com.mygreatcompany.pkg.kuploadrelease`), 고정 루트 RAON K CA, **프록시 예외 10개** |
| NTSMagicXMLSecurityNP, NTSFileCryptNP | 2017년판, 서명 인증서 만료. 시스템 볼륨에 쓰려다 설치 실패. 지금 macOS에는 깔리지 않아 목록에서 뺐다 |

이어서 묶음 9로 두 설치 파일을 더 측정했다.

| 제품 | 결과 |
|---|---|
| AhnLab Online Security 방화벽(`aosfirewall.dmg`, KB손보 안내) | 2017-08 서명, 공증 없음. 지금 macOS에 설치되고 데몬 `com.aos.firewalld`(root)와 에이전트 `com.aos.firewallAgent`가 돈다. 설치 기록 5개, 웹 플러그인 `npaosmgr.plugin`. 인증서·프록시·방화벽 예외 변경 없음. 제작사 제거 앱이 지우는 사용자 홈 경로 둘도 목록에 넣었다 |
| MagicLine4NX 나라장터판(`MagicLine4NX_230913.pkg`) | 2023-07 서명. 경로·레이블·설치 기록·루트 인증서가 홈택스판과 같다. 따로 항목을 둘 필요가 없다 |

- 네 제품(IPinside 보강, MagicLine4NX, RAON K, AOS 방화벽)을 목록에 넣고 `docs/removal-scope.md`를 갱신했다. 제거 검증은 `verify-cleaner.md` 묶음 10에 적었다. 네 제품 모두 지워졌고, 명령줄로 설치한 AOS 에이전트가 시스템 영역에 올라가는 경우를 찾아 목록에 반영했다.

## 14. 하나은행 설치 파일 실측 (묶음 11·12)

하나은행 기업·개인 사이트의 보안 프로그램 설치 페이지에 적힌 맥 설치 파일을 같은 방식으로 측정했다. 상세는 `2026-12-08-vm-measurement/hana-batch.md`에 있다.

| 제품 | 결과 |
|---|---|
| KSCertRelay nx(라온시큐어) | 목록에 넣었다. 앱 폴더, `raonsecure/nxwirelesscert`, CrossEX 설정 `nxwirelesscert.json`, 설치 기록. CrossEX Service를 함께 설치하고, 2024판은 TouchEn EX까지 설치한다. 둘 다 기존 항목으로 잡힌다 |
| IPinside 예전판 3.0.0.19 | 지금 목록으로 모두 잡힌다(프록시 예외는 21300 하나) |
| 쿠콘 iSASService | 앱과 설치 기록뿐. 보안 프로그램은 아니지만 소유자가 범위를 필수 설치 프로그램으로 넓혀 목록에 넣었다. 설치 때 넣는 로그인 항목은 화면 안내 |
| XecureWeb, ePageSAFER 맥판 | 설치 파일 주소가 404 |

- 제거 검증: KSCertRelay nx 2024판(TouchEn EX·CrossEX Service 포함)을 구라청소기로 지웠다. 세 항목 모두 지워지고 공용 폴더는 남았다(`verify-cleaner.md` 묶음 13).

## 15. 우리은행 설치 파일 실측 (묶음 15)

우리은행 통합 설치 안내의 맥 설치 파일 둘을 측정했다. 상세는 `2026-12-08-vm-measurement/woori-batch.md`에 있다.

| 제품 | 결과 |
|---|---|
| IPinside LWS 3.0.0.23(2026-07 서명) | 지금 목록과 같다 |
| AhnLab Safe Transaction(2022-01 서명) | 목록에 없던 설치 기록 `com.ahnlab.astx.integrity.pkg`. 에이전트가 AOS 방화벽처럼 명령줄 설치에서 시스템 영역에 올라간다. 둘 다 목록에 반영하고, 에이전트 내리기를 가상 맥에서 두 경우 모두 확인했다 |


## 16. 증권사 설치 파일 실측 (묶음 16·17)

유안타증권의 SignKorea SKCertService 설치 파일을 화면 설치로 측정했다. pkg가 아니라 설치 앱이라, 가상 맥을 화면 있게 띄우고 데스크톱 앱의 computer use로 클릭했다(비밀번호는 소유자 입력). 상세는 `2026-12-08-vm-measurement/securities-batch.md`에 있다.

| 제품 | 결과 |
|---|---|
| SignKorea SKCertService 2.5.33(설치 앱 2024-02 서명) | 관리자 비밀번호 없이 사용자 권한으로 설치. 앱·사용자 폴더 셋·설치마다 만드는 루트(로그인 키체인, 사용자 신뢰)·로그인 항목. 공동인증서 폴더에 기관 루트 24개를 넣는다(지우지 않음). 목록에 넣고 가상 맥에서 제거 검증(`verify-cleaner.md` 묶음 17) |

## 17. 예전 판 비교 (묶음 18·19)

은행 사이트가 아직 내려주는 예전 판 다섯 개를 가상 맥 안에서 받아 풀어 보고, 목록에 없는 흔적이 나온 Veraport만 설치해 측정했다. 상세는 `2026-12-08-vm-measurement/old-versions.md`.

| 제품 | 결과 |
|---|---|
| Veraport G3 2022판(하나 기업), NPAPI 플러그인판(부산은행) | 목록에 없는 흔적: 설치 기록 3개, `/Library/Internet Plug-Ins/Veraport.plugin`, 모든 맥에 같은 고정 루트 `WIZVERA-CA-SHA2`와 127.0.0.1 인증서(시스템 키체인). 지금 판 설치 스크립트가 이 인증서를 못 지워 업그레이드한 맥에도 남는다. 목록에 넣고 제거 검증(`verify-cleaner.md` 묶음 19) |
| Delfino 2023판(하나 기업) | 경로·설치 기록은 목록과 같다. 고정 인증서는 Veraport 2022판과 같은 둘이라 Veraport 항목에서 지운다 |
| IPinside 3.0.0.12, iSASService 2.3.7(하나 기업) | 목록과 같다 |

## 18. 한국투자증권 Veraport 4.0.1.0 (묶음 20·21)

한국투자증권은 자동화 브라우저를 막아 소유자가 가상 맥 Safari로 직접 설치 안내까지 들어가 설치 파일을 받았다. 상세는 `2026-12-08-vm-measurement/securities-batch.md`.

| 제품 | 결과 |
|---|---|
| Veraport 4.0.1.0(2025-10 서명) | 설치 기록·LaunchAgent·인증서 이름·프록시 예외는 목록과 같다. 인증서 파일 폴더가 `~/.wizvera`에서 `/Library/Application Support/wizvera/veraport`로 바뀌어 이 폴더를 목록에 넣고 제거 검증(`verify-cleaner.md` 묶음 21) |
