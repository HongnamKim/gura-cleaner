# V∗∗ap∗rt G3 가상 맥 실측 (2026-12-08 새벽, macOS 27.2 VM)
설치 파일: https://download.k∗∗tar.com/security/w∗z∗∗ra/v∗∗ap∗rt/g3/v∗∗ap∗rt-g3.pkg (주소 출처: GuraKilla products.json, K∗ 도메인)
Developer ID Installer: W∗Z∗∗RA Co., Ltd. (C86MGS2A3T), 공증, 서명 2023-03-20. 설치 방식: SSH.

## 흔적
- /Applications/V∗∗ap∗rt (v∗∗ap∗rt.app, Uninstaller.app)
- /Library/LaunchAgents/com.w∗z∗∗ra.v∗∗ap∗rt.plist → 앱 안 plist 심볼릭 링크. Label com.w∗z∗∗ra.v∗∗ap∗rt (gui)
- **~/.w∗z∗∗ra/{v∗∗ap∗rt.crt, v∗∗ap∗rt.dat, v∗∗ap∗rt_ca.crt}** — 사용자 홈 점 폴더. G 레지스트리의 /Library/Application Support/w∗z∗∗ra/v∗∗ap∗rt 는 이번 설치에 없음.
- 영수증 com.w∗z∗∗ra.vp∗0ha∗∗l∗r
- 인증서(시스템 키체인, 설치마다 생성, 20년): C=KR, O=W∗Z∗∗RA, CN=V∗∗AP∗RT-CA (자체 서명 CA) + CN=127.0.0.1 leaf(issuer V∗∗AP∗RT-CA). 신뢰 trustRoot / trustAsRoot (SSH 설치라 실패)
- **프록시 예외: 모든 네트워크 서비스에 127.0.0.1:16105 추가.** 이때 기존 항목을 한 덩어리로 합치는 버그: ExceptionsList 가 [*.local, 169.254/16] → ["*.local 169.254/16", 127.0.0.1:16105]. (프록시를 쓰는 사용자에게만 영향)
- 파이어폭스: 실행 중이면 종료 → NSS DB 에 CA 추가 → 재실행 (미측정)
- 대기 포트 127.0.0.1:16105, 16115
