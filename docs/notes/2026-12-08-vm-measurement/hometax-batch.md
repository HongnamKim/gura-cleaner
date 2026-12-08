# 홈택스 설치 파일 실측 (묶음 8, 2026-12-08 오후, macOS 27.2 VM)

설치 파일 주소: 홈택스 "프로그램 설치안내" 페이지(`/html/pp/veraport/html/nx_veraportView.html`)의 맥 분기. 서버 `https://sesw.hometax.go.kr/dn_dir/veraport/…`(CDN `hometax.speedycdn.net`도 같은 크기).
설치 방식: SSH `sudo installer`(밤사이와 같음, 신뢰 설정은 사용자 상호작용이 없어 실패). 가상 맥은 gg-base 복제본(gg-ipinside, gg-magicline, gg-raonk, gg-ntsxml, gg-ntscrypt).

## IPinside LWS (`ipinside/NWS_IPinsideAgent.pkg`)
- SHA-256 415b28b5…cadf, Developer ID Installer: interezen co., Ltd. (BQNTQCRV77), 공증, 서명 2025-09-20
- `/Applications/IPinside.app`, `/Library/LaunchDaemons/com.interezen.nwsdaemon.plist`(system), 영수증 **`com.interezen.IPinside`**
- 인증서: 설치 후 스크립트가 openssl로 `INTEREZEN CA`(이메일 HJKIM@INTEREZEN.CO.KR, 825일)를 새로 만들어 trustRoot로 넣음(SSH라 신뢰는 실패). 127.0.0.1 서버 인증서는 키체인에 넣지 않음
- 설치 후 스크립트가 지우는 예전 인증서: `-Z 7A852FB3EC54541E4378F3B18DC96BA2FAE08065`(예전 127.0.0.1), `-Z 5EB9DDE604DDAC82CE7E1EB55099FE7C3FC7737D`(3.0.0.19 CA), `-c "interezen ca"`
- 설치 전 스크립트가 지우는 예전 데몬: `com.nwsdeamond.launchd`(`/Library/LaunchDaemons/com.nwsdeamond.launchd.plist`)
- **프록시 예외 `127.0.0.1:21300`, `127.0.0.1:21400`** (모든 네트워크 서비스)
- NWSDaemon이 root로 `*:21300`(모든 주소)에서 대기
- 파이어폭스가 실행 중이면 `kill -9`로 끄고 NSS DB에 CA를 넣음(미측정)

## MagicLine4NX (`magic-pki/MagicLine4NX.pkg`)
- SHA-256 61f24833…c7fc, Developer ID Installer: DreamSecurity (PVRBEFNNC6), 공증, 서명 2023-12-20, pkg-ref `com.dreamsecurity.MagicLine4NX`
- `/Applications/MagicLine4NX/{MagicLine4NX.app, Uninstaller.app}`, `/Library/LaunchAgents/com.dreamsecurity.MagicLine4NX.plist`(앱 안 plist 심볼릭 링크, gui `com.dreamsecurity.MagicLine4NX`, `load -w`), 영수증 `com.dreamsecurity.MagicLine4NX`
- 인증서: Dreamsecurity ROOT CA `0BAFEC00CC085C92F94FD1F2DECA2374C72EFFDA`(앱 안 `dreamsecurity-rootca.der`, 고정. fake-root 값과 같음). trustRoot(SSH라 실패)
- 설치 전 스크립트가 예전 홈택스판 `/Applications/NTSMagicLineNP.app`, `/Library/LaunchAgents/com.dreamsecurity.NTSMagicLineNP.plist`를 지움
- 사용자 권한으로 127.0.0.1:42235 대기. 프록시·방화벽 변경 없음
- 파이어폭스 NSS DB에 CA 추가(미측정)

