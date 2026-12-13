# 애플 서명 인증서와 공증 자격

릴리스 앱과 DMG는 Developer ID로 서명하고 애플 공증을 받는다(설계 `docs/specs/2026-12-13-developer-id-signing-design.md`). `scripts/build-app.sh`가 빌드할 때마다 서명·공증하고, `scripts/release.sh`가 올리기 전에 확인한다. 이 문서는 인증서와 공증 자격이 어디 있고, 어떻게 백업하고, 잃어버리거나 만료되면 어떻게 하는지 적는다. 인앱 업데이트용 Ed25519 키는 따로다(`docs/notes/update-signing-key.md`).

## 인증서

- 이름: `Developer ID Application: Hongnam Kim (5D95U85AK8)` (`scripts/app.env`의 `SIGN_IDENTITY`)
- 팀 ID: `5D95U85AK8`, 개인 등록. Apple Developer Program 멤버십은 개발 전용 Apple 계정으로 2026-12-13에 등록했다(갱신일 2027-12-14).
- 발급: Developer ID Certification Authority G2, 2026-12-13 발급, **2028-01-12 만료**
- 비밀 키: 소유자 맥의 로그인 키체인, 이름 "Hongnam Kim". 이 맥에만 있다.
- 중간 인증서 "Developer ID Certification Authority"(G2)도 로그인 키체인에 있어야 한다. 없으면 인증서가 유효하지 않다고 나온다. 받는 곳: `https://www.apple.com/certificateauthority/DeveloperIDG2CA.cer`
- 확인: `security find-identity -v -p codesigning`에 위 이름이 나오면 된다.

## 공증 자격

- 로그인 키체인의 notarytool 프로필 `notarytool` (`scripts/app.env`의 `NOTARY_PROFILE`)
- 개발 전용 Apple 계정의 앱 암호(이름 `notarytool`)로 만들었다. 앱 암호는 키체인에만 있고 따로 적어 두지 않았다.
- 확인: `xcrun notarytool history --keychain-profile notarytool`이 오류 없이 기록(처음엔 "No submission history.")을 보여 주면 된다.
- 다시 만들기: account.apple.com에서 앱 암호를 새로 만들고 터미널에서 실행한다(`sudo` 없이). 암호를 물으면 앱 암호를 붙여 넣는다.
  ```
  xcrun notarytool store-credentials "notarytool" --apple-id <개발 전용 Apple 계정> --team-id 5D95U85AK8
  ```

## 인증서를 만든 방법 (2026-12-13)

Xcode(Settings… → Accounts → Manage Certificates… → + → Developer ID Application)에서는 "This operation can only be performed by the Account Holder." 오류가 났다. 멤버십이 활성화된 직후였다. 대신 이렇게 만들었다.

1. 키체인 접근 → 인증서 지원 → 인증 기관에서 인증서 요청…: 사용자 이메일 주소, 일반 이름 `Hongnam Kim`, 요청 항목 "디스크에 저장됨"
2. developer.apple.com/account → 인증서, 식별자 및 프로파일 → 인증서 → + → Developer ID Application → 1번 파일 올리기 → 받은 `.cer`를 키체인에 넣기

## 백업

이 맥이 고장 나면 비밀 키도 사라진다. 한 번 백업해 둔다.

1. 키체인 접근에서 로그인 키체인의 내 인증서 목록에 있는 `Developer ID Application: Hongnam Kim (5D95U85AK8)`를 오른쪽 클릭해 내보낸다. 형식은 `.p12`(인증서와 비밀 키를 함께 담는다)로 하고 암호를 건다.
2. `.p12` 파일과 그 암호를 비밀번호 관리자에 보관한다. 저장소, 채팅, 클라우드 메모에는 올리지 않는다.

## 다른 맥에서 서명하기

새 인증서를 만들지 말고, 위 `.p12`를 그 맥의 로그인 키체인에 넣는다. Developer ID 인증서는 만들 수 있는 개수에 제한이 있다. 공증 자격은 그 맥에서 `store-credentials`를 다시 실행한다.

## 만료와 갱신

- 이미 서명·공증해서 배포한 버전은 인증서가 만료된 뒤에도 계속 열린다(서명에 타임스탬프가 들어 있다).
- 만료 뒤 새 빌드에는 새 인증서가 필요하다. 2028-01-12 전에 위 방법으로 새로 만들고 `SIGN_IDENTITY`가 같은 이름인지 확인한다.
- 멤버십(2027-12-14 갱신)이 끝나면 새 서명·공증을 할 수 없다.

## 폐기하지 않는다

developer.apple.com에서 이 인증서를 폐기(Revoke)하면 이미 배포한 버전도 macOS가 막을 수 있다. 비밀 키가 유출됐을 때만 폐기한다. 그때는 새 인증서로 서명한 버전을 바로 내고, 사용자에게 내려받기 페이지에서 다시 받으라고 안내한다.

## 빌드 중에 뜰 수 있는 창과 문제

- codesign이 키체인의 키 "Hongnam Kim"을 쓰려 한다는 창: 처음 한 번 로그인 암호를 넣고 "항상 허용"을 누른다.
- 이 창을 오래 두면 서명이 `timestamps differ by … seconds - check your system clock`로 실패한다. 서명을 시작한 시각과 애플 타임스탬프 서버의 시각이 벌어져서다(2026-12-13, 약 39분 대기 뒤 실제로 겪음). 시계가 맞는지 `sntp time.apple.com`으로 보고, 허용한 뒤 다시 빌드한다.
- 공증은 앱과 DMG 두 번, 각각 몇 분 걸리고 인터넷이 필요하다. 거절되면 빌드가 공증 기록(이유)을 보여 주고 멈춘다.
