# 새 구라청소기 검증 기록 (2026-12-08, 묶음 4~6)

앱: 작업 브랜치 `fix/astx-shared-folders`(11fb7cb + 미커밋 변경)를 유니버설로 빌드해 임시 서명했다. 스크립트: `tools/gui-session4.sh`~`gui-session6.sh`.
각 표의 `<`는 지우기 전, `>`는 지운 뒤다. 바뀐 줄만 적었다. 전체 기록은 연구 폴더 `runs/verify*`에 있다.

## 묶음 4: gg-verify (gg-gui-cleaner 복제), CrossWeb EX·AnySign 제거

```diff
<   있음 /Applications/CrossWebEX
<   있음 /Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist
<   있음 /Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin
<   있음 /Library/Internet Plug-Ins/npinilinecrosswebex.plugin
<   있음 /Library/Application Support/iniLINE/CrossWebEX
<   있음 /Library/Application Support/iniLINE/CrossEX/crosswebex
<   있음 /Library/Frameworks/CrossWebEXFramework.framework
<   있음 /Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json
<   있음 /Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json
<   있음 /private/var/root/Library/Preferences/initech.INISAFECrossWebEXSvc.plist
<   있음 /Applications/SoftForum
<   있음 /Library/LaunchDaemons/com.softforum.anysign.plist
<   있음 /private/var/root/.AnySign4PC
<   있음 /private/var/root/.npki_pkcs11.cnf
>   없음 /Applications/CrossWebEX
>   없음 /Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist
>   없음 /Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin
>   없음 /Library/Internet Plug-Ins/npinilinecrosswebex.plugin
>   없음 /Library/Application Support/iniLINE/CrossWebEX
>   없음 /Library/Application Support/iniLINE/CrossEX/crosswebex
>   없음 /Library/Frameworks/CrossWebEXFramework.framework
>   없음 /Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json
>   없음 /Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json
>   없음 /private/var/root/Library/Preferences/initech.INISAFECrossWebEXSvc.plist
>   없음 /Applications/SoftForum
>   없음 /Library/LaunchDaemons/com.softforum.anysign.plist
>   없음 /private/var/root/.AnySign4PC
>   없음 /private/var/root/.npki_pkcs11.cnf
<   1195A004725FB0B2EBCF1BDCB3D488F98731622D     "labl""Initech Root Authority - CrossWeb EX"
<   DD4D211AD065DC1734D36CED9119C34CA8726621     "labl""localhost"
<   D4E067B2944B7E098A5A7B4ABCADE95B4705435A     "labl""Hancom With Root Authority"
< Number of trusted certs = 8
< Cert 0: Initech Root Authority - CrossWeb EX
> Number of trusted certs = 5
> Cert 0: VERAPORT-CA
< Cert 1: localhost
> Cert 1: 127.0.0.1
< Cert 2: Hancom With Root Authority
> Cert 2: DELFINO-CA
< Cert 3: VERAPORT-CA
<    Number of trust settings : 0
< Cert 4: 127.0.0.1
> Cert 3: 127.0.0.1
< Cert 5: DELFINO-CA
> Cert 4: iniLINE CrossEXService RootCA
< Cert 6: 127.0.0.1
<    Number of trust settings : 1
< Cert 7: iniLINE CrossEXService RootCA
<    Number of trust settings : 0
<   com.softforum.anysign4pc
<   kr.co.initech.pkg.CrossWebEX
<   		     290      - 	com.softforum.anysign
<   		     449      - 	com.initech.INISAFECrossWebEXSvc
<   290 /Applications/SoftForum/AnySign4PC.app/Contents/MacOS/AnySign.ex
<   449 /Applications/CrossWebEX/INISAFECrossWebEXSvc.app/Contents/MacOS/INISAFECrossWebEXSvc
```

## 묶음 5: gg-verify-astx (gg-astx 복제), ASTx 제거

