# 새 구라청소기 검증 기록 (2026-12-08, 묶음 4~6)

앱: 작업 브랜치 `fix/a∗∗x-shared-folders`(11fb7cb + 미커밋 변경)를 유니버설로 빌드해 임시 서명했다. 스크립트: `tools/gui-session4.sh`~`gui-session6.sh`.
각 표의 `<`는 지우기 전, `>`는 지운 뒤다. 바뀐 줄만 적었다. 전체 기록은 연구 폴더 `runs/verify*`에 있다.

## 묶음 4: gg-verify (gg-gui-cleaner 복제), C∗o∗s∗eb EX·An∗S∗∗n 제거

```diff
<   있음 /Applications/C∗o∗s∗ebEX
<   있음 /Library/LaunchAgents/com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist
<   있음 /Library/Internet Plug-Ins/npC∗o∗s∗ebEXPlugin.plugin
<   있음 /Library/Internet Plug-Ins/npi∗il∗∗ec∗o∗s∗ebex.plugin
<   있음 /Library/Application Support/i∗iL∗∗E/C∗o∗s∗ebEX
<   있음 /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/c∗o∗s∗ebex
<   있음 /Library/Frameworks/C∗o∗s∗ebEXFramework.framework
<   있음 /Library/Google/Chrome/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.json
<   있음 /Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.firefox.json
<   있음 /private/var/root/Library/Preferences/in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist
<   있음 /Applications/So∗t∗∗∗um
<   있음 /Library/LaunchDaemons/com.so∗t∗∗∗um.an∗s∗∗n.plist
<   있음 /private/var/root/.An∗S∗∗n4PC
<   있음 /private/var/root/.npki_pkcs11.cnf
>   없음 /Applications/C∗o∗s∗ebEX
>   없음 /Library/LaunchAgents/com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist
>   없음 /Library/Internet Plug-Ins/npC∗o∗s∗ebEXPlugin.plugin
>   없음 /Library/Internet Plug-Ins/npi∗il∗∗ec∗o∗s∗ebex.plugin
>   없음 /Library/Application Support/i∗iL∗∗E/C∗o∗s∗ebEX
>   없음 /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/c∗o∗s∗ebex
>   없음 /Library/Frameworks/C∗o∗s∗ebEXFramework.framework
>   없음 /Library/Google/Chrome/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.json
>   없음 /Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.firefox.json
>   없음 /private/var/root/Library/Preferences/in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist
>   없음 /Applications/So∗t∗∗∗um
>   없음 /Library/LaunchDaemons/com.so∗t∗∗∗um.an∗s∗∗n.plist
>   없음 /private/var/root/.An∗S∗∗n4PC
>   없음 /private/var/root/.npki_pkcs11.cnf
<   1195A004725FB0B2EBCF1BDCB3D488F98731622D     "labl""In∗∗∗ch Root Authority - C∗o∗s∗eb EX"
<   DD4D211AD065DC1734D36CED9119C34CA8726621     "labl""localhost"
<   D4E067B2944B7E098A5A7B4ABCADE95B4705435A     "labl""H∗n∗om With Root Authority"
< Number of trusted certs = 8
< Cert 0: In∗∗∗ch Root Authority - C∗o∗s∗eb EX
> Number of trusted certs = 5
> Cert 0: V∗∗AP∗RT-CA
< Cert 1: localhost
> Cert 1: 127.0.0.1
< Cert 2: H∗n∗om With Root Authority
> Cert 2: DEL∗∗∗O-CA
< Cert 3: V∗∗AP∗RT-CA
<    Number of trust settings : 0
< Cert 4: 127.0.0.1
> Cert 3: 127.0.0.1
< Cert 5: DEL∗∗∗O-CA
> Cert 4: i∗iL∗∗E Cro∗∗∗XService RootCA
< Cert 6: 127.0.0.1
<    Number of trust settings : 1
< Cert 7: i∗iL∗∗E Cro∗∗∗XService RootCA
<    Number of trust settings : 0
<   com.so∗t∗∗∗um.an∗s∗∗n4pc
<   kr.co.in∗∗∗ch.pkg.C∗o∗s∗ebEX
<   		     290      - 	com.so∗t∗∗∗um.an∗s∗∗n
<   		     449      - 	com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc
<   290 /Applications/So∗t∗∗∗um/An∗S∗∗n4PC.app/Contents/MacOS/An∗S∗∗n.ex
<   449 /Applications/C∗o∗s∗ebEX/IN∗S∗∗EC∗o∗s∗ebEXSvc.app/Contents/MacOS/IN∗S∗∗EC∗o∗s∗ebEXSvc
```

