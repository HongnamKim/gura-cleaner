# 업데이트 서명 키와 릴리스 안내

구라청소기의 인앱 업데이트는 소유자의 Ed25519 키로 서명한 zip만 설치한다(설계 `docs/specs/2026-12-06-in-app-update-design.md` 6.2). 이 문서는 그 키를 어디에 두고, 어떻게 백업하고, 릴리스를 어떻게 내는지 적는다.

## 키 위치

- 개인 키: 소유자 맥의 로그인 키체인, 일반 암호 항목
  - 서비스: `io.github.hongnamkim.guracleaner.update-signing`. 영어 이름을 HoaxCleaner로 바꾼(2026-12-14) 뒤에도 키가 이 이름으로 저장되어 있어 그대로 쓴다.
  - 계정: `ed25519`
  - 값: 32바이트 개인 키의 base64 문자열
- 공개 키: `8WMSu0yFITIxTexb2OwA5+aRAvhf5/zuL1vL9+Lwno4=`
  - 앱 코드 `UpdateKeys.publicKey`(`Sources/HoaxCleanerCore/Update/UpdateSignature.swift`)에 들어 있다. 공개해도 되는 값이다.
  - `swift scripts/update-key.swift public-key`의 출력과 같아야 한다. `scripts/release.sh`가 릴리스 전에 이를 확인한다.
- 개인 키는 파일로 남기지 않고, 저장소와 GitHub에 올리지 않는다.
- 2026-12-06에 만들었다.

## 키 접근 권한 (현재 상태)

- `generate`는 신뢰하는 앱이 없는 접근 목록으로 키를 만든다. 그래서 키를 읽을 때마다 macOS가 묻는다.
- 처음 사용할 때 키체인 창에서 "항상 허용"이 눌려, `swift-frontend`(Xcode의 Swift 실행기)가 신뢰 목록에 들어갔다. 소유자가 이대로 두기로 했다(2026-12-06).
  - 영향: `swift 파일.swift`로 실행하는 다른 스크립트도 묻지 않고 서명 키를 읽을 수 있다. 출처를 모르는 Swift 스크립트를 실행할 때 주의한다.
  - 되돌리는 방법: 키체인 접근 앱에서 `io.github.hongnamkim.guracleaner.update-signing` 항목을 열고, "접근 제어" 탭에서 `swift-frontend`를 목록에서 지운 뒤 "변경 사항 저장"을 누른다(로그인 암호를 묻는다). 그 뒤부터는 키를 쓸 때마다 창이 뜨고, 그때 "허용"만 누른다.

## 백업

키를 잃어버리면 이후 버전에 서명할 수 없다. 키를 만든 뒤 한 번 백업해 둔다.

1. 터미널에서 실행한다. 출력되는 한 줄이 개인 키다.
   ```
   security find-generic-password -s io.github.hongnamkim.guracleaner.update-signing -a ed25519 -w
   ```
2. 그 값을 비밀번호 관리자의 보안 메모에 붙여 넣는다. 다른 곳(채팅, 이슈, 저장소, 클라우드 메모)에는 붙여 넣지 않는다.
3. 터미널 기록에서 출력이 보이지 않도록 창을 닫는다.

## 복구 (새 맥)

1. 로그인 키체인에 같은 항목을 만든다. `-w`를 마지막에 두면 값을 입력하라고 묻는다. 비밀번호 관리자에 보관한 값을 붙여 넣는다.
   ```
   security add-generic-password -s io.github.hongnamkim.guracleaner.update-signing -a ed25519 -w
   ```
2. `swift scripts/update-key.swift public-key`의 출력이 위의 공개 키와 같은지 확인한다.

## 키를 잃어버렸을 때

- 이미 설치된 앱은 옛 공개 키만 믿으므로, 새 키로 서명한 업데이트를 거부한다(안전하게 실패).
- 새 키를 만들고(`generate`), `UpdateKeys.publicKey`를 새 공개 키로 바꾼 버전을 낸다. 기존 사용자는 그 버전을 내려받기 페이지에서 한 번 직접 받아야 한다. 그 뒤부터 다시 앱 안에서 업데이트된다.

## 릴리스 절차