```diff
<   | lx.astxsvc.com
< 8 : /Applications/AhnLab/ASTx/astxAgent.app 
<   있음 /Applications/AhnLab/ASTx
<   있음 /Library/LaunchDaemons/com.ahnlab.astxd.plist
<   있음 /Library/LaunchAgents/com.ahnlab.astxagent.plist
>   없음 /Applications/AhnLab/ASTx
>   없음 /Library/LaunchDaemons/com.ahnlab.astxd.plist
>   없음 /Library/LaunchAgents/com.ahnlab.astxagent.plist
<   있음 /Users/admin/Library/Application Support/AhnLab/ASTx
>   없음 /Users/admin/Library/Application Support/AhnLab/ASTx
<   F0E5CCDF07F8EF6300D26C71B359FE042B06878F     "labl""ASTxLocalCA"
< Number of trusted certs = 1
< Cert 0: ASTxLocalCA
<    Number of trust settings : 0
<   com.ahnlab.astxagent.pkg
<   com.ahnlab.astx.AhnLab.pkg
<   com.ahnlab.astxd.pkg
<   		     276      - 	com.astx.firewall.Daemon
<   		 0xca603    U   A   com.ahnlab.astx.DaemonUnloader
<   		 0xca503    U   A   com.ahnlab.astx.SysInfo
<   		 0xb5103    U   A   com.ahnlab.astx.DaemonController
<   		 0xca96f    U   A   com.ahnlab.astx.IPFW
<   		 0xc8003    U   A   com.ahnlab.astx.AntiPhishing
<   		 0xb5003    U   A   com.ahnlab.astx.Update
<   		 0xca703    U   A   com.ahnlab.astx.PacketMonitor
<   		 0xca403    U   A   com.ahnlab.astx.Ahloha
<   		 0xb5203    U   A   com.ahnlab.astx.WatchDog
<   		     424      - 	com.astx.firewall.Agent
<   		 0xc8203    U   A   com.ahnlab.astx.LaunchController
<   		 0xc8303    U   A   com.ahnlab.astx.AgentUnloader
<   276 /tmp/astxd
<   424 /Applications/AhnLab/ASTx/astxAgent.app/Contents/MacOS/astxAgent
```

## 묶음 6: gg-verify-merge (gg-gui-cleaner 복제, 합친 프록시 항목을 다시 넣음), 네 프로그램 제거

