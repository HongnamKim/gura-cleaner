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