## 묶음 5: gg-verify-a∗∗x (gg-a∗∗x 복제), A∗∗x 제거

```diff
<   | lx.a∗∗xsvc.com
< 8 : /Applications/Ah∗L∗b/A∗∗x/a∗∗xAgent.app 
<   있음 /Applications/Ah∗L∗b/A∗∗x
<   있음 /Library/LaunchDaemons/com.ah∗l∗b.a∗∗xd.plist
<   있음 /Library/LaunchAgents/com.ah∗l∗b.a∗∗xagent.plist
>   없음 /Applications/Ah∗L∗b/A∗∗x
>   없음 /Library/LaunchDaemons/com.ah∗l∗b.a∗∗xd.plist
>   없음 /Library/LaunchAgents/com.ah∗l∗b.a∗∗xagent.plist
<   있음 /Users/admin/Library/Application Support/Ah∗L∗b/A∗∗x
>   없음 /Users/admin/Library/Application Support/Ah∗L∗b/A∗∗x
<   F0E5CCDF07F8EF6300D26C71B359FE042B06878F     "labl""A∗∗xLocalCA"
< Number of trusted certs = 1
< Cert 0: A∗∗xLocalCA
<    Number of trust settings : 0
<   com.ah∗l∗b.a∗∗xagent.pkg
<   com.ah∗l∗b.a∗∗x.Ah∗L∗b.pkg
<   com.ah∗l∗b.a∗∗xd.pkg
<   		     276      - 	com.a∗∗x.firewall.Daemon
<   		 0xca603    U   A   com.ah∗l∗b.a∗∗x.DaemonUnloader
<   		 0xca503    U   A   com.ah∗l∗b.a∗∗x.SysInfo
<   		 0xb5103    U   A   com.ah∗l∗b.a∗∗x.DaemonController
<   		 0xca96f    U   A   com.ah∗l∗b.a∗∗x.IPFW
<   		 0xc8003    U   A   com.ah∗l∗b.a∗∗x.AntiPhishing
<   		 0xb5003    U   A   com.ah∗l∗b.a∗∗x.Update
<   		 0xca703    U   A   com.ah∗l∗b.a∗∗x.PacketMonitor
<   		 0xca403    U   A   com.ah∗l∗b.a∗∗x.Ahloha
<   		 0xb5203    U   A   com.ah∗l∗b.a∗∗x.WatchDog
<   		     424      - 	com.a∗∗x.firewall.Agent
<   		 0xc8203    U   A   com.ah∗l∗b.a∗∗x.LaunchController
<   		 0xc8303    U   A   com.ah∗l∗b.a∗∗x.AgentUnloader
<   276 /tmp/a∗∗xd
<   424 /Applications/Ah∗L∗b/A∗∗x/a∗∗xAgent.app/Contents/MacOS/a∗∗xAgent
```

## 묶음 6: gg-verify-merge (gg-gui-cleaner 복제, 합친 프록시 항목을 다시 넣음), 네 프로그램 제거