```diff
<   | *.local 169.254/16 lx.astxsvc.com localhost
>   | *.local
>   | 169.254/16
<   | lx.astxsvc.com
<   | 127.0.0.1:21300
<   있음 /Applications/CrossWebEX
<   있음 /Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist
<   있음 /Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin
<   있음 /Library/Internet Plug-Ins/npinilinecrosswebex.plugin
<   있음 /Library/Application Support/iniLINE/CrossWebEX
<   있음 /Library/Application Support/iniLINE/CrossEX/crosswebex
<   있음 /Library/Frameworks/CrossWebEXFramework.framework
<   있음 /Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json
<   있음 /Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json
<   있음 /private/var/root/Library/Preferences/initech.INISAFECrossWebEXSvc.plist
<   있음 /Applications/SoftForum
<   있음 /Library/LaunchDaemons/com.softforum.anysign.plist
<   있음 /private/var/root/.AnySign4PC
<   있음 /private/var/root/.npki_pkcs11.cnf
>   없음 /Applications/CrossWebEX
>   없음 /Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist
>   없음 /Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin
>   없음 /Library/Internet Plug-Ins/npinilinecrosswebex.plugin
>   없음 /Library/Application Support/iniLINE/CrossWebEX
>   없음 /Library/Application Support/iniLINE/CrossEX/crosswebex
>   없음 /Library/Frameworks/CrossWebEXFramework.framework
>   없음 /Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json
>   없음 /Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json
>   없음 /private/var/root/Library/Preferences/initech.INISAFECrossWebEXSvc.plist
>   없음 /Applications/SoftForum
>   없음 /Library/LaunchDaemons/com.softforum.anysign.plist
>   없음 /private/var/root/.AnySign4PC
>   없음 /private/var/root/.npki_pkcs11.cnf
<   1195A004725FB0B2EBCF1BDCB3D488F98731622D     "labl""Initech Root Authority - CrossWeb EX"
<   DD4D211AD065DC1734D36CED9119C34CA8726621     "labl""localhost"
<   D4E067B2944B7E098A5A7B4ABCADE95B4705435A     "labl""Hancom With Root Authority"
< Number of trusted certs = 8
< Cert 0: Initech Root Authority - CrossWeb EX
> Number of trusted certs = 5
> Cert 0: VERAPORT-CA
< Cert 1: localhost
> Cert 1: 127.0.0.1
< Cert 2: Hancom With Root Authority
> Cert 2: DELFINO-CA
< Cert 3: VERAPORT-CA
<    Number of trust settings : 0
< Cert 4: 127.0.0.1
> Cert 3: 127.0.0.1
< Cert 5: DELFINO-CA
> Cert 4: iniLINE CrossEXService RootCA
< Cert 6: 127.0.0.1
<    Number of trust settings : 1
< Cert 7: iniLINE CrossEXService RootCA
<    Number of trust settings : 0
<   com.softforum.anysign4pc
<   kr.co.initech.pkg.CrossWebEX
<   		     310      - 	com.softforum.anysign
<   		     451      - 	com.initech.INISAFECrossWebEXSvc
<   310 /Applications/SoftForum/AnySign4PC.app/Contents/MacOS/AnySign.ex
<   451 /Applications/CrossWebEX/INISAFECrossWebEXSvc.app/Contents/MacOS/INISAFECrossWebEXSvc
```

## 지운 뒤에도 그대로인 것 (묶음 4, 남아야 할 것)

```
-- 남아야 함
  있음 /private/var/root/.softforum/certstorage
  있음 /Library/Application Support/iniLINE/CrossEX
  있음 /Library/Application Support/iniLINE/CrossEX/crossex
  있음 /Library/Application Support/iniLINE/CrossEX/touchenex
  있음 /Users/admin/Library/Preferences/NPKI
  있음 /Applications/Veraport
  있음 /Applications/Delfino
  없음 /Applications/TouchEnnxKey
  있음 /Library/Application Support/ahnlab
```

## 묶음 5 재시동 뒤

프록시 예외 `*.local`, `169.254/16`. 방화벽·launchd·프로세스·인증서에 ASTx 항목 없음. `/Library/Application Support/ahnlab`에는 공용 숨은 폴더만 남음.

## 묶음 7: 실측 5개 제품 (2026-12-08 13:38~13:58)

스크립트 `tools/gui-session7.sh`. 앱 0.2.0 + 5개 제품 목록(유니버설, 임시 서명).

### gg-verify-5 지우기 전 → 뒤

```
인증서(시스템): VERAPORT-CA 4BF45227…, 127.0.0.1 80A5CDD2…, DELFINO-CA 9F2A27D5…, 127.0.0.1 3E55E280…,
               iniLINE CrossEXService RootCA 81540FCC… → 모두 없음, 관리자 신뢰 5개 → 없음
영수증: CrossEXPackage, CrossEXServicePackage, raonsecure.pkg.nxkey, wizvera.delfino, wizvera.vp20handler → 없음
launchd: com.raon.touchen.nxkey(system), com.raon.agent.touchen.nxkey, com.wizvera.veraport, com.wizvera.delfino,
         kr.co.iniline.crossex-service, com.raon.touchen.UserAgent(gui) → 없음
프로세스: TEK_Daemon ×2, veraport, delfino, CrossEXService ×2, TEK_UserAgent → 없음
프록시(Ethernet): *.local, 169.254/16, 127.0.0.1:16105 → *.local, 169.254/16
남아야 함: ~/.wizvera, /Library/Application Support/{wizvera,raonsecure,iniLINE/CrossEX}, /Applications/CrossEX,
          NativeMessagingHosts/com.apple.passwordmanager.json, ~/Library/Preferences/NPKI → 모두 있음
/Library/Google: drwxr-xr-x 755 wheel (그대로)
```

