# 삭제 범위

구라청소기가 프로그램마다 무엇을 지우고, 무엇을 남기는지 적은 목록이다. 앱에 내장된 제거 목록(`Sources/GuraCleanerCore/Catalog.swift`)과 같은 내용이다.

- **목록을 고칠 때마다 이 문서도 함께 고친다.** 목록의 모든 값(launchd Label과 plist, 프로세스, 경로, 인증서, 설치 기록, 방화벽·프록시 예외)이 이 문서에 그대로 적혀 있는지 테스트(`CatalogTests.removalScopeDocumentListsEveryCatalogValue`)가 확인한다.
- 마지막 갱신: 2026-12-09 (KeySharp Biz, TouchEn nxFirewall 추가)

## 모든 프로그램에 공통인 규칙

- 아래 표에 적힌 **정확한 경로만** 지운다. 와일드카드나 폴더 탐색으로 찾은 것은 지우지 않는다. 실제로 있는 것만 화면에 보이고, 사용자가 고른 프로그램의 것만 지운다.
- `~`는 앱을 실행한 사용자의 홈 폴더다.
- **어떤 경우에도 지우지 않는 것**: `~/Library/Preferences/NPKI`(공동인증서), 홈 폴더 자체, `Library`·`Preferences`·`Keychains` 폴더 자체, `/Applications`·`/Library`·`/System`·`/usr` 같은 시스템 최상위 폴더, `/Volumes`.
- **다른 제품과 함께 쓰는 상위 폴더는 지우지 않는다.** 프로그램 고유의 하위 폴더만 지운다. 그래서 상위 폴더가 빈 채로 남을 수 있다.
- **인증서**: 고정 인증서는 SHA-1 지문으로, 설치마다 새로 만드는 인증서는 subject DN 전체 일치와 자체 서명으로 찾는다. 이렇게 찾은 CA가 발급한 인증서(`localhost`, `127.0.0.1` 등)는 issuer DN이 그 CA와 같고 그 CA의 공개키로 서명이 검증될 때만 함께 지운다. 인증서를 지우기 전에 관리자·사용자 신뢰 설정을 먼저 지운다(macOS 확인 창). 같은 이름의 개인 키는 지우지 않는다.
- **root 홈**(`/private/var/root`)의 경로는 사용자 권한으로 미리 확인할 수 없다. 같은 프로그램의 다른 흔적이 있을 때만 "있으면 지움"으로 넣는다.
- **프록시 예외**: 네트워크 서비스마다 목록을 한 번 다시 쓴다. Veraport가 합쳐 놓은 항목은 공백으로 나눈 뒤, 고른 프로그램의 값만 뺀다. 나머지 값은 그대로 둔다.
- 순서: 신뢰 설정 → launchd 서비스 내리기 → 프로세스 종료 → 방화벽 예외 → 파일·폴더 → 인증서 → 설치 기록(`pkgutil --forget`) → 프록시 예외.

## AhnLab Safe Transaction

안랩 · id `ahnlab-astx`

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.astx.firewall.Daemon`(시스템, `/Library/LaunchDaemons/com.ahnlab.astxd.plist`), `com.astx.firewall.Agent`(사용자, `/Library/LaunchAgents/com.ahnlab.astxagent.plist`. 명령줄로 설치하면 재시동 전까지 시스템 영역에 올라가 있어 두 영역에서 모두 내린다), `com.ahnlab.astx.astxUpdate`(시스템, plist는 앱 폴더 안) |
| 프로세스 | `/Applications/AhnLab/ASTx/astxd`, `/Applications/AhnLab/ASTx/astxAgent.app/Contents/MacOS/astxAgent` |
| 파일·폴더 | `/Applications/AhnLab/ASTx`, `/Library/LaunchDaemons/com.ahnlab.astxd.plist`, `/Library/LaunchAgents/com.ahnlab.astxagent.plist`, `/Library/Application Support/AhnLab/ASTx`, `~/Library/Application Support/AhnLab/ASTx` |
| 인증서 | `ASTxLocalCA`(O=AhnLab ASTx, 설치마다 생성)와 그 CA가 발급한 인증서, 예전 공용 루트 ASTxRoot2 `E6E5C1EB1E19E4F89A0C37DDCDA50C8B6EDDDD8F` |
| 설치 기록 | `com.ahnlab.astxagent.pkg`, `com.ahnlab.astxd.pkg`, `com.ahnlab.astx.AhnLab.pkg`, `com.ahnlab.astx.integrity.pkg`(우리은행 2022판) |
| 방화벽 예외 | `/Applications/AhnLab/ASTx/astxAgent.app` |
| 프록시 예외 | `lx.astxsvc.com` |

지우지 않는 것: 상위 `/Applications/AhnLab`, `/Library/Application Support/AhnLab`, `~/Library/Application Support/AhnLab`(V3 등 다른 안랩 제품과 공용), 안랩 공용 숨은 폴더 `/Library/Application Support/ahnlab/.{0D02314D-EC55-4D53-95FD-41183118B518}`.

## INISAFE CrossWeb EX

이니텍 · id `initech-crosswebex`

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.initech.INISAFECrossWebEXSvc`(사용자, `/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist`) |
| 프로세스 | `/Applications/CrossWebEX/INISAFECrossWebEXSvc.app/Contents/MacOS/INISAFECrossWebEXSvc` |
| 파일·폴더 | `/Applications/CrossWebEX`, `/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist`, `/Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin`, `/Library/Internet Plug-Ins/npinilinecrosswebex.plugin`, `/Library/Application Support/iniLINE/CrossWebEX`, `/Library/Application Support/iniLINE/CrossEX/crosswebex`, `/Library/Frameworks/CrossWebEXFramework.framework`, `/Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json`, `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json` |
| root 홈(있으면 지움) | `/private/var/root/Library/Preferences/initech.INISAFECrossWebEXSvc.plist` |
| 인증서 | `Initech Root Authority - CrossWeb EX`(OU=PKI_DEV, O=INITECH, C=kr, 설치마다 생성)와 그 CA가 발급한 `localhost` |
| 설치 기록 | `kr.co.initech.pkg.CrossWebEX` |

