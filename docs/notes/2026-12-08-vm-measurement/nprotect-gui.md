# 묶음 3: nProtect Online Security V1 화면 설치 (2026-12-08 오전, gg-gui-nprotect = gg-base 복제)
설치 파일 SHA-256 8c8667ce…04a5 (밤사이와 같음).

## 설치 파일이 Gatekeeper 에 막힘 (첫 시도)
- dmg 안의 pkg 에 제작사가 dmg 를 만들 때 묻은 격리 표시 `com.apple.quarantine: 0081;68d2671f;Chrome;` 가 들어 있음.
- 이 가상 맥에서 pkg 를 열자 Gatekeeper 가 거부(spctl -t install: rejected, source=Notarized Developer ID), 사용자에게 OK 창만 뜨고 설치기가 열리지 않음.
- 같은 격리 표시를 붙인 AnySign pkg(공증본)도 똑같이 거부 → nProtect 고유 문제라기보다 이 가상 맥 Gatekeeper 동작(syspolicyd "Error checking with notarization daemon: 3"). 실제 맥에서도 그런지는 미확인.
- 격리 표시를 지운 복사본으로 다시 설치(묶음 1 과 같은 조건).

## 신뢰: 설치 중에 G3 사용자 신뢰가 생김
- 로그인 키체인 G3 `CN=INCA Internet Co., Ltd. G3` SHA-1 210153651D6F13C22A1D2D119E1120DC69DAF677, 사용자 신뢰 trustRoot(결과 1).
- authd: com.apple.trust-settings.user 를 nosmsgbox.app 이 요청해 승인(설치 중 01:54:21). 설치 비밀번호와 별도로 비밀번호 창 1번.
- 관리자 신뢰 없음.
- 재시동 2번 동안 비밀번호 창 없음, G3 SHA-1 그대로 → 신뢰가 있으면 재생성하지 않음(밤사이 SSH 설치에서는 신뢰가 없어 재시동마다 새로 만들었음).
- 영수증 32개(밤사이와 같음).

## 실행 파일이 모두 인텔 전용
nosmain, nosmsgbox, nosuiagt, nosudt, nosuninst(제작사 제거 앱), nosintgdmn(데몬) 모두 x86_64 만 → Rosetta 필요.
macOS 27.2 가 "App Update Required: … will not open in macOS 28" 알림을 nosmain·nosmsgbox 에 대해 띄움. 함께 "App Background Activity: INCA Internet Co., Ltd." 알림.
→ macOS 28 에서는 nProtect 와 그 제거 앱이 실행되지 않을 것. 남은 파일·인증서를 지울 수단으로 구라청소기 같은 도구가 필요해짐.

## 시스템 확장은 이번에도 활성화되지 않음
- nosmain 은 부팅 때 이미 실행 중(LSUIElement, 화면 없음). 열어도 확장 활성화 요청 없음(sysextd 에 activate 요청 기록 없음).
- nosmain 에 OSSystemExtensionRequest·NEFilterManager 사용 흔적 → 은행 사이트에서 보호를 시작할 때 요청하는 것으로 추정. 사이트 흐름 없이 재현하지 않고 중단.
