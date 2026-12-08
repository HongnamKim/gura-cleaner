# 홈∗스 설치 파일 실측 (묶음 8, 2026-12-08 오후, macOS 27.2 VM)

설치 파일 주소: 홈∗스 "프로그램 설치안내" 페이지(`/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html`)의 맥 분기. 서버 `https://sesw.h∗m∗∗ax.go.kr/dn_dir/v∗∗ap∗rt/…`(CDN `h∗m∗∗ax.speedycdn.net`도 같은 크기).
설치 방식: SSH `sudo installer`(밤사이와 같음, 신뢰 설정은 사용자 상호작용이 없어 실패). 가상 맥은 gg-base 복제본(gg-ipin∗∗∗e, gg-mag∗∗∗i∗e, gg-r∗∗nk, gg-n∗s∗ml, gg-n∗∗cry∗t).

## IPin∗∗∗e LWS (`ipin∗∗∗e/N∗S_IPin∗∗∗eAgent.pkg`)
- SHA-256 415b28b5…cadf, Developer ID Installer: i∗∗∗re∗en co., Ltd. (BQNTQCRV77), 공증, 서명 2025-09-20
- `/Applications/IPin∗∗∗e.app`, `/Library/LaunchDaemons/com.i∗∗∗re∗en.n∗∗daemon.plist`(system), 영수증 **`com.i∗∗∗re∗en.IPin∗∗∗e`**
- 인증서: 설치 후 스크립트가 openssl로 `I∗∗∗RE∗EN CA`(이메일 H∗∗IM@I∗∗∗RE∗EN.CO.KR, 825일)를 새로 만들어 trustRoot로 넣음(SSH라 신뢰는 실패). 127.0.0.1 서버 인증서는 키체인에 넣지 않음
- 설치 후 스크립트가 지우는 예전 인증서: `-Z 7A852FB3EC54541E4378F3B18DC96BA2FAE08065`(예전 127.0.0.1), `-Z 5EB9DDE604DDAC82CE7E1EB55099FE7C3FC7737D`(3.0.0.19 CA), `-c "i∗∗∗re∗en ca"`
- 설치 전 스크립트가 지우는 예전 데몬: `com.n∗∗deamond.launchd`(`/Library/LaunchDaemons/com.n∗∗deamond.launchd.plist`)
- **프록시 예외 `127.0.0.1:21300`, `127.0.0.1:21400`** (모든 네트워크 서비스)
- N∗∗Daemon이 root로 `*:21300`(모든 주소)에서 대기
- 파이어폭스가 실행 중이면 `kill -9`로 끄고 NSS DB에 CA를 넣음(미측정)

## Mag∗∗∗i∗e4NX (`magic-pki/Mag∗∗∗i∗e4NX.pkg`)
- SHA-256 61f24833…c7fc, Developer ID Installer: D∗∗∗mSe∗urity (PVRBEFNNC6), 공증, 서명 2023-12-20, pkg-ref `com.d∗∗∗mse∗urity.Mag∗∗∗i∗e4NX`
- `/Applications/Mag∗∗∗i∗e4NX/{Mag∗∗∗i∗e4NX.app, Uninstaller.app}`, `/Library/LaunchAgents/com.d∗∗∗mse∗urity.Mag∗∗∗i∗e4NX.plist`(앱 안 plist 심볼릭 링크, gui `com.d∗∗∗mse∗urity.Mag∗∗∗i∗e4NX`, `load -w`), 영수증 `com.d∗∗∗mse∗urity.Mag∗∗∗i∗e4NX`
- 인증서: D∗∗∗mse∗urity ROOT CA `0BAFEC00CC085C92F94FD1F2DECA2374C72EFFDA`(앱 안 `d∗∗∗mse∗urity-rootca.der`, 고정. fake-root 값과 같음). trustRoot(SSH라 실패)
- 설치 전 스크립트가 예전 홈∗스판 `/Applications/NTSMag∗∗∗i∗eNP.app`, `/Library/LaunchAgents/com.d∗∗∗mse∗urity.NTSMag∗∗∗i∗eNP.plist`를 지움
- 사용자 권한으로 127.0.0.1:42235 대기. 프록시·방화벽 변경 없음
- 파이어폭스 NSS DB에 CA 추가(미측정)