지우지 않는 것: 상위 `/Library/Application Support/iniLINE`, `/Library/Application Support/iniLINE/CrossEX`(TouchEn EX·CrossEX Service와 공용), 설치할 때 공동인증서 폴더에 복사한 KISA 루트(`~/Library/Preferences/NPKI` 안).
남는 것: 사용자 launchd 설정의 `com.initech.INISAFECrossWebEXSvc => enabled` 기록 한 줄(지우는 명령이 없다).

## IPinside

인터리젠 · id `interezen-ipinside`

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.interezen.nwsdaemon`(시스템, `/Library/LaunchDaemons/com.interezen.nwsdaemon.plist`), 예전 데몬 `com.nwsdeamond.launchd`(시스템, `/Library/LaunchDaemons/com.nwsdeamond.launchd.plist`, 설치 전 스크립트가 지우는 것) |
| 프로세스 | `/Applications/IPinside.app/Contents/MacOS/NWSDaemon`, `/Applications/IPinside.app/Contents/MacOS/IPinside` |
| 파일·폴더 | `/Applications/IPinside.app`, `/Library/LaunchDaemons/com.interezen.nwsdaemon.plist`, `/Library/LaunchDaemons/com.nwsdeamond.launchd.plist` |
| 인증서 | `INTEREZEN CA`(O=INTEREZEN, OU=INTEREZEN, L=SEOUL, ST=SEOUL, C=KR, 이메일 HJKIM@INTEREZEN.CO.KR, 설치마다 생성, 825일)와 그 CA가 발급한 인증서, 설치 후 스크립트가 지문으로 지우는 예전 인증서 `7A852FB3EC54541E4378F3B18DC96BA2FAE08065`(127.0.0.1)·`5EB9DDE604DDAC82CE7E1EB55099FE7C3FC7737D`(3.0.0.19의 CA) |
| 설치 기록 | `com.interezen.IPinside` |
| 프록시 예외 | `127.0.0.1:21300`, `127.0.0.1:21400` |

지우지 않는 것: 파이어폭스 인증서 저장소에 넣은 CA(측정하지 못했다).

## SoftForum (AnySign)

한컴위드(구 소프트포럼) · id `softforum-anysign`

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.softforum.anysign`(시스템, `/Library/LaunchDaemons/com.softforum.anysign.plist`) |
| 프로세스 | `/Applications/SoftForum/AnySign4PC.app/Contents/MacOS/AnySign.ex` |
| 파일·폴더 | `/Applications/SoftForum`, `/Library/LaunchDaemons/com.softforum.anysign.plist` |
| root 홈(있으면 지움) | `/private/var/root/.AnySign4PC`, `/private/var/root/.npki_pkcs11.cnf` |
| 인증서 | Softforum Application Root Authority `6249E16CCBA1F20770CF86EFC594501240574558`, Hancom Secure Root Authority `057B9535B8C2D165D65051D01228CACA4E35BC36`, Hancom With Root Authority `D4E067B2944B7E098A5A7B4ABCADE95B4705435A`(모두 고정) |
| 설치 기록 | `com.softforum.anysign4pc` |
| 프록시 예외 | `localhost`(사용자가 직접 넣었을 수도 있어 AnySign의 다른 흔적이 있을 때만 뺀다) |

