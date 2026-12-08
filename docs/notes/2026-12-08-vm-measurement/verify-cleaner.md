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