### gg-verify-nprotect 지우기 전 → 뒤

```
로그인 키체인: INCA Internet Co., Ltd. G3 21015365…, INCA Internet Co., Ltd. PFS V2 5AF82F46… → 없음
  PFS V2: subject C=KR, O=INCA Internet Co., Ltd., OU=nProtect Online Security, Plugin Free Service; issuer G3;
          CA:FALSE, SAN IP 127.0.0.1, DNS pfs.nprotect.com, 127.0.0.1. openssl verify(G3 기준) OK
사용자 신뢰: G3 1개 → 없음
영수증 32개 → 없음, 프로세스 nosintgdmn·nosmain → 없음
남음: /Applications/nProtect(빈 상위 폴더, 설계대로), launchd 설정 "com.nprotect.nosintgdmn" => enabled
시스템 확장 0개
```

### gg-verify-markany 지우기 전 → 뒤

```
/Applications/MaSafeViewer.app, /Applications/MDMBroker.app, 영수증 com.markany.pkg.MaSafeViewer → 없음
LaunchServices secure.plist: -rwxrwxrwx (그대로, 안내만)
```

## 묶음 10: 홈택스·KB손보 설치 파일 4개 제품 (2026-12-08 15:00~15:07)

스크립트 `tools/gui-session8.sh`. 앱 0.3.0 + 목록 확장(유니버설, 임시 서명). gg-raonk(RAON K 설치 후 재시동)를 복제하고
IPinside, MagicLine4NX, AOS 방화벽을 SSH `sudo installer`로 더 설치한 뒤(재시동 없음) 네 제품을 골라 지웠다.

### gg-verify-hometax 지우기 전 → 뒤

```
인증서(시스템): RAON K CA 31CB54CD…, INTEREZEN CA 6DAC64CC…(설치 때 생성), Dreamsecurity ROOT CA 0BAFEC00… → 모두 없음
영수증 8개(interezen.IPinside, dreamsecurity.MagicLine4NX, mygreatcompany.pkg.kuploadrelease, ahnlab.firewall.* 5개) → 없음
launchd: com.interezen.nwsdaemon, com.aos.firewalld(system), com.raonwiz.raonk, com.dreamsecurity.MagicLine4NX(gui) → 없음
프록시(Ethernet): *.local, 169.254/16, RAON K 10개(57337 중복), 127.0.0.1:21300, 127.0.0.1:21400 → *.local, 169.254/16
경로 12개 → 모두 없음. 남아야 함: /Applications/AhnLab, /Applications/AhnLab/ASP → 있음
남음: launchd 설정 "com.dreamsecurity.MagicLine4NX" => enabled (설치 스크립트의 load -w)
```

**문제 하나:** `com.aos.firewallAgent`가 시스템 영역에 남아 지워진 실행 파일로 다시 떠 있었다(PID 3102, root, 마지막 종료 -15).
설치 후 스크립트가 `sudo -u $USER launchctl load /Library/LaunchAgents/com.aos.firewallAgent.plist`로 올리는데,
명령줄 설치에서는 `$USER`가 root라 시스템 영역에 올라간다. 목록은 사용자 영역(`gui/501`)에서만 내렸고,
프로세스를 끄자 launchd가 KeepAlive로 다시 띄웠다. 재시동하면 plist가 없어 사라진다.

고침: 목록에 같은 레이블을 시스템 영역으로도 넣었다. 루트 스크립트와 같은 `bootout`·`killexact` 함수로 SSH에서 확인했다.

