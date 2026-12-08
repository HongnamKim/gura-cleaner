# MarkAny MaSafeViewer 1.0.4 가상 맥 실측 (2026-12-08 새벽, macOS 27.2 VM)
설치 파일: https://edi.nhis.or.kr/webedi/markany/bin/MaSafeViewer.pkg (건강보험 EDI install_pc.jsp 의 _baseURL)
SHA-256 263eb318…a0bb, Developer ID Installer: MarkAny Inc. (9N6VX5RKP7), 서명 2017-05-26, **애플 공증 없음**(브라우저로 받아 열면 Gatekeeper가 막을 것으로 봄). 설치 방식: SSH.

## 흔적
- /Applications/MaSafeViewer.app, /Applications/MDMBroker.app (조사 노트 B·M 기록과 일치)
- 영수증 com.markany.pkg.MaSafeViewer
- launchd·인증서·프록시·방화벽·대기 포트 없음
- postinstall 이 ~/Library/Preferences/com.apple.LaunchServices/com.apple.launchservices.secure.plist 에 .mdm2 확장자 처리 앱(com.markany.masafeviwer)을 추가하고 **이 파일 권한을 777 로 바꿈**. 앱을 지워도 남는 설정 변경. 사용자의 기본 앱 설정 파일이라 통째로 지우면 안 되고, 항목 하나만 빼거나 안내만 할 수 있음.
- 조사 노트 B만 적은 /Applications/MarkAnyEPS, /Library/markany*, launchd com.markany.* 은 이 설치 파일에서는 생기지 않음.
