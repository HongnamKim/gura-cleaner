# 구라청소기

**맥용 보안 프로그램 제거기**

> [!NOTE]
> 구라청소기는 윈도우용 [구라제거기](https://teus.me/HoaxEliminator)에 대한 오마주입니다. 원작자(BLUEnLIVE)와는 무관한 별개의 프로젝트입니다.

**[내려받기 페이지](https://hongnamkim.github.io/gura-cleaner/)** · [Releases](https://github.com/HongnamKim/gura-cleaner/releases/latest)

## 무엇을 하나요

국내 은행·공공기관 사이트를 이용하면 맥에 보안 프로그램이 설치됩니다. 이 프로그램들은 앱을 휴지통에 버려도 완전히 지워지지 않고 다음과 같은 흔적을 남깁니다.

- 시스템 폴더에 등록된 백그라운드 서비스
- 브라우저 플러그인
- 시스템 키체인의 루트 인증서. 시스템 전체에서 신뢰하도록 설정되는 경우도 있습니다.

구라청소기는 이런 흔적을 찾아서 한 번에 지웁니다.

## 기능

- 설치된 보안 프로그램 자동 검사
- 고른 프로그램의 앱, 백그라운드 서비스, 지원 파일, 브라우저 플러그인, 루트 인증서까지 삭제
- 관리자 비밀번호는 한 번만 입력(시스템이 신뢰하도록 설정된 인증서가 있으면, 그 전에 macOS 확인 창이 인증서마다 한 번씩 뜸)
- 지운 뒤 다시 검사해서 결과 표시

## 지원하는 프로그램

| 프로그램 | 회사 |
|---|---|
| AhnLab Safe Transaction (ASTx) | 안랩 |
| INISAFE CrossWeb EX | 이니텍 |
| IPinside | 인터리젠 |
| SoftForum / AnySign 계열 | 한컴위드(구 소프트포럼) |

TouchEn nxKey, nProtect Online Security, Veraport, MagicLine4NX 등은 조사한 뒤 추가할 예정입니다.

## 지우지 않는 것

- **공동인증서(`~/Library/Preferences/NPKI`)는 절대 건드리지 않습니다.**
- 앱에 들어 있는 제거 목록의 정확한 경로만 지웁니다. 비슷해 보이는 파일을 추측해서 지우지 않습니다.
- 지울 대상은 인터넷에서 받아오지 않고, 앱에 들어 있는 목록으로만 정합니다.

## 설치 방법

1. [Releases](https://github.com/HongnamKim/gura-cleaner/releases)에서 `GuraCleaner-<버전>.zip`을 받습니다.
2. 압축을 풀고 `구라청소기.app`을 응용 프로그램 폴더로 옮깁니다.
3. 처음 열면 경고가 뜹니다. 시스템 설정 → 개인정보 보호 및 보안으로 가서 아래쪽의 "그래도 열기"를 누른 뒤 앱을 다시 엽니다.
4. "선택한 프로그램 제거"를 누르면 macOS 관리자 비밀번호를 한 번 묻습니다. 신뢰하도록 설정된 인증서가 있으면, 비밀번호를 묻기 전에 macOS가 인증서마다 확인 창을 한 번씩 띄웁니다.

## 알아 둘 점

- 은행 사이트에 다시 접속하면 보안 프로그램이 다시 설치될 수 있습니다.
- 아직 애플 서명이 없어서 처음 실행할 때 경고가 뜹니다.
- 1차 버전은 Firefox 자체 인증서 저장소에 추가된 인증서를 지우지 않습니다. Safari와 Chrome은 macOS 키체인을 쓰므로 해당되지 않습니다.
- macOS 13(Ventura) 이상을 지원합니다.

## 문서

- [설계 문서](docs/specs/2026-12-06-gura-cleaner-design.md)

## 기여

제거 목록에 추가할 보안 프로그램이 있으면 [이슈](https://github.com/HongnamKim/gura-cleaner/issues)로 알려 주세요.

## 라이선스

[MIT](LICENSE)