지우지 않는 것: root 홈의 `/private/var/root/.softforum/certstorage`(인증서와 개인키가 들어 있다).

## Veraport G3

위즈베라 · id `wizvera-veraport`

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.wizvera.veraport`(사용자, `/Library/LaunchAgents/com.wizvera.veraport.plist`, 앱 안 plist를 가리키는 심볼릭 링크) |
| 프로세스 | `/Applications/Veraport/veraport.app/Contents/MacOS/veraport` |
| 파일·폴더 | `/Applications/Veraport`, `/Library/LaunchAgents/com.wizvera.veraport.plist`, `/Library/Internet Plug-Ins/Veraport.plugin`(예전 NPAPI 플러그인, 또는 G3 2022판이 만든 빈 파일), `/Library/Application Support/wizvera/veraport`(4.0.1.0의 인증서 파일 폴더), `~/.wizvera/veraport.crt`, `~/.wizvera/veraport.dat`, `~/.wizvera/veraport_ca.crt` |
| 인증서 | `VERAPORT-CA`(O=WIZVERA, C=KR, 설치마다 생성)와 그 CA가 발급한 `127.0.0.1`. 예전 판이 모든 맥에 같은 값으로 넣는 고정 루트 `WIZVERA-CA-SHA2` `9DE8690DAECF18B1A4ACD2B7CEE9B35FBBA2DDC4`와 그 CA가 발급한 `127.0.0.1` `4B5FC928A208F9FFFBB0367EC8B3D7F60101BEEB`(Delfino 2023판도 같은 둘을 넣는다. 이 항목에서 지운다) |
| 설치 기록 | `com.wizvera.vp20handler`, 예전 판 `com.wizvera.veraport.veraport.vp20handler.pkg`(G3 2022), `com.wizvera.veraport.veraport.Veraport.pkg`, `com.wizvera.veraport.veraport.Uninstaller.pkg`(NPAPI 플러그인판) |
| 프록시 예외 | `127.0.0.1:16105`(이 값을 넣을 때 기존 항목을 한 문자열로 합친다. 나눠서 되돌린다) |

지우지 않는 것: `~/.wizvera` 폴더 자체와 그 안의 다른 파일(다른 위즈베라 제품이 쓸 수 있다), 상위 `/Library/Application Support/wizvera`(Delfino 등과 공용), 파이어폭스 인증서 저장소에 넣은 CA(측정하지 못했다).

## WizIN-Delfino G3

위즈베라 · id `wizvera-delfino`

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.wizvera.delfino`(사용자, `/Library/LaunchAgents/com.wizvera.delfino.plist`, 심볼릭 링크) |
| 프로세스 | `/Applications/Delfino/delfino.app/Contents/MacOS/delfino` |
| 파일·폴더 | `/Applications/Delfino`, `/Library/LaunchAgents/com.wizvera.delfino.plist`, `/Library/Application Support/wizvera/delfino`, `~/.delfino.conf` |
| 인증서 | `DELFINO-CA`(O=WIZVERA, C=KR, 설치마다 생성)와 그 CA가 발급한 `127.0.0.1` |
| 설치 기록 | `com.wizvera.delfino` |

지우지 않는 것: 상위 `/Library/Application Support/wizvera`(다른 위즈베라 제품과 공용), 파이어폭스 인증서 저장소에 넣은 CA(측정하지 못했다). 예전 판(2023)이 넣는 고정 루트 `WIZVERA-CA-SHA2`와 그 `127.0.0.1` 인증서는 Veraport와 같은 인증서라 Veraport 항목에서 지운다.

## TouchEn nxKey

라온시큐어 · id `raon-touchen-nxkey`

