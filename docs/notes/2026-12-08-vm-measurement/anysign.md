# SoftForum AnySign4PC 1.1.5.3 가상 맥 실측 (2026-12-08 새벽, macOS 27.2 VM)
설치 파일: https://download.softforum.com/Published/AnySign/v1.1.5.0/anysign4pc_mac_universal.pkg (주소 출처: GuraKilla)
Developer ID Installer: Hancom WITH Inc. (5R777FVMKA), 공증, 서명 2026-09-21. 설치 방식: SSH.

## 목록에 없음
- **LaunchDaemon /Library/LaunchDaemons/com.softforum.anysign.plist** (Label com.softforum.anysign, system). AnySign4PC.app/Contents/MacOS/AnySign.ex 가 root 로 돎. 지금 목록으로 지우면 데몬 plist 가 남음(조사 노트 지적 확인).
- 영수증 com.softforum.anysign4pc
- root 홈(데몬이 root 라 실사용자 맥에서도 생길 것으로 봄):
  - /private/var/root/.AnySign4PC/ (config, log, preference.cfg)
  - /private/var/root/.softforum/certstorage/{ca,root,user}/ — 인증서 저장소. user/<해시>/cert.der + key.der 가 새 가상 맥에도 생김(배포물 또는 생성물). 실사용자 맥에서는 사용자 인증서가 들어갈 수도 있는 자리라 지울지 결정 필요.
  - /private/var/root/.npki_pkcs11.cnf
- **프록시 예외에 localhost 추가**(모든 네트워크 서비스 대상이지만 서비스 이름의 공백 처리 버그로 일부만). 메인 맥 Wi-Fi·iPhone USB 의 localhost 항목 출처로 보임.

## 인증서
- CN=Hancom With Root Authority, OU=Research and development office, O=Hancom With Inc., C=KR — 자체 서명, **고정**(2025-12-23 ~ 2045), SHA-1 **D4E067B2944B7E098A5A7B4ABCADE95B4705435A** (조사 노트에서 "SHA-1 미공개"였던 것). postinstall 이 add-trusted-cert -d -r trustRoot (SSH 설치라 실패).

## 기타
- 제거 앱 Uninstaller_AnySign4PC.app 은 postinstall 이 앱 안에서 옮겨 만듦(영수증 밖).
- 파이어폭스: /Users/* 전체를 돌며 프로필 NSS DB 에 인증서 추가 시도.
- 대기 포트 127.0.0.1:31026, 31027 (root)
