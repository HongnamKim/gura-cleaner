# IN∗S∗∗E C∗o∗s∗eb EX 3.3.3.3 가상 맥 실측 (2026-12-08 새벽, macOS 27.2 VM)
설치 파일: https://bizbank.s∗∗nh∗n.com/sw/in∗∗∗ch/extension/down/C∗o∗s∗ebEX_3.3.3.3.pkg (주소 출처: GuraKilla, 신∗ 도메인)
Developer ID Installer: IN∗∗∗CH (BN4D26VM76), 공증, 서명 2023-10-11. 설치 방식: SSH.

## 목록 추정값 확인
- LaunchAgent Label com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc (gui) — 목록의 "추정" Label 이 맞음. plist 는 앱 안을 가리키는 심볼릭 링크.
- 프로세스 /Applications/C∗o∗s∗ebEX/IN∗S∗∗EC∗o∗s∗ebEXSvc.app/Contents/MacOS/IN∗S∗∗EC∗o∗s∗ebEXSvc — 목록의 추정 경로가 맞음.

## 목록에 없음 (메인 맥에도 남아 있는 것 *)
- /Library/Application Support/i∗iL∗∗E/C∗o∗s∗ebEX/ * (C∗o∗s∗ebEXSvc/.res/{CertGen, inir∗∗t∗e∗t.cer, ini∗∗∗c.dat, …}, C∗o∗s∗ebEXUI.bundle)
- /Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/c∗o∗s∗ebex/ * (상위 Cro∗∗∗X 는 To∗∗∗En n∗K∗y 의 Cro∗∗∗X 와 공용 → 하위 c∗o∗s∗ebex 만)
- /Library/Frameworks/C∗o∗s∗ebEXFramework.framework
- /Library/Google/Chrome/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.json *
- /Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.firefox.json *
- 영수증 kr.co.in∗∗∗ch.pkg.C∗o∗s∗ebEX
- /private/var/root/Library/Preferences/in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist (SSH 설치 탓인지 GUI 에서 확인 필요)

## 인증서 — 목록의 고정 SHA-1 이 다른 맥에서는 안 맞음
- CN=In∗∗∗ch Root Authority - C∗o∗s∗eb EX, OU=PKI_DEV, O=IN∗∗∗CH, C=kr — 자체 서명 CA, **설치마다 생성**(CertGen, notBefore 설치일 0시, 10년). 이번 SHA-1 1F49B983…1F94.
  → 목록의 .sha1("D7E9ECDC…2F45") 는 개발 맥에서 생성된 값. DN + 자체 서명 규칙으로 바꿔야 다른 맥에서도 잡힘.
- CN=localhost, OU=PKI_DEV, O=IN∗∗∗CH, C=kr — 위 CA 가 발급한 leaf (SAN IP 127.0.0.1, DNS localhost). 신뢰 trustRoot / trustAsRoot (SSH 설치라 실패).

## 공동인증서 폴더
- postinstall 이 ~/Library/Preferences/NPKI/KISA/ 에 KISA 루트 인증서 2개(*.der)를 복사. NPKI 폴더를 보안 프로그램이 만든다는 실증. 안전 규칙 1(절대 안 지움) 유지.

## 기타
- 대기 포트 127.0.0.1:4441
- 프록시·방화벽 변경 없음