```
gg-aos(재시동 뒤, 사용자 영역):     전 system=0 gui=1 → bootout gui/501, system 모두 0 → 후 0/0, 프로세스 없음
gg-aos-sys(명령줄 설치 직후, 시스템 영역): 전 system=1 gui=0 → bootout 모두 0 → 10초 뒤 0/0, 프로세스 없음
```

## 묶음 13: KSCertRelay nx 2024판 (2026-12-08 16:06~16:08)

스크립트 `tools/gui-session9.sh`. 앱 0.4.0 + KSCertRelay nx 항목(유니버설, 임시 서명). gg-kscertrelay-2024(하나은행 개인 사이트판 SSH 설치 후 재시동)를
복제해 KSCertRelay nx, TouchEn EX, CrossEX Service 세 항목을 골라 지웠다.

### gg-verify-ks 지우기 전 → 뒤

```
경로: KSCertRelay 3개(/Applications/KSCertRelay, raonsecure/nxwirelesscert, CrossEX/touchenex/nxwirelesscert.json),
      TouchEn EX 5개, CrossEX Service 3개 → 모두 없음
인증서(시스템): iniLINE CrossEX RootCA2 DC2F16A0… → 없음
영수증: com.raonsecure.KSCertRelayInstaller, kr.co.iniline.pkg.CrossEXPackage, kr.co.iniline.pkg.CrossEXServicePackage → 없음
프로세스: CrossEXService ×2 → 없음
남아야 함: /Library/Application Support/raonsecure, /Applications/CrossEX, /Library/Application Support/iniLINE/CrossEX,
          NativeMessagingHosts/com.apple.passwordmanager.json → 모두 있음
```

## 묶음 14: 쿠콘 iSASService (2026-12-08 16:14~16:17)

스크립트 `tools/gui-session10.sh`. 앱 0.4.0 + iSASService 항목. gg-isas-run(SSH 설치 후 앱을 한 번 연 상태)을 창으로 다시 띄우고
iSASService를 사용자 세션에서 실행한 뒤 구라청소기로 지웠다.

```
프로세스 iSASService(PID 373, *:35751 대기), /Applications/iSASService.app, 영수증 com.coocon.iSASService → 모두 없음
gui 앱 레이블 application.com.coocon.iSASService… → 없음(프로세스와 함께 사라짐)
```


## 묶음 17: SignKorea SKCertService (2026-12-08 17:30~17:34)

점검 스크립트 `tools/check-skcert.sh`. 앱 0.5.0 + SKCertService 항목(유니버설, 임시 서명). gg-skcert(화면 설치·신뢰 입력 후 재시동)를
gg-verify-skcert로 복제해 띄우고, 구라청소기를 사용자 세션에서 열어 SKCertService를 지웠다. 화면 클릭은 computer use, 비밀번호 창 두 번(사용자 신뢰 지우기, 관리자)은 소유자가 입력했다.

- 찾은 항목: 실행 중인 프로그램(PID 477), 경로 6개, 인증서 Root(발급일 2026-12-07, 신뢰됨). 확인 창 문구 "인증서 신뢰 설정을 지우려고 macOS 확인 창이 먼저 1번 뜹니다"가 실제와 같았다
- 가상 맥 알림 배너(App Update Required 등)가 확인 창의 버튼을 가려 구라청소기 창을 옮겨서 눌렀다

```
프로세스 SKCertService(127.0.0.1:14098), /Applications/SKCertService.app, ~/Library/SKCert, ~/Library/SignKorea/SKCertSecurityService,
~/Library/santiago/{configuration.Santiago, rootCertificate.der, sslCertificate.der} → 모두 없음
로그인 키체인 Root(EA717765…) → 없음, 사용자 신뢰 → "No Trust Settings were found"
남아야 함: ~/Library/SignKorea, ~/Library/santiago(빈 폴더), ~/Library/Preferences/NPKI(파일 24개 그대로) → 모두 있음
백그라운드 항목 SKCertService(enabled) → 남음(화면 안내 대상)
```