```diff
<   | *.local 169.254/16 lx.a∗∗xsvc.com localhost
>   | *.local
>   | 169.254/16
<   | lx.a∗∗xsvc.com
<   | 127.0.0.1:21300
<   있음 /Applications/C∗o∗s∗ebEX
<   있음 /Library/LaunchAgents/com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist
<   있음 /Library/Internet Plug-Ins/npC∗o∗s∗ebEXPlugin.plugin
<   있음 /Library/Internet Plug-Ins/npi∗il∗∗ec∗o∗s∗ebex.plugin
<   있음 /Library/Application Support/i∗iL∗∗E/C∗o∗s∗ebEX
<   있음 /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/c∗o∗s∗ebex
<   있음 /Library/Frameworks/C∗o∗s∗ebEXFramework.framework
<   있음 /Library/Google/Chrome/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.json
<   있음 /Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.firefox.json
<   있음 /private/var/root/Library/Preferences/in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist
<   있음 /Applications/So∗t∗∗∗um
<   있음 /Library/LaunchDaemons/com.so∗t∗∗∗um.an∗s∗∗n.plist
<   있음 /private/var/root/.An∗S∗∗n4PC
<   있음 /private/var/root/.npki_pkcs11.cnf
>   없음 /Applications/C∗o∗s∗ebEX
>   없음 /Library/LaunchAgents/com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist
>   없음 /Library/Internet Plug-Ins/npC∗o∗s∗ebEXPlugin.plugin
>   없음 /Library/Internet Plug-Ins/npi∗il∗∗ec∗o∗s∗ebex.plugin
>   없음 /Library/Application Support/i∗iL∗∗E/C∗o∗s∗ebEX
>   없음 /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/c∗o∗s∗ebex
>   없음 /Library/Frameworks/C∗o∗s∗ebEXFramework.framework
>   없음 /Library/Google/Chrome/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.json
>   없음 /Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.firefox.json
>   없음 /private/var/root/Library/Preferences/in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist
>   없음 /Applications/So∗t∗∗∗um
>   없음 /Library/LaunchDaemons/com.so∗t∗∗∗um.an∗s∗∗n.plist
>   없음 /private/var/root/.An∗S∗∗n4PC
>   없음 /private/var/root/.npki_pkcs11.cnf
<   1195A004725FB0B2EBCF1BDCB3D488F98731622D     "labl""In∗∗∗ch Root Authority - C∗o∗s∗eb EX"
<   DD4D211AD065DC1734D36CED9119C34CA8726621     "labl""localhost"
<   D4E067B2944B7E098A5A7B4ABCADE95B4705435A     "labl""H∗n∗om With Root Authority"
< Number of trusted certs = 8
< Cert 0: In∗∗∗ch Root Authority - C∗o∗s∗eb EX
> Number of trusted certs = 5
> Cert 0: V∗∗AP∗RT-CA
< Cert 1: localhost
> Cert 1: 127.0.0.1
< Cert 2: H∗n∗om With Root Authority
> Cert 2: DEL∗∗∗O-CA
< Cert 3: V∗∗AP∗RT-CA
<    Number of trust settings : 0
< Cert 4: 127.0.0.1
> Cert 3: 127.0.0.1
< Cert 5: DEL∗∗∗O-CA
> Cert 4: i∗iL∗∗E Cro∗∗∗XService RootCA
< Cert 6: 127.0.0.1
<    Number of trust settings : 1
< Cert 7: i∗iL∗∗E Cro∗∗∗XService RootCA
<    Number of trust settings : 0
<   com.so∗t∗∗∗um.an∗s∗∗n4pc
<   kr.co.in∗∗∗ch.pkg.C∗o∗s∗ebEX
<   		     310      - 	com.so∗t∗∗∗um.an∗s∗∗n
<   		     451      - 	com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc
<   310 /Applications/So∗t∗∗∗um/An∗S∗∗n4PC.app/Contents/MacOS/An∗S∗∗n.ex
<   451 /Applications/C∗o∗s∗ebEX/IN∗S∗∗EC∗o∗s∗ebEXSvc.app/Contents/MacOS/IN∗S∗∗EC∗o∗s∗ebEXSvc
```

## 지운 뒤에도 그대로인 것 (묶음 4, 남아야 할 것)

```
-- 남아야 함
  있음 /private/var/root/.so∗t∗∗∗um/certstorage
  있음 /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X
  있음 /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/cro∗∗∗x
  있음 /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex
  있음 /Users/admin/Library/Preferences/NPKI
  있음 /Applications/V∗∗ap∗rt
  있음 /Applications/Del∗∗∗o
  없음 /Applications/To∗∗∗Enn∗K∗y
  있음 /Library/Application Support/ah∗l∗b
```

