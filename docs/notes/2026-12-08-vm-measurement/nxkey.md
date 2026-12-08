# TouchEn nxKey 가상 맥 실측 (2026-12-08 새벽, macOS 27.2 VM)
설치 파일: https://download.raonsecure.com/TouchEnnxKey/current/mac/TouchEn_nxKey_Installer.pkg
SHA-256 eb4c4265…a264, Developer ID Installer: RaonSecure (9TKT2BJHQF), 공증, 서명 2026-09-11, 버전 1.0.0.20 (CrossEX touchenex 1.0.1.1550 동봉)
설치 방식: SSH `sudo installer`. preinstall/postinstall 이 셸이 아니라 Mach-O 실행 파일.

## 조사 노트(G 기록)와 일치
- launchd: com.raon.touchen.nxkey (system, /Library/LaunchDaemons/com.raon.touchen.nxkey.plist), com.raon.agent.touchen.nxkey·com.raon.touchen.UserAgent (gui, /Library/LaunchAgents/…, 재시동 후 적재)
- CrossEX: ~/Library/LaunchAgents/kr.co.iniline.crossex-service.plist (Label kr.co.iniline.crossex-service), /Applications/CrossEX/{crossex,touchenex}, /Library/Application Support/iniLINE/CrossEX/{crossex,touchenex}
- /Applications/TouchEn nxKey/TKUninstall.app, /Library/Application Support/raonsecure/TouchEn nxKey/ (TEK_Daemon, TEK_UserAgent.app, TKAgent.app, TKPref.app, dylib들, tmp/)
- 커널 확장 /Library/Extensions/TKVHD.kext (미적재, 승인 필요). /System/Library/Extensions 복사는 SIP로 실패. TKUKMD.kext 는 설치 안 됨.
- 브라우저 연결: /Library/Google/Chrome/NativeMessagingHosts/kr.co.raon.touchenex.json, /Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.raon.touchenex.firefox.json
- B가 적은 /Library/TEK_Daemon* 등 설치 잔여 사본은 postinstall 이 지워서 남지 않음.

## 새로 확인
1. 영수증 3개: com.raonsecure.pkg.nxkey + kr.co.iniline.pkg.CrossEXPackage + kr.co.iniline.pkg.CrossEXServicePackage (postinstall 이 /Library/CrossEXService_Install.pkg, /Library/raon_touchenex_Install.pkg 를 다시 installer 로 설치)
2. 인증서: CN=iniLINE CrossEXService RootCA, C=KR, ST=Seoul, L=Seoul, O=iniLINE Co., Ltd. — 자체 서명, **설치마다 생성**(notBefore 설치 하루 전, 20년), 시스템 키체인 + /Library/Application Support/iniLINE/CrossEX/crossex/rootCA.crt. 이번 SHA-1 BD061E0D…B8F1. 조사 노트의 고정 인증서 "iniLINE CrossEX RootCA2"(DC2F16A0…) 와 다름 → DN + 자체 서명 규칙 필요. 신뢰 설정은 SSH 설치에서 안 생김(GUI 확인 필요).
3. **/Library/Google 소유자 변경 버그**: postinstall 의 `chown -R 755 root:wheel /Library/Google` 때문에 /Library/Google 아래 전체(애플 iCloud 암호 연결 심볼릭 링크 포함, 실제 맥이면 GoogleSoftwareUpdate 도)가 UID 755 소유로 바뀜. `chmod -R 755 /Library/Google` 도 함께. 파일 삭제로 되돌릴 수 없는 변경.
4. /Library/Internet Plug-Ins/npraontouchenex.plugin → …/touchenex/npCrossExPlugin.plugin 심볼릭 링크
5. CrossEXService 가 127.0.0.1:34581 대기(사용자 권한)
6. 방화벽·프록시 변경 없음.

## 가상 맥
- gg-nxkey: 설치+재시동 상태, 커널 확장 미승인(내일 승인 시도: 시스템 설정 허용 + 복구 모드 보안 낮추기)
