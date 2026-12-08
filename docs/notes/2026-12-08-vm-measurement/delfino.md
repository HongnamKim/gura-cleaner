# WizIN-Delfino G3 가상 맥 실측 (2026-12-08 새벽, macOS 27.2 VM)
설치 파일: https://download.kbstar.com/security/wizvera/delfino/g3/delfino-g3.pkg (주소 출처: GuraKilla products.json, KB 도메인)
SHA-256 d19dd25a…2069, Developer ID Installer: WIZVERA Co., Ltd. (C86MGS2A3T), 공증, 서명 2024-04-25. 설치 방식: SSH.

## 흔적
- /Applications/Delfino (delfino.app, DelfinoUninstaller.app)
- /Library/LaunchAgents/com.wizvera.delfino.plist → 앱 안 plist 를 가리키는 **심볼릭 링크**(ln -s). Label com.wizvera.delfino (gui), 재시동 후 delfino 가 사용자 권한으로 돎.
- /Library/Application Support/wizvera/delfino/{delfino.crt, delfino.dat, delfino_ca.crt} (상위 wizvera 는 Veraport 와 공용 가능)
- **~/.delfino.conf** (사용자 홈 점 파일, 새로 확인)
- 영수증 com.wizvera.delfino
- 인증서(시스템 키체인, 설치마다 생성, 20년):
  - C=KR, O=WIZVERA, CN=DELFINO-CA — 자체 서명 CA
  - C=KR, O=WIZVERA, CN=127.0.0.1 — DELFINO-CA 가 발급한 leaf (CA:FALSE)
  - postinstall: CA 는 add-trusted-cert -d -r trustRoot, leaf 는 -r trustAsRoot (SSH 설치라 실패 → GUI 설치에서 관리자 신뢰 2건 예상)
- 파이어폭스: 실행 중이면 종료시키고 프로필 NSS DB 에 CA 를 certutil 로 넣은 뒤 다시 실행(가상 맥엔 파이어폭스 없음 → 미측정)
- 대기 포트 127.0.0.1:16107, 16117
- 프록시·방화벽 변경 없음