TouchEn nxKey 설치 파일은 제작사 패키지 셋(TouchEn nxKey, TouchEn EX, CrossEX Service)을 설치한다. 패키지마다 제작사 제거 앱이 따로 있다. 뒤의 둘은 다른 TouchEn nx 제품도 쓰므로 구라청소기에서도 따로 고른다.

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.raon.touchen.nxkey`(시스템, `/Library/LaunchDaemons/com.raon.touchen.nxkey.plist`), `com.raon.agent.touchen.nxkey`(사용자, `/Library/LaunchAgents/com.raon.agent.touchen.nxkey.plist`), `com.raon.touchen.UserAgent`(사용자, `/Library/LaunchAgents/com.raon.touchen.UserAgent.plist`) |
| 프로세스 | `/Library/Application Support/raonsecure/TouchEn nxKey/TEK_Daemon`, `/Library/Application Support/raonsecure/TouchEn nxKey/TEK_UserAgent.app/Contents/MacOS/TEK_UserAgent` |
| 파일·폴더 | `/Applications/TouchEn nxKey`, `/Library/Application Support/raonsecure/TouchEn nxKey`, `/Library/Application Support/iniLINE/CrossEX/touchenex/nxkey.json`, `/Library/Extensions/TKVHD.kext`(커널 확장, 적재되지 않은 상태로 측정), `/Library/LaunchDaemons/com.raon.touchen.nxkey.plist`, `/Library/LaunchAgents/com.raon.agent.touchen.nxkey.plist`, `/Library/LaunchAgents/com.raon.touchen.UserAgent.plist` |
| 설치 기록 | `com.raonsecure.pkg.nxkey` |

지우지 않는 것: 상위 `/Library/Application Support/raonsecure`(다른 라온시큐어 제품과 공용).
**안내만 하는 것**: 설치할 때 `/Library/Google` 아래 모든 파일의 소유자를 root에서 755번 사용자로 바꾼다(설치 스크립트 버그, 애플 iCloud 암호 연결 파일과 크롬 업데이트 파일도 포함). 파일을 지워서는 되돌릴 수 없어 그대로 두고, 화면에 안내한다.

## TouchEn EX

라온시큐어(iniLINE CrossEX) · id `raon-touchenex`

TouchEn nx 제품이 브라우저와 연결할 때 쓰는 부품이다. 제작사 제거 앱은 `/Applications/CrossEX/touchenex/UnInstallCrossEX.app`이다.

| 종류 | 지우는 것 |
|---|---|
| 파일·폴더 | `/Applications/CrossEX/touchenex`, `/Library/Application Support/iniLINE/CrossEX/touchenex`, `/Library/Google/Chrome/NativeMessagingHosts/kr.co.raon.touchenex.json`, `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.raon.touchenex.firefox.json`, `/Library/Internet Plug-Ins/npraontouchenex.plugin`(심볼릭 링크) |
| 설치 기록 | `kr.co.iniline.pkg.CrossEXPackage` |

지우지 않는 것: 상위 `/Applications/CrossEX`, `/Library/Application Support/iniLINE/CrossEX`(CrossEX Service, CrossWeb EX와 공용), `/Library/Google` 폴더와 그 안의 애플·구글 파일.

## CrossEX Service

iniLINE · id `iniline-crossex-service`

TouchEn nx 제품이 쓰는 로컬 연결 서비스(127.0.0.1:34581)다. 제작사 제거 앱은 `/Applications/CrossEX/crossex/UnInstallCrossEXService.app`이다.

| 종류 | 지우는 것 |
|---|---|
| launchd | `kr.co.iniline.crossex-service`(사용자, `~/Library/LaunchAgents/kr.co.iniline.crossex-service.plist`) |
| 프로세스 | `/Library/Application Support/iniLINE/CrossEX/crossex/CrossEXService` |
| 파일·폴더 | `/Applications/CrossEX/crossex`, `/Library/Application Support/iniLINE/CrossEX/crossex`, `~/Library/LaunchAgents/kr.co.iniline.crossex-service.plist` |
| 인증서 | `iniLINE CrossEXService RootCA`(O=iniLINE Co., Ltd., L=Seoul, ST=Seoul, C=KR, 설치마다 생성)와 그 CA가 발급한 인증서, 예전 고정 루트 iniLINE CrossEX RootCA2 `DC2F16A0E1AF8FAF0D3E93EAC9ACA7315A409C79` |
| 설치 기록 | `kr.co.iniline.pkg.CrossEXServicePackage` |

지우지 않는 것: 상위 `/Applications/CrossEX`, `/Library/Application Support/iniLINE/CrossEX`. 제작사 제거 스크립트가 이름으로 지우는 `iniLINE CrossEX RootCA`(2 없는 것)는 지문을 몰라 다루지 않는다.

## nProtect Online Security V1

잉카인터넷 · id `inca-nprotect`

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.nprotect.nosintgdmn`(시스템, `/Library/LaunchDaemons/com.nprotect.nosintgdmn.plist`), `com.nprotect.nosmsgbox`(사용자, `/Library/LaunchAgents/com.nprotect.nosmsgbox.plist`) |
| 프로세스 | `/Applications/nProtect/nProtect Online Security V1/nosintgdmn`, `/Applications/nProtect/nProtect Online Security V1/NOS/nosmain.app/Contents/MacOS/nosmain`, `/Applications/nProtect/nProtect Online Security V1/nosmsgbox.app/Contents/MacOS/nosmsgbox` |
| 파일·폴더 | `/Applications/nProtect/nProtect Online Security V1`, `/Library/LaunchDaemons/com.nprotect.nosintgdmn.plist`, `/Library/LaunchAgents/com.nprotect.nosmsgbox.plist` |
| 인증서 | 로그인 키체인의 `INCA Internet Co., Ltd. G3`(OU=INCA Internet Co., Ltd. - For Authorized use only, O=INCA Internet Co., Ltd., C=KR, 설치마다 생성, 사용자 신뢰)와 그 CA가 발급한 `INCA Internet Co., Ltd. PFS V2`(127.0.0.1 서버 인증서) |
| 설치 기록 | 하위 패키지 32개: `com.nprotect.nprotectOnlineSecurityV1.20.pkg`, `com.nprotect.nprotectOnlineSecurityV1.cert.pkg`, `com.nprotect.nprotectOnlineSecurityV1.com.nprotect.kext.nProtectFW.plist.pkg`, `com.nprotect.nprotectOnlineSecurityV1.com.nprotect.nosintgdmn.plist.pkg`, `com.nprotect.nprotectOnlineSecurityV1.customer.pkg`, `com.nprotect.nprotectOnlineSecurityV1.install.pkg`, `com.nprotect.nprotectOnlineSecurityV1.ixc.pkg`, `com.nprotect.nprotectOnlineSecurityV1.kcdmn.dylib.pkg`, `com.nprotect.nprotectOnlineSecurityV1.kernel.pkg`, `com.nprotect.nprotectOnlineSecurityV1.libnpcf_osx_u.dylib.pkg`, `com.nprotect.nprotectOnlineSecurityV1.libnpcf_osx_u.pkg`, `com.nprotect.nprotectOnlineSecurityV1.LICENSE.txt.pkg`, `com.nprotect.nprotectOnlineSecurityV1.noscert.ixt.pkg`, `com.nprotect.nprotectOnlineSecurityV1.noscertcompare.ixt.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosdmn.dylib.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosinfo.ixc.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosintgdmn.ixc.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosintgdmn.pkg`, `com.nprotect.nprotectOnlineSecurityV1.noskccnnt.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosmain.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosmsgbox.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosudt.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosuiagt.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosuninst.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosvkpdec.dylib.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nosyessign.dylib.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nplogcollector.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nProtectFWConnect.pkg`, `com.nprotect.nprotectOnlineSecurityV1.nss_3.pkg`, `com.nprotect.nprotectOnlineSecurityV1.slmdmn.dylib.pkg`, `com.nprotect.nprotectOnlineSecurityV1.ysdmn.dylib.pkg`, `com.nprotect.nprotectOnlineSecurityV1.ysdmn.ixc.pkg` |