## 묶음 5 재시동 뒤

프록시 예외 `*.local`, `169.254/16`. 방화벽·launchd·프로세스·인증서에 A∗∗x 항목 없음. `/Library/Application Support/ah∗l∗b`에는 공용 숨은 폴더만 남음.

## 묶음 7: 실측 5개 제품 (2026-12-08 13:38~13:58)

스크립트 `tools/gui-session7.sh`. 앱 0.2.0 + 5개 제품 목록(유니버설, 임시 서명).

### gg-verify-5 지우기 전 → 뒤

```
인증서(시스템): V∗∗AP∗RT-CA 4BF45227…, 127.0.0.1 80A5CDD2…, DEL∗∗∗O-CA 9F2A27D5…, 127.0.0.1 3E55E280…,
               i∗iL∗∗E Cro∗∗∗XService RootCA 81540FCC… → 모두 없음, 관리자 신뢰 5개 → 없음
영수증: Cro∗∗∗XPackage, Cro∗∗∗XServicePackage, r∗∗nsecure.pkg.n∗k∗y, w∗z∗∗ra.del∗∗∗o, w∗z∗∗ra.vp∗0ha∗∗l∗r → 없음
launchd: com.r∗∗n.to∗∗∗en.n∗k∗y(system), com.r∗∗n.agent.to∗∗∗en.n∗k∗y, com.w∗z∗∗ra.v∗∗ap∗rt, com.w∗z∗∗ra.del∗∗∗o,
         kr.co.i∗il∗∗e.cro∗∗∗x-service, com.r∗∗n.to∗∗∗en.UserAgent(gui) → 없음
프로세스: T∗K_Daemon ×2, v∗∗ap∗rt, del∗∗∗o, Cro∗∗∗XService ×2, T∗K_UserAgent → 없음
프록시(Ethernet): *.local, 169.254/16, 127.0.0.1:16105 → *.local, 169.254/16
남아야 함: ~/.w∗z∗∗ra, /Library/Application Support/{w∗z∗∗ra,r∗∗nsecure,i∗iL∗∗E/Cro∗∗∗X}, /Applications/Cro∗∗∗X,
          NativeMessagingHosts/com.apple.passwordmanager.json, ~/Library/Preferences/NPKI → 모두 있음
/Library/Google: drwxr-xr-x 755 wheel (그대로)
```

### gg-verify-np∗o∗e∗t 지우기 전 → 뒤

```
로그인 키체인: I∗∗A Internet Co., Ltd. G3 21015365…, I∗∗A Internet Co., Ltd. PF∗ V2 5AF82F46… → 없음
  PF∗ V2: subject C=KR, O=I∗∗A Internet Co., Ltd., OU=nP∗o∗e∗t Online Security, Plugin Free Service; issuer G3;
          CA:FALSE, SAN IP 127.0.0.1, DNS pf∗.np∗o∗e∗t.com, 127.0.0.1. openssl verify(G3 기준) OK
사용자 신뢰: G3 1개 → 없음
영수증 32개 → 없음, 프로세스 n∗s∗∗t∗∗mn·no∗∗∗in → 없음
남음: /Applications/nP∗o∗e∗t(빈 상위 폴더, 설계대로), launchd 설정 "com.np∗o∗e∗t.n∗s∗∗t∗∗mn" => enabled
시스템 확장 0개
```

### gg-verify-m∗∗ka∗y 지우기 전 → 뒤

```
/Applications/M∗Sa∗eViewer.app, /Applications/M∗∗∗ro∗er.app, 영수증 com.m∗∗ka∗y.pkg.M∗Sa∗eViewer → 없음
LaunchServices secure.plist: -rwxrwxrwx (그대로, 안내만)
```

## 묶음 10: 홈∗스·K∗손보 설치 파일 4개 제품 (2026-12-08 15:00~15:07)