## 묶음 19: 예전 Veraport (2026-12-08 18:05~18:17)

점검 스크립트 `tools/check-oldvera.sh`. 앱 0.5.0 + Veraport 예전 판 보강(유니버설, 임시 서명). gg-oldvera(부산은행 플러그인판 위에
하나 기업 G3 2022판을 SSH로 설치하고 재시동, `old-versions.md`)를 gg-verify-oldvera로 복제해 화면 있게 띄우고, 구라청소기를 사용자 세션에서 열었다.
다른 작업이 띄운 Tart 창(gg-os13)이 먼저 떠 있어 computer use가 검증 창을 잡지 못했고, 소유자가 직접 Veraport G3를 골라 지우고 비밀번호를 입력했다.

```
/Applications/Veraport, /Library/LaunchAgents/com.wizvera.veraport.plist, /Library/Internet Plug-Ins/Veraport.plugin(번들) → 모두 없음
설치 기록 com.wizvera.veraport.veraport.{vp20handler,Veraport,Uninstaller}.pkg → 모두 없음
시스템 키체인 WIZVERA-CA-SHA2(9DE8690D…), 127.0.0.1(4B5FC928…) → 모두 없음
launchd gui/501/com.wizvera.veraport, 프로세스, 127.0.0.1:16105 대기 → 모두 없음
프록시 예외(Ethernet) ["*.local 169.254/16", "127.0.0.1:16105"] → ["*.local", "169.254/16"]
남아야 함: /Library/Internet Plug-Ins, /Library/LaunchAgents → 있음
```
- 관리자 신뢰는 SSH 설치라 처음부터 없었다. 고정 인증서의 관리자 신뢰를 지우는 경로는 AnySign(Hancom With Root Authority, 지문 매칭)에서 이미 확인했다
- 제거 전후 기록 비교에서 바뀐 것은 위 항목과 애플 업데이트(MRT·XProtect·Rosetta 업데이트 파일)뿐이다

## 묶음 21: Veraport 4.0.1.0 (2026-12-08 18:29~18:39)

점검 스크립트 `tools/check-kis.sh`. 앱 0.5.0 + Veraport 4.0.1.0 폴더 추가(유니버설, 임시 서명). 측정한 gg-kis(`securities-batch.md` 묶음 20, 재시동 뒤)에서
그대로 구라청소기를 사용자 세션에서 열었다. 다른 작업의 Tart 창(gg-os15)이 떠 있어 소유자가 직접 Veraport G3를 골라 지우고 비밀번호를 입력했다.

```
/Applications/Veraport, /Library/LaunchAgents/com.wizvera.veraport.plist, /Library/Application Support/wizvera/veraport(파일 3개) → 모두 없음
설치 기록 com.wizvera.vp20handler → 없음
시스템 키체인 VERAPORT-CA(E6D9BD43…), 127.0.0.1(99D778ED…) → 모두 없음
launchd gui/501/com.wizvera.veraport, 프로세스, 127.0.0.1:16105 대기 → 모두 없음
프록시 예외(Ethernet) ["*.local 169.254/16", "127.0.0.1:16105"] → ["*.local", "169.254/16"]
남아야 함: /Library/Application Support/wizvera → 있음(빈 폴더)
```
- 관리자 신뢰는 SSH 설치라 처음부터 없었다
- 제거 전후 기록 비교에서 바뀐 것은 위 항목과 애플 쪽 정리(XProtect, 진단 기록)뿐이다

## 묶음 23: KeySharp Biz (2026-12-09 00:58~01:01)