지우지 않는 것: 상위 `/Applications/nProtect`(다른 잉카인터넷 제품이 쓸 수 있다), 예전 인증서 "INCA Internet Co., Ltd. CA"(지문을 몰라 다루지 않는다).
남는 것: 시스템 launchd 설정의 `com.nprotect.nosintgdmn => enabled` 기록 한 줄(지우는 명령이 없다).
**안내만 하는 것**: 은행 사이트에서 보호를 시작하면 시스템 확장 `com.nprotect.nosfw`를 켤 수 있다. 구라청소기는 시스템 확장을 끄지 않는다. 지운 뒤에도 시스템 설정의 확장 프로그램 목록에 남아 있으면 거기서 끄라고 화면에 안내한다.

## MaSafeViewer

마크애니 · id `markany-masafeviewer`

| 종류 | 지우는 것 |
|---|---|
| 파일·폴더 | `/Applications/MaSafeViewer.app`, `/Applications/MDMBroker.app` |
| 설치 기록 | `com.markany.pkg.MaSafeViewer` |

**안내만 하는 것**: 설치할 때 기본 앱 설정 파일 `~/Library/Preferences/com.apple.LaunchServices/com.apple.launchservices.secure.plist`에 `.mdm2` 파일을 여는 앱을 넣고, 이 파일 권한을 777(누구나 쓰기)로 바꾼다(보통 644). 사용자의 기본 앱 설정이 함께 들어 있는 파일이라 손대지 않고 화면에 안내한다.

## MagicLine4NX

드림시큐리티 · id `dreamsecurity-magicline4nx`