스크립트 `tools/gui-session8.sh`. 앱 0.3.0 + 목록 확장(유니버설, 임시 서명). gg-r∗∗nk(R∗∗N K 설치 후 재시동)를 복제하고
IPin∗∗∗e, Mag∗∗∗i∗e4NX, AO∗ 방화벽을 SSH `sudo installer`로 더 설치한 뒤(재시동 없음) 네 제품을 골라 지웠다.

### gg-verify-h∗m∗∗ax 지우기 전 → 뒤

```
인증서(시스템): R∗∗N K CA 31CB54CD…, I∗∗∗RE∗EN CA 6DAC64CC…(설치 때 생성), D∗∗∗mse∗urity ROOT CA 0BAFEC00… → 모두 없음
영수증 8개(i∗∗∗re∗en.IPin∗∗∗e, d∗∗∗mse∗urity.Mag∗∗∗i∗e4NX, mygreatcompany.pkg.k∗p∗∗adrelease, ah∗l∗b.firewall.* 5개) → 없음
launchd: com.i∗∗∗re∗en.n∗∗daemon, com.ao∗.firewalld(system), com.r∗∗nwiz.r∗∗nk, com.d∗∗∗mse∗urity.Mag∗∗∗i∗e4NX(gui) → 없음
프록시(Ethernet): *.local, 169.254/16, R∗∗N K 10개(57337 중복), 127.0.0.1:21300, 127.0.0.1:21400 → *.local, 169.254/16
경로 12개 → 모두 없음. 남아야 함: /Applications/Ah∗L∗b, /Applications/Ah∗L∗b/ASP → 있음
남음: launchd 설정 "com.d∗∗∗mse∗urity.Mag∗∗∗i∗e4NX" => enabled (설치 스크립트의 load -w)
```

**문제 하나:** `com.ao∗.firewallAgent`가 시스템 영역에 남아 지워진 실행 파일로 다시 떠 있었다(PID 3102, root, 마지막 종료 -15).
설치 후 스크립트가 `sudo -u $USER launchctl load /Library/LaunchAgents/com.ao∗.firewallAgent.plist`로 올리는데,
명령줄 설치에서는 `$USER`가 root라 시스템 영역에 올라간다. 목록은 사용자 영역(`gui/501`)에서만 내렸고,
프로세스를 끄자 launchd가 KeepAlive로 다시 띄웠다. 재시동하면 plist가 없어 사라진다.

고침: 목록에 같은 레이블을 시스템 영역으로도 넣었다. 루트 스크립트와 같은 `bootout`·`killexact` 함수로 SSH에서 확인했다.

```
gg-ao∗(재시동 뒤, 사용자 영역):     전 system=0 gui=1 → bootout gui/501, system 모두 0 → 후 0/0, 프로세스 없음
gg-ao∗-sys(명령줄 설치 직후, 시스템 영역): 전 system=1 gui=0 → bootout 모두 0 → 10초 뒤 0/0, 프로세스 없음
```

## 묶음 13: KSC∗∗∗∗elay nx 2024판 (2026-12-08 16:06~16:08)

스크립트 `tools/gui-session9.sh`. 앱 0.4.0 + KSC∗∗∗∗elay nx 항목(유니버설, 임시 서명). gg-ksc∗∗∗∗elay-2024(하∗은행 개인 사이트판 SSH 설치 후 재시동)를
복제해 KSC∗∗∗∗elay nx, To∗∗∗En EX, Cro∗∗∗X Service 세 항목을 골라 지웠다.

### gg-verify-ks 지우기 전 → 뒤

```
경로: KSC∗∗∗∗elay 3개(/Applications/KSC∗∗∗∗elay, r∗∗nsecure/nx∗∗∗ele∗scert, Cro∗∗∗X/to∗∗∗enex/nx∗∗∗ele∗scert.json),
      To∗∗∗En EX 5개, Cro∗∗∗X Service 3개 → 모두 없음
인증서(시스템): i∗iL∗∗E Cro∗∗∗X RootCA2 DC2F16A0… → 없음
영수증: com.r∗∗nsecure.KSC∗∗∗∗elayInstaller, kr.co.i∗il∗∗e.pkg.Cro∗∗∗XPackage, kr.co.i∗il∗∗e.pkg.Cro∗∗∗XServicePackage → 없음
프로세스: Cro∗∗∗XService ×2 → 없음
남아야 함: /Library/Application Support/r∗∗nsecure, /Applications/Cro∗∗∗X, /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X,
          NativeMessagingHosts/com.apple.passwordmanager.json → 모두 있음
```