## R∗∗N K (`k∗p∗∗ad/r∗∗nk-2018.pkg`)
- SHA-256 e5d2b262…fcb1, Developer ID Installer: CH∗∗G ∗EE ∗YU (7563BC4TLZ), **공증 없음**, 서명 2017-12-18
- `/Applications/r∗∗nk/{r∗∗nk.app, uninstall.app}`, `/Library/LaunchAgents/com.r∗∗nwiz.r∗∗nk.plist`(심볼릭 링크, gui `com.r∗∗nwiz.r∗∗nk`), 영수증 `com.mygreatcompany.pkg.k∗p∗∗adrelease`
- 인증서: `CN=R∗∗N K CA, OU=Research and Development Division, O=R∗∗NWIZ Inc., C=KR` `31CB54CD746ADECEEABDBE304FBD7166811C9246`(앱 안 `r∗∗nca.crt`, 고정, 2017-07-11 ~ 2027-07-09)
- **프록시 예외 10개**: `127.0.0.1:` 47317, 47337, 47139, 47159, 57317, 57337, 57318, 57337(중복), 57419, 57439. 이더넷 주소가 있는 서비스에만 넣음
- 파이어폭스 cert8.db에 CA 추가(미측정)

## NTSM∗g∗c∗MLSecurityNP, N∗S∗∗∗eC∗∗ptNP (`magic-xml/…`, `n∗s-crypto/…`)
- SHA-256 5b8238d6…45d0, a5fa1dda…58ee. Developer ID Installer: D∗∗∗mSe∗urity, **서명 인증서 만료**
- 둘 다 설치 실패: "The package is attempting to install content to the system volume." 지금 macOS에는 설치되지 않으므로 목록에 넣지 않음

# 묶음 9 (같은 날, 같은 방식)

## Ah∗L∗b Online Security 방화벽 (`http://ah∗l∗bdownload.nefficient.co.kr/ao∗/sup/a∗s∗ire∗∗ll.dmg`, K∗손보 안내)
- Developer ID Installer: Ah∗L∗b, INC. (G99MLRF664), **공증 없음**, 서명 2017-08-11. 제목 "AO∗ Firewall"
- 설치 기록 5개: `com.ah∗l∗b.firewall.ah∗l∗bFirewall.com.ao∗.firewallAgent.pkg`, `…com.ao∗.firewalld.pkg`, `com.ah∗l∗b.firewall.ah∗l∗bOnlineSecurityFirewall.Ah∗L∗b.pkg`, `…npa∗sm∗r.pkg`, `com.ah∗l∗b.firewall.a∗s∗ire∗∗ll.integrity.pkg`
- `/Applications/Ah∗L∗b/ASP/Firewall/{ah∗l∗bfwd, ah∗l∗bfwAgent, ah∗l∗bfwStatus.app, apfctl, apfctl.conf, license.txt, Uninstaller.app}`, `/Library/Internet Plug-Ins/npa∗sm∗r.plugin`
- `/Library/LaunchDaemons/com.ao∗.firewalld.plist`(Program `…/ah∗l∗bfwd`, 인자 0번이 `/tmp/ah∗l∗bfwd`라 ps에는 이 이름으로 보임, 출력 `/var/log/ao∗.log`, `/var/log/a∗s∗rr.log`), `/Library/LaunchAgents/com.ao∗.firewallAgent.plist`(Program `…/ah∗l∗bfwAgent`)
- 재시동 뒤 두 프로세스 모두 실행 중(실행 파일은 `/Applications/Ah∗L∗b/ASP/Firewall/` 아래, lsof로 확인)
- 인증서·프록시·방화벽 예외·시스템 확장 변경 없음
- 제작사 제거 앱(`ah∗l∗bfwUninstaller`) 문자열: `/Applications/Ah∗L∗b/ASP/Firewall/`, `/Library/Internet Plug-Ins/npa∗sm∗r.plugin/`, 두 plist, `/Users/%@/Library/Application Support/Ah∗L∗b/ASP/Firewall/`, `/Users/%@/Library/Preferences/com.ah∗l∗b.firewallStatus.plist`, `launchctl unload …`. 상위 `Ah∗L∗b` 폴더는 지우지 않음

## Mag∗∗∗i∗e4NX 나∗∗터판 (`https://www.g2∗.go.kr/Mag∗∗∗i∗e4Web/ML∗W∗b/install_bin/Mag∗∗∗i∗e4NX_230913.pkg`)
- D∗∗∗mSe∗urity (PVRBEFNNC6), 공증, 서명 2023-07-13
- 앱 폴더, LaunchAgent, 설치 기록 `com.d∗∗∗mse∗urity.Mag∗∗∗i∗e4NX`, 루트 `0BAFEC00…` 모두 홈∗스판과 같음