스크립트 `tools/gui-session11.sh`. 앱 0.6.0 + KeySharp Biz 항목(arm64, 임시 서명). gg-ksbiz(우리카드 2.2 SSH 설치 후 재시동, `web-sweep.md` 묶음 22)를
복제하고 국민연금 EDI 2.1을 SSH로 더 설치한 뒤, 소유자가 KeySharp Biz, TouchEn EX, CrossEX Service를 골라 지우고 비밀번호를 입력했다.
2.1을 덧설치하면 같은 설치 기록 ID(`com.raonsecure.KSbiz`)의 업그레이드로 처리되어 `KeySharp biz v2.2` 폴더가 먼저 지워진다. 그래서 이 묶음은 2.1 폴더로 확인했다.

```
경로: KeySharp Biz 4개(/Applications/KeySharp biz v2.1, raonsecure/biz, /Library/Frameworks/KSbizApp.framework, CrossEX/touchenex/biz.json),
      TouchEn EX 5개, CrossEX Service 3개 → 모두 없음
인증서(시스템): iniLINE CrossEX RootCA2 DC2F16A0… → 없음
설치 기록: com.raonsecure.KSbiz → 없음
launchd gui/501/kr.co.iniline.crossex-service, 프로세스 CrossEXService ×2 → 모두 없음
남아야 함: /Library/Application Support/raonsecure, /Applications/CrossEX, /Library/Application Support/iniLINE/CrossEX,
          NativeMessagingHosts/com.apple.passwordmanager.json → 모두 있음
```
- 제거 전후 기록 비교에서 바뀐 것은 위 항목, 구라청소기 자체 파일(앱·설정), 애플 쪽 정리(IdentityServices)뿐이다

## 묶음 25: TouchEn nxFirewall + KeySharp Biz 2.2 (2026-12-09 01:14~01:17)

스크립트 `tools/gui-session12.sh`. 앱 0.6.0 + KeySharp Biz·TouchEn nxFirewall 항목(arm64, 임시 서명). gg-nxfw(우체국예금 nxFirewall SSH 설치 후 재시동, `web-sweep.md` 묶음 24)를
복제하고 우리카드 KeySharp Biz 2.2를 SSH로 더 설치한 뒤, 소유자가 네 항목(TouchEn nxFirewall, KeySharp Biz, TouchEn EX, CrossEX Service)을 골라 지우고 비밀번호를 입력했다.
묶음 23에서 확인하지 못한 `KeySharp biz v2.2` 폴더를 여기서 확인했다.

```
경로: KeySharp Biz 4개(/Applications/KeySharp biz v2.2 포함), nxFirewall 5개(/Applications/raonsecure/TouchEnnxFirewall, /Library/Extensions/TEFWNet.kext,
      /Library/LaunchDaemons/com.osxkernel.TEFWNet.plist, CrossEX/touchenex/nxfirewall, nxfirewall.json), TouchEn EX 5개, CrossEX Service 3개 → 모두 없음
launchd: system/com.osxkernel.TEFWNet, gui/501/kr.co.iniline.crossex-service → 없음. 프로세스 CrossEXService ×2 → 없음
설치 기록 4개(com.raonsecure.KSbiz, com.raonsecure.TouchEn-nxFirewall, kr.co.iniline.pkg.CrossEXPackage, kr.co.iniline.pkg.CrossEXServicePackage) → 없음
인증서(시스템): iniLINE CrossEX RootCA2 DC2F16A0… → 없음. 적재된 커널 확장: 처음부터 없음
남아야 함: /Library/Application Support/raonsecure, /Applications/raonsecure, /Applications/CrossEX, /Library/Application Support/iniLINE/CrossEX,
          NativeMessagingHosts/com.apple.passwordmanager.json → 모두 있음
남음: launchd 설정 "com.osxkernel.TEFWNet" => enabled (설치 스크립트의 load -w, MagicLine4NX와 같다)
```
- 제거 전후 기록 비교에서 바뀐 것은 위 항목, 구라청소기 자체 파일(앱·설정), 애플 쪽 기록(사용 시간·추천·홈 에너지)뿐이다