## 묶음 14: 쿠∗ i∗∗SService (2026-12-08 16:14~16:17)

스크립트 `tools/gui-session10.sh`. 앱 0.4.0 + i∗∗SService 항목. gg-i∗∗s-run(SSH 설치 후 앱을 한 번 연 상태)을 창으로 다시 띄우고
i∗∗SService를 사용자 세션에서 실행한 뒤 구라청소기로 지웠다.

```
프로세스 i∗∗SService(PID 373, *:35751 대기), /Applications/i∗∗SService.app, 영수증 com.coo∗∗n.i∗∗SService → 모두 없음
gui 앱 레이블 application.com.coo∗∗n.i∗∗SService… → 없음(프로세스와 함께 사라짐)
```


## 묶음 17: S∗g∗∗∗rea SK∗∗rtService (2026-12-08 17:30~17:34)

점검 스크립트 `tools/check-sk∗∗rt.sh`. 앱 0.5.0 + SK∗∗rtService 항목(유니버설, 임시 서명). gg-sk∗∗rt(화면 설치·신뢰 입력 후 재시동)를
gg-verify-sk∗∗rt로 복제해 띄우고, 구라청소기를 사용자 세션에서 열어 SK∗∗rtService를 지웠다. 화면 클릭은 computer use, 비밀번호 창 두 번(사용자 신뢰 지우기, 관리자)은 소유자가 입력했다.

- 찾은 항목: 실행 중인 프로그램(PID 477), 경로 6개, 인증서 Root(발급일 2026-12-07, 신뢰됨). 확인 창 문구 "인증서 신뢰 설정을 지우려고 macOS 확인 창이 먼저 1번 뜹니다"가 실제와 같았다
- 가상 맥 알림 배너(App Update Required 등)가 확인 창의 버튼을 가려 구라청소기 창을 옮겨서 눌렀다

```
프로세스 SK∗∗rtService(127.0.0.1:14098), /Applications/SK∗∗rtService.app, ~/Library/SK∗∗rt, ~/Library/S∗g∗∗∗rea/SK∗∗rtSecurityService,
~/Library/sa∗t∗∗go/{configuration.Sa∗t∗∗go, rootCertificate.der, sslCertificate.der} → 모두 없음
로그인 키체인 Root(EA717765…) → 없음, 사용자 신뢰 → "No Trust Settings were found"
남아야 함: ~/Library/S∗g∗∗∗rea, ~/Library/sa∗t∗∗go(빈 폴더), ~/Library/Preferences/NPKI(파일 24개 그대로) → 모두 있음
백그라운드 항목 SK∗∗rtService(enabled) → 남음(화면 안내 대상)
```

## 묶음 19: 예전 V∗∗ap∗rt (2026-12-08 18:05~18:17)

점검 스크립트 `tools/check-o∗d∗∗ra.sh`. 앱 0.5.0 + V∗∗ap∗rt 예전 판 보강(유니버설, 임시 서명). gg-o∗d∗∗ra(부∗은행 플러그인판 위에
하∗ 기업 G3 2022판을 SSH로 설치하고 재시동, `old-versions.md`)를 gg-verify-o∗d∗∗ra로 복제해 화면 있게 띄우고, 구라청소기를 사용자 세션에서 열었다.
다른 작업이 띄운 Tart 창(gg-os13)이 먼저 떠 있어 computer use가 검증 창을 잡지 못했고, 소유자가 직접 V∗∗ap∗rt G3를 골라 지우고 비밀번호를 입력했다.