0. 이 맥에 Developer ID 인증서와 공증 자격(프로필 `notarytool`)이 있어야 한다(`docs/notes/apple-signing.md`). 공증 때문에 인터넷이 필요하다.
1. `main`에서 `scripts/app.env`의 `VERSION`을 새 버전으로 올려 커밋하고 GitHub에 푸시한다.
2. 릴리스 노트 파일을 쓴다. 앱의 업데이트 창에 이 내용이 그대로 보인다.
3. 실행한다.
   ```
   scripts/release.sh <버전> <노트 파일>
   ```
   스크립트가 다음을 확인하고, 하나라도 어긋나면 멈춘다.
   - `app.env`의 버전이 인자와 같다.
   - 현재 브랜치가 `main`이고 작업 트리가 깨끗하다.
   - `UPDATE_REPO_OVERRIDE`가 비어 있다(시험 빌드가 아니다).
   - `origin`이 `HongnamKim/hoax-cleaner`이고, 지금 커밋이 GitHub의 `main`과 같다.
   - 태그 `v<버전>`이 내 맥에도 GitHub에도 없다.
   - 앱 코드의 공개 키와 키체인의 키가 짝이 맞다.

   그다음 빌드(앱 서명·공증 → zip·DMG → DMG 서명·공증) → zip 서명 → 서명 확인 → zip 내용·서명·공증 확인 → GitHub 초안 릴리스(dmg, zip, zip.sig) → 공개 순서로 진행한다.
   - 빌드: 앱을 Developer ID로 서명(hardened runtime, 타임스탬프)하고 공증에 내서 결과를 붙인(staple) 뒤 zip과 DMG를 만든다. DMG도 서명하고 공증 결과를 붙인다. 공증이 거절되면 이유를 보여 주고 멈춘다.
   - zip 내용 확인: zip을 임시 폴더에 풀어 설치된 앱이 업데이트할 때 하는 확인을 먼저 해 본다. 최상위 항목이 `구라청소기.app` 하나인지, 그 앱의 버전이 인자와 같은지, 번들 ID와 `HoaxUpdateRepository`가 `app.env`의 값과 같은지, `codesign --verify --deep --strict`를 통과하는지 본다.
   - 서명·공증 확인: zip 안 앱이 `SIGN_IDENTITY`로 서명됐고 Gatekeeper 검사에서 `source=Notarized Developer ID`이며 공증 결과가 붙어 있는지, DMG에도 공증 결과가 붙어 있고 Gatekeeper 검사에서 `source=Notarized Developer ID`인지 본다. 처음 받은 사람이 경고 없이 열 수 있는지 확인하는 단계다.
   - 릴리스는 초안으로 만들고, 세 파일이 모두 올라간 뒤에 공개한다. 설치된 앱은 공개된 릴리스만 보므로 중간에 실패해도 사용자에게 반쯤 만든 릴리스가 보이지 않는다.
   - 중간에 실패해 초안 릴리스나 태그가 남았으면 초안 릴리스(`gh release delete v<버전> --repo HongnamKim/hoax-cleaner`)와 태그 `v<버전>`(GitHub와 내 맥 모두)을 지우고 다시 실행한다.
4. 실행 중에 뜰 수 있는 창:
   - "…이(가) Finder를 제어하려고 합니다": DMG 창 배치를 꾸미는 단계다. 처음 한 번 "허용"을 누른다. 거부했다면 시스템 설정 → 개인정보 보호 및 보안 → 자동화에서 켠다.
   - 키체인 창: 공개 키 확인, 서명, 서명 확인 때 각각 뜰 수 있다. 위 "키 접근 권한"의 현재 상태에서는 뜨지 않는다.
   - codesign이 키체인의 키 "Hongnam Kim"을 쓰려 한다는 창: Developer ID 서명 단계다. 처음 한 번 로그인 암호를 넣고 "항상 허용"을 누른다. 오래 두면 서명이 시각 차이로 실패하니 바로 누른다(`docs/notes/apple-signing.md`).
   - 공증 대기: 앱과 DMG 두 번, 각각 몇 분 걸린다.

## 바꾸면 안 되는 것

이미 설치된 앱은 아래 값으로 새 버전을 찾고 확인한다. 하나라도 바꾸면 그 앱들은 앱 안에서 업데이트하지 못한다.

- 앱 파일 이름: `구라청소기.app`(`scripts/app.env`의 `APP_NAME`)
- 번들 ID: `io.github.hongnamkim.hoaxcleaner`(`scripts/app.env`의 `BUNDLE_ID`)
- 릴리스 자산 이름: `HoaxCleaner-<버전>.zip`, `HoaxCleaner-<버전>.zip.sig`
- 태그 형식: `v` 뒤에 숫자 1~4개를 점으로 이은 것(예: `v0.2.4`)
- Ed25519 서명 키(위 "키 위치"). 바꿔야 하면 "키를 잃어버렸을 때"처럼 사용자가 한 번 직접 받아야 한다.

2026-12-14에 영어 이름을 HoaxCleaner로 바꾸며 번들 ID(`io.github.hongnamkim.guracleaner`에서)와 자산 이름(`GuraCleaner-<버전>.zip`에서)을 바꿨다. 정식으로 알리기 전이라 소유자가 허락했다. 그래서 0.8.1 이하 앱은 그 뒤 버전을 앱 안에서 찾지 못하고, 새 DMG로 다시 설치해야 한다.

## 시험에 쓴 버전 번호

- 0.2.1, 0.2.2, 0.2.3은 업데이트 시험(2026-12-06)에서 시험 버전으로 썼다. 실제 서명 키로 서명해 시험 저장소 `HongnamKim/gura-cleaner-update-test`에 올렸고, 그 저장소는 2026-12-07에 지웠다.
- 그 zip들은 실제 키로 서명되어 있어, 실제 저장소에 같은 번호의 태그로 올라오면 0.2.0 앱이 받아들인다. 그래서 0.2.0 다음 정식 릴리스는 0.2.4 이상(또는 0.3.0)으로 낸다. 사용자가 그 버전으로 올라가면 시험 버전은 더 낮은 버전이라 거부된다.
- 0.7.1은 서명·공증 시험(2026-12-13)에서 시험 버전으로 썼다. 실제 서명 키로 서명해 시험 저장소 `HongnamKim/gura-cleaner-sign-test`에 올렸고(`docs/notes/2026-12-13-signing-verification.md`), 그 저장소는 2026-12-13에 지웠다. 그래서 0.7.0 다음 정식 릴리스는 0.7.2 이상(0.8.0 권장)으로 낸다.

## 업데이트 시험 빌드

실제 저장소에 시험용 릴리스를 올리지 않는다. 시험할 때는 임시 공개 저장소를 만들고, 그 저장소를 보는 시험 빌드를 만든다.

```
UPDATE_REPO_OVERRIDE=HongnamKim/<시험 저장소> scripts/build-app.sh
```

이 값은 빌드할 때 Info.plist에 들어갈 뿐이고, 앱에는 실행 중에 저장소를 바꾸는 장치가 없다. 시험 빌드도 정식 빌드처럼 서명·공증된다. 시험이 끝나면 시험 저장소를 지우고, 기본값으로 다시 빌드한다.
