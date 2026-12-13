# 애플 서명·공증 가상 맥 확인 결과 (2026-12-13)

설계 `docs/specs/2026-12-13-developer-id-signing-design.md`의 확인을 가상 맥에서 했다. 시험 릴리스는 임시 공개 저장소 `HongnamKim/gura-cleaner-sign-test`에 올렸고, 그 저장소를 보는 시험 빌드(`UPDATE_REPO_OVERRIDE`)로 확인했다. 실제 저장소에는 시험 릴리스를 올리지 않았다. 시험 저장소 `HongnamKim/gura-cleaner-sign-test`는 2026-12-13 시험이 끝난 뒤 지웠고, 가상 맥 복제본 `gg-sign`도 지웠다.

- 환경: 메인 맥 macOS 27.2(Apple Silicon), 가상 맥 `gg-sign`(`gg-base` 복제, macOS 27.2, 화면 영어)
- 새 앱: 0.7.1 시험 빌드. Developer ID Application: Hongnam Kim (5D95U85AK8), hardened runtime, 앱·DMG 공증과 staple
- 옛 앱: `main`(be4f83b)의 0.7.0 시험 빌드. ad-hoc 서명(지금 사용자들이 가진 앱과 같음)
- 0.7.1 zip은 실제 업데이트 서명 키로 서명했다(`docs/notes/update-signing-key.md` "시험에 쓴 버전 번호")

## 가상 맥 설정

`gg-base`는 처음부터 App Store 앱만 허용하는 설정이었다(`spctl --status -v`: `developer id disabled`). 이 설정에서는 공증된 DMG도 "App Store에서 받지 않아 열 수 없다"는 창과 함께 막힌다(`spctl -t open`: rejected, `source=Notarized Developer ID`). 예전 실측(`2026-12-08-vm-measurement/securities-batch.md`)에서 공증된 설치 앱이 막힌 것도 같은 이유다.

실제 맥의 기본값은 App Store와 확인된 개발자를 허용하는 쪽이라, 소유자 확인을 받아 복제본 `gg-sign`만 그 설정으로 바꿨다(시스템 설정 → 개인정보 보호 및 보안). 바꾼 뒤 `developer id enabled`.

## 처음 설치

가상 맥 Safari로 시험 릴리스의 DMG를 받았다.

| 확인 | 결과 |
|---|---|
| 받은 DMG | `com.apple.quarantine` 있음(Safari). `spctl -t open`: accepted, `source=Notarized Developer ID` |
| DMG 안의 앱 | `spctl -t exec`: accepted, `source=Notarized Developer ID` |
| 첫 실행(DMG 안에서 바로 실행) | "인터넷에서 받은 앱인데 열겠느냐, Apple이 악성 소프트웨어를 검사했고 찾지 못했다"는 확인 창이 한 번 뜸 → 열기. "확인되지 않은 개발자" 경고나 시스템 설정에서 따로 허용하는 단계는 없음 |
| [옮기기] | 응용 프로그램 폴더로 옮기는 안내가 뜨고, 옮긴 `/Applications/구라청소기.app`이 열림 |
| 옮긴 앱 | `TeamIdentifier=5D95U85AK8`, `spctl -t exec`: accepted, `source=Notarized Developer ID`. 격리 속성은 남아 있지만 허용됨 표시(`01c3`)라 다시 묻지 않음 |

앱·DMG·설정을 지우고 Safari로 다시 받아 한 번 더 설치했다(소유자 확인). 옮기기 안내가 뜨고 `/Applications`에서 정상으로 열렸다.

## 제거 (hardened runtime에서 관리자 권한)

하∗은행 KSC∗∗∗∗elay nx 설치 파일은 은행 서버가 연결을 끊어(curl 56) 받지 못해, 홈∗스 R∗∗N K(`r∗∗nk-2018.pkg`)로 시험했다.

| 확인 | 지우기 전 | 지운 뒤 |
|---|---|---|
| `/Applications/r∗∗nk` | 있음 | 없음 |
| `/Library/LaunchAgents/com.r∗∗nwiz.r∗∗nk.plist` | 있음 | 없음 |
| R∗∗N K CA `31CB54CD…`(시스템 키체인) | 1 | 0 |
| 실행 중인 R∗∗N K | 1 | 0 |

소유자가 앱에서 R∗∗N K를 골라 제거했고, 관리자 비밀번호 창(암호 `admin`)이 뜬 뒤 제거됐다. 서명·hardened runtime으로 바뀐 뒤에도 관리자 권한 제거가 그대로 동작한다.

## 업데이트 (ad-hoc 0.7.0 → 서명 0.7.1)

같은 가상 맥의 `/Applications`에 옛 앱(ad-hoc 0.7.0)을 넣고 열었다.

| 확인 | 결과 |
|---|---|
| 업데이트 버튼 | "업데이트 0.7.1" 버튼이 보임 |
| [업데이트] | 약 30초 안에 `/Applications`의 앱이 0.7.1로 바뀌고 다시 열림. 확인 창·비밀번호 창 없음(소유자 확인) |
| 바뀐 앱 | `TeamIdentifier=5D95U85AK8`, `codesign --verify --deep --strict` 통과, `spctl -t exec`: accepted, `source=Notarized Developer ID`, 격리 속성 없음 |

지금 사용자들은 인앱 업데이트 한 번으로 서명·공증된 앱으로 옮겨 온다.

## 찾은 문제

- 앱에는 문제를 찾지 못했다.
- 가상 맥 `gg-base`는 App Store 앱만 허용하는 설정이라, 서명·공증이나 Gatekeeper를 시험할 때는 복제본을 기본 설정으로 바꾼 뒤 시험한다.