```
/Applications/V∗∗ap∗rt, /Library/LaunchAgents/com.w∗z∗∗ra.v∗∗ap∗rt.plist, /Library/Internet Plug-Ins/V∗∗ap∗rt.plugin(번들) → 모두 없음
설치 기록 com.w∗z∗∗ra.v∗∗ap∗rt.v∗∗ap∗rt.{vp∗0ha∗∗l∗r,V∗∗ap∗rt,Uninstaller}.pkg → 모두 없음
시스템 키체인 W∗Z∗∗RA-CA-SHA2(9DE8690D…), 127.0.0.1(4B5FC928…) → 모두 없음
launchd gui/501/com.w∗z∗∗ra.v∗∗ap∗rt, 프로세스, 127.0.0.1:16105 대기 → 모두 없음
프록시 예외(Ethernet) ["*.local 169.254/16", "127.0.0.1:16105"] → ["*.local", "169.254/16"]
남아야 함: /Library/Internet Plug-Ins, /Library/LaunchAgents → 있음
```
- 관리자 신뢰는 SSH 설치라 처음부터 없었다. 고정 인증서의 관리자 신뢰를 지우는 경로는 An∗S∗∗n(H∗n∗om With Root Authority, 지문 매칭)에서 이미 확인했다
- 제거 전후 기록 비교에서 바뀐 것은 위 항목과 애플 업데이트(MRT·XProtect·Rosetta 업데이트 파일)뿐이다

## 묶음 21: V∗∗ap∗rt 4.0.1.0 (2026-12-08 18:29~18:39)

점검 스크립트 `tools/check-k∗s.sh`. 앱 0.5.0 + V∗∗ap∗rt 4.0.1.0 폴더 추가(유니버설, 임시 서명). 측정한 gg-k∗s(`securities-batch.md` 묶음 20, 재시동 뒤)에서
그대로 구라청소기를 사용자 세션에서 열었다. 다른 작업의 Tart 창(gg-os15)이 떠 있어 소유자가 직접 V∗∗ap∗rt G3를 골라 지우고 비밀번호를 입력했다.

```
/Applications/V∗∗ap∗rt, /Library/LaunchAgents/com.w∗z∗∗ra.v∗∗ap∗rt.plist, /Library/Application Support/w∗z∗∗ra/v∗∗ap∗rt(파일 3개) → 모두 없음
설치 기록 com.w∗z∗∗ra.vp∗0ha∗∗l∗r → 없음
시스템 키체인 V∗∗AP∗RT-CA(E6D9BD43…), 127.0.0.1(99D778ED…) → 모두 없음
launchd gui/501/com.w∗z∗∗ra.v∗∗ap∗rt, 프로세스, 127.0.0.1:16105 대기 → 모두 없음
프록시 예외(Ethernet) ["*.local 169.254/16", "127.0.0.1:16105"] → ["*.local", "169.254/16"]
남아야 함: /Library/Application Support/w∗z∗∗ra → 있음(빈 폴더)
```
- 관리자 신뢰는 SSH 설치라 처음부터 없었다
- 제거 전후 기록 비교에서 바뀐 것은 위 항목과 애플 쪽 정리(XProtect, 진단 기록)뿐이다

## 묶음 23: K∗yS∗a∗p Biz (2026-12-09 00:58~01:01)

스크립트 `tools/gui-session11.sh`. 앱 0.6.0 + K∗yS∗a∗p Biz 항목(arm64, 임시 서명). gg-ks∗∗z(우∗카드 2.2 SSH 설치 후 재시동, `web-sweep.md` 묶음 22)를
복제하고 국∗연금 EDI 2.1을 SSH로 더 설치한 뒤, 소유자가 K∗yS∗a∗p Biz, To∗∗∗En EX, Cro∗∗∗X Service를 골라 지우고 비밀번호를 입력했다.
2.1을 덧설치하면 같은 설치 기록 ID(`com.r∗∗nsecure.KS∗∗z`)의 업그레이드로 처리되어 `K∗yS∗a∗p biz v2.2` 폴더가 먼저 지워진다. 그래서 이 묶음은 2.1 폴더로 확인했다.