홈택스·나라장터가 쓰는 공동인증서 프로그램이다. 홈택스 설치 파일(`MagicLine4NX.pkg`, 2023-12 서명)로 실측했다.

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.dreamsecurity.MagicLine4NX`(사용자, `/Library/LaunchAgents/com.dreamsecurity.MagicLine4NX.plist`, 앱 안 plist를 가리키는 심볼릭 링크), 예전 홈택스판 `com.dreamsecurity.NTSMagicLineNP`(사용자, `/Library/LaunchAgents/com.dreamsecurity.NTSMagicLineNP.plist`) |
| 프로세스 | `/Applications/MagicLine4NX/MagicLine4NX.app/Contents/MacOS/MagicLine4NX` |
| 파일·폴더 | `/Applications/MagicLine4NX`, `/Library/LaunchAgents/com.dreamsecurity.MagicLine4NX.plist`, 예전 홈택스판 `/Applications/NTSMagicLineNP.app`, `/Library/LaunchAgents/com.dreamsecurity.NTSMagicLineNP.plist`(설치 전 스크립트가 지우는 것) |
| 인증서 | Dreamsecurity ROOT CA `0BAFEC00CC085C92F94FD1F2DECA2374C72EFFDA`(고정) |
| 설치 기록 | `com.dreamsecurity.MagicLine4NX` |

지우지 않는 것: 파이어폭스 인증서 저장소에 넣은 CA(측정하지 못했다).
남는 것: 사용자 launchd 설정의 `com.dreamsecurity.MagicLine4NX => enabled` 기록 한 줄(지우는 명령이 없다).
참고: 홈택스의 다른 드림시큐리티 모듈(NTSMagicXMLSecurityNP, NTSFileCryptNP, 2017년판)은 지금 macOS에 설치되지 않는다(시스템 볼륨에 쓰려다 실패). 그래서 목록에 넣지 않았다.

## RAON K

라온위즈 · id `raonwiz-raonk`

홈택스·나라장터가 쓰는 대용량 파일 올리기 프로그램이다. 홈택스 설치 파일(`raonk-2018.pkg`, 2017-12 서명, 애플 공증 없음)로 실측했다.

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.raonwiz.raonk`(사용자, `/Library/LaunchAgents/com.raonwiz.raonk.plist`, 앱 안 plist를 가리키는 심볼릭 링크) |
| 프로세스 | `/Applications/raonk/raonk.app/Contents/MacOS/raonk` |
| 파일·폴더 | `/Applications/raonk`, `/Library/LaunchAgents/com.raonwiz.raonk.plist` |
| 인증서 | RAON K CA `31CB54CD746ADECEEABDBE304FBD7166811C9246`(고정, 2017-07-11 ~ 2027-07-09) |
| 설치 기록 | `com.mygreatcompany.pkg.kuploadrelease` |
| 프록시 예외 | `127.0.0.1:47317`, `127.0.0.1:47337`, `127.0.0.1:47139`, `127.0.0.1:47159`, `127.0.0.1:57317`, `127.0.0.1:57337`, `127.0.0.1:57318`, `127.0.0.1:57419`, `127.0.0.1:57439` |

지우지 않는 것: 파이어폭스 인증서 저장소에 넣은 CA(측정하지 못했다).

## AhnLab Online Security 방화벽

안랩 · id `ahnlab-aos-firewall`