## RAON K (`kupload/raonk-2018.pkg`)
- SHA-256 e5d2b262…fcb1, Developer ID Installer: CHUNG HEE RYU (7563BC4TLZ), **공증 없음**, 서명 2017-12-18
- `/Applications/raonk/{raonk.app, uninstall.app}`, `/Library/LaunchAgents/com.raonwiz.raonk.plist`(심볼릭 링크, gui `com.raonwiz.raonk`), 영수증 `com.mygreatcompany.pkg.kuploadrelease`
- 인증서: `CN=RAON K CA, OU=Research and Development Division, O=RAONWIZ Inc., C=KR` `31CB54CD746ADECEEABDBE304FBD7166811C9246`(앱 안 `raonca.crt`, 고정, 2017-07-11 ~ 2027-07-09)
- **프록시 예외 10개**: `127.0.0.1:` 47317, 47337, 47139, 47159, 57317, 57337, 57318, 57337(중복), 57419, 57439. 이더넷 주소가 있는 서비스에만 넣음
- 파이어폭스 cert8.db에 CA 추가(미측정)

## NTSMagicXMLSecurityNP, NTSFileCryptNP (`magic-xml/…`, `nts-crypto/…`)
- SHA-256 5b8238d6…45d0, a5fa1dda…58ee. Developer ID Installer: DreamSecurity, **서명 인증서 만료**
- 둘 다 설치 실패: "The package is attempting to install content to the system volume." 지금 macOS에는 설치되지 않으므로 목록에 넣지 않음

# 묶음 9 (같은 날, 같은 방식)

## AhnLab Online Security 방화벽 (`http://ahnlabdownload.nefficient.co.kr/aos/sup/aosfirewall.dmg`, KB손보 안내)
- Developer ID Installer: AhnLab, INC. (G99MLRF664), **공증 없음**, 서명 2017-08-11. 제목 "AOS Firewall"
- 설치 기록 5개: `com.ahnlab.firewall.ahnlabFirewall.com.aos.firewallAgent.pkg`, `…com.aos.firewalld.pkg`, `com.ahnlab.firewall.ahnlabOnlineSecurityFirewall.AhnLab.pkg`, `…npaosmgr.pkg`, `com.ahnlab.firewall.aosFirewall.integrity.pkg`
- `/Applications/AhnLab/ASP/Firewall/{ahnlabfwd, ahnlabfwAgent, ahnlabfwStatus.app, apfctl, apfctl.conf, license.txt, Uninstaller.app}`, `/Library/Internet Plug-Ins/npaosmgr.plugin`
- `/Library/LaunchDaemons/com.aos.firewalld.plist`(Program `…/ahnlabfwd`, 인자 0번이 `/tmp/ahnlabfwd`라 ps에는 이 이름으로 보임, 출력 `/var/log/aos.log`, `/var/log/aoserr.log`), `/Library/LaunchAgents/com.aos.firewallAgent.plist`(Program `…/ahnlabfwAgent`)
- 재시동 뒤 두 프로세스 모두 실행 중(실행 파일은 `/Applications/AhnLab/ASP/Firewall/` 아래, lsof로 확인)
- 인증서·프록시·방화벽 예외·시스템 확장 변경 없음
- 제작사 제거 앱(`ahnlabfwUninstaller`) 문자열: `/Applications/AhnLab/ASP/Firewall/`, `/Library/Internet Plug-Ins/npaosmgr.plugin/`, 두 plist, `/Users/%@/Library/Application Support/AhnLab/ASP/Firewall/`, `/Users/%@/Library/Preferences/com.ahnlab.firewallStatus.plist`, `launchctl unload …`. 상위 `AhnLab` 폴더는 지우지 않음

## MagicLine4NX 나라장터판 (`https://www.g2b.go.kr/MagicLine4Web/ML4Web/install_bin/MagicLine4NX_230913.pkg`)
- DreamSecurity (PVRBEFNNC6), 공증, 서명 2023-07-13
- 앱 폴더, LaunchAgent, 설치 기록 `com.dreamsecurity.MagicLine4NX`, 루트 `0BAFEC00…` 모두 홈택스판과 같음