```
경로: K∗yS∗a∗p Biz 4개(/Applications/K∗yS∗a∗p biz v2.1, r∗∗nsecure/biz, /Library/Frameworks/KS∗∗zApp.framework, Cro∗∗∗X/to∗∗∗enex/biz.json),
      To∗∗∗En EX 5개, Cro∗∗∗X Service 3개 → 모두 없음
인증서(시스템): i∗iL∗∗E Cro∗∗∗X RootCA2 DC2F16A0… → 없음
설치 기록: com.r∗∗nsecure.KS∗∗z → 없음
launchd gui/501/kr.co.i∗il∗∗e.cro∗∗∗x-service, 프로세스 Cro∗∗∗XService ×2 → 모두 없음
남아야 함: /Library/Application Support/r∗∗nsecure, /Applications/Cro∗∗∗X, /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X,
          NativeMessagingHosts/com.apple.passwordmanager.json → 모두 있음
```
- 제거 전후 기록 비교에서 바뀐 것은 위 항목, 구라청소기 자체 파일(앱·설정), 애플 쪽 정리(IdentityServices)뿐이다

## 묶음 25: To∗∗∗En nx∗ir∗∗∗ll + K∗yS∗a∗p Biz 2.2 (2026-12-09 01:14~01:17)

스크립트 `tools/gui-session12.sh`. 앱 0.6.0 + K∗yS∗a∗p Biz·To∗∗∗En nx∗ir∗∗∗ll 항목(arm64, 임시 서명). gg-n∗∗w(우∗국예금 nx∗ir∗∗∗ll SSH 설치 후 재시동, `web-sweep.md` 묶음 24)를
복제하고 우∗카드 K∗yS∗a∗p Biz 2.2를 SSH로 더 설치한 뒤, 소유자가 네 항목(To∗∗∗En nx∗ir∗∗∗ll, K∗yS∗a∗p Biz, To∗∗∗En EX, Cro∗∗∗X Service)을 골라 지우고 비밀번호를 입력했다.
묶음 23에서 확인하지 못한 `K∗yS∗a∗p biz v2.2` 폴더를 여기서 확인했다.

```
경로: K∗yS∗a∗p Biz 4개(/Applications/K∗yS∗a∗p biz v2.2 포함), nx∗ir∗∗∗ll 5개(/Applications/r∗∗nsecure/To∗∗∗Ennx∗ir∗∗∗ll, /Library/Extensions/T∗∗WNet.kext,
      /Library/LaunchDaemons/com.o∗xk∗∗∗el.T∗∗WNet.plist, Cro∗∗∗X/to∗∗∗enex/nx∗ir∗∗∗ll, nx∗ir∗∗∗ll.json), To∗∗∗En EX 5개, Cro∗∗∗X Service 3개 → 모두 없음
launchd: system/com.o∗xk∗∗∗el.T∗∗WNet, gui/501/kr.co.i∗il∗∗e.cro∗∗∗x-service → 없음. 프로세스 Cro∗∗∗XService ×2 → 없음
설치 기록 4개(com.r∗∗nsecure.KS∗∗z, com.r∗∗nsecure.To∗∗∗En-nx∗ir∗∗∗ll, kr.co.i∗il∗∗e.pkg.Cro∗∗∗XPackage, kr.co.i∗il∗∗e.pkg.Cro∗∗∗XServicePackage) → 없음
인증서(시스템): i∗iL∗∗E Cro∗∗∗X RootCA2 DC2F16A0… → 없음. 적재된 커널 확장: 처음부터 없음
남아야 함: /Library/Application Support/r∗∗nsecure, /Applications/r∗∗nsecure, /Applications/Cro∗∗∗X, /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X,
          NativeMessagingHosts/com.apple.passwordmanager.json → 모두 있음
남음: launchd 설정 "com.o∗xk∗∗∗el.T∗∗WNet" => enabled (설치 스크립트의 load -w, Mag∗∗∗i∗e4NX와 같다)
```
- 제거 전후 기록 비교에서 바뀐 것은 위 항목, 구라청소기 자체 파일(앱·설정), 애플 쪽 기록(사용 시간·추천·홈 에너지)뿐이다