예전 증권·보험 사이트가 쓰던 개인 방화벽이다. KB손보 안내의 설치 파일(`aosfirewall.dmg`, 2017-08 서명, 애플 공증 없음)로 실측했다. 지금 macOS에도 설치되고 데몬이 돈다.

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.aos.firewalld`(시스템, `/Library/LaunchDaemons/com.aos.firewalld.plist`), `com.aos.firewallAgent`(사용자, `/Library/LaunchAgents/com.aos.firewallAgent.plist`. 명령줄로 설치하면 재시동 전까지 시스템 영역에 올라가 있어 두 영역에서 모두 내린다) |
| 프로세스 | `/Applications/AhnLab/ASP/Firewall/ahnlabfwd`(프로세스 목록에는 `/tmp/ahnlabfwd`로 보인다), `/Applications/AhnLab/ASP/Firewall/ahnlabfwAgent` |
| 파일·폴더 | `/Applications/AhnLab/ASP/Firewall`, `/Library/Internet Plug-Ins/npaosmgr.plugin`, `/Library/LaunchDaemons/com.aos.firewalld.plist`, `/Library/LaunchAgents/com.aos.firewallAgent.plist`, `~/Library/Application Support/AhnLab/ASP/Firewall`, `~/Library/Preferences/com.ahnlab.firewallStatus.plist`(이 둘은 제작사 제거 앱이 지우는 경로), `/private/var/log/aos.log`, `/private/var/log/aoserr.log`(데몬의 출력 파일) |
| 설치 기록 | `com.ahnlab.firewall.ahnlabFirewall.com.aos.firewallAgent.pkg`, `com.ahnlab.firewall.ahnlabFirewall.com.aos.firewalld.pkg`, `com.ahnlab.firewall.ahnlabOnlineSecurityFirewall.AhnLab.pkg`, `com.ahnlab.firewall.ahnlabOnlineSecurityFirewall.npaosmgr.pkg`, `com.ahnlab.firewall.aosFirewall.integrity.pkg` |

지우지 않는 것: 상위 `/Applications/AhnLab`, `/Applications/AhnLab/ASP`, `~/Library/Application Support/AhnLab`(ASTx 등 다른 안랩 제품과 공용. 제작사 제거 앱도 남긴다).

## KSCertRelay nx

라온시큐어 · id `raon-kscertrelay`

PC와 스마트폰 사이에 공동인증서를 복사하는 프로그램이다(KeySharp CertRelay). 하나은행 기업 사이트(2023-02 서명)와 개인 사이트(2024-10 서명)의 설치 파일(`KSCertRelay_nx_Installer.pkg`)로 실측했다. 개인 사이트판은 TouchEn EX도 함께 설치한다(TouchEn EX 항목으로 잡힌다).

| 종류 | 지우는 것 |
|---|---|
| 프로세스 | `/Library/Application Support/raonsecure/nxwirelesscert/KSCertRelay.app/Contents/MacOS/KSCertRelay`, `/Library/Application Support/raonsecure/nxwirelesscert/KSCertRelayQr.app/Contents/MacOS/KSCertRelayQr` |
| 파일·폴더 | `/Applications/KSCertRelay`, `/Library/Application Support/raonsecure/nxwirelesscert`, `/Library/Application Support/iniLINE/CrossEX/touchenex/nxwirelesscert.json`(CrossEX Service가 읽는 설정) |
| 설치 기록 | `com.raonsecure.KSCertRelayInstaller` |

지우지 않는 것: 함께 설치되는 CrossEX Service(따로 항목이 있다. 루트 인증서 iniLINE CrossEX RootCA2도 그 항목에서 지운다), 공용 폴더 `/Library/Application Support/raonsecure`, `/Applications/CrossEX/touchenex`, `/Library/Application Support/iniLINE/CrossEX/touchenex`(TouchEn nx 제품들이 함께 쓴다).

## iSASService

쿠콘 · id `coocon-isasservice`

기업뱅킹이 설치를 요구하는 계좌 조회(스크래핑) 도구다. 보안 프로그램은 아니지만 은행 사이트가 필수로 설치하게 해서 넣었다. 하나은행 기업 사이트의 설치 파일(`iSASService_2.7.0.pkg`, 2023-09 서명)로 실측했다.

| 종류 | 지우는 것 |
|---|---|
| 프로세스 | `/Applications/iSASService.app/Contents/MacOS/iSASService`(실행하면 모든 주소의 35751 포트에서 대기) |
| 파일·폴더 | `/Applications/iSASService.app` |
| 설치 기록 | `com.coocon.iSASService` |

**안내만 하는 것**: 설치 후 스크립트가 `osascript`로 로그인 항목에 이 앱을 넣는다. 로그인 항목은 파일을 지워서 뺄 수 없어 화면에 안내한다(가상 맥 SSH 설치에서는 이 단계가 동작하지 않아 측정하지 못했다).

## SKCertService

코스콤(SignKorea) · id `signkorea-skcertservice`

증권사가 공동인증서 로그인·전자서명에 쓰는 프로그램이다. 유안타증권의 설치 파일(`SKCertServiceSetup.dmg`, 설치 앱 2024-02 서명, 애플 공증)로 실측했다. dmg 안은 pkg가 아니라 설치 앱이고, 관리자 비밀번호 없이 사용자 권한으로 설치한다. 그래서 설치 기록이 없다.

| 종류 | 지우는 것 |
|---|---|
| 프로세스 | `/Applications/SKCertService.app/Contents/MacOS/SKCertService`(`127.0.0.1:14098`에서 대기) |
| 파일·폴더 | `/Applications/SKCertService.app`, `~/Library/SKCert`(설정·로그), `~/Library/SignKorea/SKCertSecurityService`(로그), `~/Library/santiago/configuration.Santiago`, `~/Library/santiago/rootCertificate.der`, `~/Library/santiago/sslCertificate.der`(로컬 서버 설정과 인증서) |
| 인증서 | `Root`(OU=SignKorea NA, O=Personal, C=KR, 설치마다 생성, 1년)와 그 CA가 발급한 인증서. 로그인 키체인에 넣고 사용자 신뢰를 건다(비밀번호 창). 이 CA가 발급한 `127.0.0.1` 인증서는 키체인에 넣지 않고 `~/Library/santiago`에 파일로만 둔다 |

지우지 않는 것: 설치 앱이 공동인증서 폴더에 넣는 기관 루트 인증서 24개(`~/Library/Preferences/NPKI` 아래 CrossCert·KICA·KISA·NCASign·SignKorea·TradeSign·yessign 폴더), 상위 `~/Library/SignKorea`, `~/Library/santiago`(SignKorea 공용 모듈 이름이라 다른 SignKorea 제품도 쓸 수 있다. 비면 빈 폴더로 남는다).

**안내만 하는 것**: 설치할 때 로그인 항목(백그라운드 항목)에 SKCertService를 넣는다. 로그인 항목은 파일을 지워서 뺄 수 없어 화면에 안내한다.

## KeySharp Biz

라온시큐어 · id `raon-keysharpbiz`

공동인증서 전자서명 프로그램이다. 우리카드(`KSbiz_Installer_Mac.pkg` 2.2.0.3110, 2024-08 서명)와 국민연금 EDI(같은 이름, 2.1.0.2961, 2023-02 서명)의 설치 파일로 실측했다. 두 판은 앱 폴더 이름(판 번호)만 다르다. TouchEn EX와 CrossEX Service도 함께 설치한다(각자 항목으로 잡힌다).

| 종류 | 지우는 것 |
|---|---|
| 프로세스 | `/Library/Application Support/raonsecure/biz/bizapp.app/Contents/MacOS/bizapp`(CrossEX Service가 필요할 때 띄운다) |
| 파일·폴더 | `/Applications/KeySharp biz v2.2`, `/Applications/KeySharp biz v2.1`(제작사 제거 앱이 든 폴더), `/Library/Application Support/raonsecure/biz`, `/Library/Frameworks/KSbizApp.framework`, `/Library/Application Support/iniLINE/CrossEX/touchenex/biz.json`(CrossEX Service가 읽는 설정) |
| 설치 기록 | `com.raonsecure.KSbiz` |

제작사 제거 앱(`UnInstallbiz.app`)도 같은 네 경로를 지우지만 설치 기록은 남긴다.

지우지 않는 것: 함께 설치되는 TouchEn EX와 CrossEX Service(따로 항목이 있다. 루트 인증서 iniLINE CrossEX RootCA2도 CrossEX Service 항목에서 지운다), 공용 폴더 `/Library/Application Support/raonsecure`(다른 라온시큐어 제품도 쓴다).

## TouchEn nxFirewall

라온시큐어 · id `raon-touchen-nxfirewall`

개인 방화벽이다. 우체국예금의 설치 파일(`TEFW_Installer.pkg` 1.0.0.1, Zeroday Security 2020-11 서명, 애플 공증 없음)로 실측했다. TouchEn EX와 CrossEX Service도 함께 설치한다(각자 항목으로 잡힌다).

| 종류 | 지우는 것 |
|---|---|
| launchd | `com.osxkernel.TEFWNet`(시스템, `/Library/LaunchDaemons/com.osxkernel.TEFWNet.plist`, 켜질 때 `kextload`를 부른다) |
| 프로세스 | `/Applications/raonsecure/TouchEnnxFirewall/TouchEn_nxFirewall.app/Contents/MacOS/TouchEn_nxFirewall`(인텔 전용) |
| 파일·폴더 | `/Applications/raonsecure/TouchEnnxFirewall`, `/Library/Extensions/TEFWNet.kext`(인텔 전용 커널 확장. Apple 실리콘에서는 적재되지 않은 채 남는다), `/Library/LaunchDaemons/com.osxkernel.TEFWNet.plist`, `/Library/Application Support/iniLINE/CrossEX/touchenex/nxfirewall`, `/Library/Application Support/iniLINE/CrossEX/touchenex/nxfirewall.json`(CrossEX Service가 읽는 설정) |
| 설치 기록 | `com.raonsecure.TouchEn-nxFirewall`, `com.mygreatcompany.pkg.TEFWUninstaller`(제작사 제거 패키지를 돌리면 남는다) |

제작사 제거 패키지(`TEFW_Uninstaller.pkg`)는 앱 폴더와 `nxfirewall.json`만 지운다. LaunchDaemon, 커널 확장, `nxfirewall` 폴더, 설치 기록은 남기고 자기 설치 기록을 하나 더 남긴다.

지우지 않는 것: 함께 설치되는 TouchEn EX와 CrossEX Service(따로 항목이 있다), 상위 `/Applications/raonsecure`(TouchEn nxWeb도 쓴다).
