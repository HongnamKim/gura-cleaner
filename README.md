# 구라청소기

**맥용 보안 프로그램 제거기**

> [!NOTE]
> 구라청소기는 윈도우용 [구라제거기](https://teus.me/HoaxEliminator)에 대한 오마주입니다. 원작자(BLUEnLIVE)와는 무관한 별개의 프로젝트입니다.

**[내려받기 페이지](https://hongnamkim.github.io/gura-cleaner/)** · [Releases](https://github.com/HongnamKim/gura-cleaner/releases/latest)

![구라청소기 검사 화면: 설치된 보안 프로그램 5개를 찾아 모두 선택한 모습](docs/images/main.png)

## 무엇을 하나요

국내 은행·공공기관 사이트를 이용하면 맥에 보안 프로그램과 조회·출력 도구 같은 필수 프로그램이 설치됩니다. 한 번 쓰고 나면 다시 쓸 일이 거의 없는데도 계속 남아 자원을 차지합니다. 이 프로그램들은 앱을 휴지통에 버려도 완전히 지워지지 않고 다음과 같은 흔적을 남깁니다.

- 시스템 폴더에 등록된 백그라운드 서비스
- 브라우저 플러그인
- 시스템 키체인의 루트 인증서. 시스템 전체에서 신뢰하도록 설정되는 경우도 있습니다.
- 시스템 설정: macOS 방화벽 예외, 네트워크 프록시 예외 목록

구라청소기는 이런 흔적을 찾아서 한 번에 지워, 보안 프로그램을 깔지 않았던 상태로 되돌립니다.

## 기능

- 설치된 보안 프로그램 자동 검사
- 고른 프로그램의 앱, 백그라운드 서비스, 지원 파일, 브라우저 플러그인, 루트 인증서까지 삭제
- 보안 프로그램이 넣은 방화벽 예외와 프록시 예외 항목 정리
- 관리자 비밀번호는 한 번만 입력(시스템이 신뢰하도록 설정된 인증서가 있으면, 그 전에 macOS 확인 창이 인증서마다 한 번씩 뜸)
- 지운 뒤 다시 검사해서 결과 표시
- 새 버전 확인과 앱 안에서 업데이트(소유자 서명 확인)

## 지원하는 프로그램

| 프로그램 | 회사 |
|---|---|
| AhnLab Safe Transaction (ASTx) | 안랩 |
| INISAFE CrossWeb EX | 이니텍 |
| IPinside | 인터리젠 |
| SoftForum / AnySign 계열 | 한컴위드(구 소프트포럼) |
| Veraport G3 | 위즈베라 |
| WizIN-Delfino G3 | 위즈베라 |
| TouchEn nxKey (TouchEn EX, CrossEX Service 포함) | 라온시큐어 |
| nProtect Online Security V1 | 잉카인터넷 |
| MaSafeViewer | 마크애니 |
| MagicLine4NX | 드림시큐리티 |
| RAON K | 라온위즈 |
| AhnLab Online Security 방화벽 | 안랩 |
| KSCertRelay nx | 라온시큐어 |
| iSASService (기업뱅킹 조회 도구) | 쿠콘 |
| SKCertService | 코스콤(SignKorea) |
| KeySharp Biz | 라온시큐어 |
| TouchEn nxFirewall | 라온시큐어 |

프로그램마다 무엇을 지우고 무엇을 남기는지는 [삭제 범위](docs/removal-scope.md)에 모두 적어 두었습니다. TouchEn nxWeb은 지금 맥 설치 파일을 받을 수 없어(배포 주소가 404) 넣지 않았습니다.

## 지우지 않는 것

- **공동인증서(`~/Library/Preferences/NPKI`)는 절대 건드리지 않습니다.**
- 앱에 들어 있는 제거 목록의 정확한 경로만 지웁니다. 비슷해 보이는 파일을 추측해서 지우지 않습니다.
- 프록시 예외 목록에서는 보안 프로그램이 넣은 정확한 값만 뺍니다. 사용자가 넣은 다른 항목은 그대로 둡니다.
- 지울 대상은 인터넷에서 받아오지 않고, 앱에 들어 있는 목록으로만 정합니다.
- 설치가 바꾼 것 중 파일을 지워서는 되돌릴 수 없는 것(예: TouchEn nxKey가 바꾼 `/Library/Google` 소유자, MaSafeViewer가 바꾼 기본 앱 설정 파일 권한, iSASService·SKCertService가 넣은 로그인 항목)은 그대로 두고 화면에 안내합니다.

## 설치 방법

1. [Releases](https://github.com/HongnamKim/gura-cleaner/releases)에서 `GuraCleaner-<버전>.dmg`를 받아 엽니다.
2. 창에서 `구라청소기`를 응용 프로그램 폴더로 끌어다 놓습니다.
3. 처음 열면 경고가 뜹니다. 시스템 설정 → 개인정보 보호 및 보안으로 가서 아래쪽의 "그래도 열기"를 누른 뒤 앱을 다시 엽니다.
4. "선택한 프로그램 제거"를 누르면 macOS 관리자 비밀번호를 한 번 묻습니다. 신뢰하도록 설정된 인증서가 있으면, 비밀번호를 묻기 전에 macOS가 인증서마다 확인 창을 한 번씩 띄웁니다.

## 알아 둘 점

- 은행 사이트에 다시 접속하면 보안 프로그램이 다시 설치될 수 있습니다.
- 아직 애플 서명이 없어서 처음 실행할 때 경고가 뜹니다.
- Firefox 자체 인증서 저장소에 추가된 인증서는 지우지 않습니다. Safari와 Chrome은 macOS 키체인을 쓰므로 해당되지 않습니다.
- macOS 13(Ventura) 이상, Apple 실리콘(M1 이후) 맥을 지원합니다. 인텔 맥은 지원하지 않습니다.
- 앱을 열 때마다 새 버전이 있는지 GitHub에 확인합니다. 이때 IP 주소와 앱 버전이 GitHub에 전달됩니다.
- 0.1.0을 쓰고 있다면 0.2.0을 한 번 직접 받아 주세요. 그 뒤부터는 앱 안에서 업데이트됩니다.

## 문서

- [설계 문서](docs/specs/2026-12-06-gura-cleaner-design.md)

## 기여

제거 목록에 추가할 보안 프로그램이 있으면 [이슈](https://github.com/HongnamKim/gura-cleaner/issues)로 알려 주세요.

## 라이선스

[MIT](LICENSE)
