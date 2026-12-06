# 인앱 업데이트·DMG 설치 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 앱을 열 때마다 GitHub Releases에서 새 버전을 확인하고, 소유자 키로 서명된 업데이트를 앱 안에서 설치한다. 첫 설치는 DMG(끌어다 놓기 창)로 하고, 앱 아이콘을 넣는다.

**Architecture:**
- 업데이트 로직은 모두 `GuraCleanerCore/Update/`에 둔다. 버전, 릴리스 해석, 서명, 설치, 위치 판단·옮기기, 화면 상태를 맡는다. 외부 의존성은 없고, 네트워크·명령 실행·휴지통은 주입해서 가짜 폴더와 테스트 키로 시험한다.
- 앱 타깃(`GuraCleaner`)은 버튼, 시트, 안내 줄과 조립만 맡는다. 비공개 API인 App Translocation 해석과 재실행도 앱 타깃에 둔다.
- 패키징은 `scripts/`에 둔다. 아이콘, DMG, 서명 도구, 릴리스 스크립트다.

**Tech Stack:** Swift 6.4.2(언어 모드 Swift 5), SwiftUI/AppKit, CryptoKit(Ed25519), Security, Swift Testing, `ditto`·`codesign`·`hdiutil`·`iconutil`·`gh`

**Spec:** `docs/specs/2026-12-06-in-app-update-design.md` (기준 설계: `docs/specs/2026-12-06-gura-cleaner-design.md`)

## Global Constraints

- macOS 13 이상, 유니버설 빌드. 새 패키지 의존성을 넣지 않는다(Foundation·CryptoKit·Security·AppKit·SwiftUI만 쓴다).
- 화면 문구는 한국어로 쓰고, 아래 문구를 그대로 쓴다.
  - 버튼: `"업데이트 \(새 버전)"`, `"나중에"`, `"업데이트"`, `"옮기기"`, `"닫기"`
  - 시트 제목: `"새 버전이 있습니다"`
  - 시트 부제: `"\(현재 버전) → \(새 버전)"`
  - 진행: `"내려받는 중…"`
  - 실패: `"업데이트하지 못했습니다: \(사유)"`
  - 사유:
    - `"내려받지 못했습니다"`
    - `"서명이 맞지 않습니다"`
    - `"받은 파일이 올바르지 않습니다"`
    - `"응용 프로그램 폴더에 쓸 권한이 없습니다. 관리자 계정에서 업데이트해 주세요"`
  - 안내 줄: `"응용 프로그램 폴더로 옮겨야 업데이트할 수 있습니다."`, 실패 시 `"옮기지 못했습니다. Finder에서 직접 옮겨 주세요"`
- 앱 이름, 번들 ID, 버전, 업데이트 저장소는 `scripts/app.env` 한 곳에서만 정의한다. 업데이트 저장소는 `UPDATE_REPO="HongnamKim/gura-cleaner"`이고, Info.plist 키 `GuraUpdateRepository`로 들어간다. 실행 중에 바꾸는 설정(환경 변수, 실행 인자)은 만들지 않는다.
- 릴리스 자산 이름은 정확히 `GuraCleaner-<버전>.zip`, `GuraCleaner-<버전>.zip.sig`, `GuraCleaner-<버전>.dmg`다.
- 최신 릴리스 주소는 `https://api.github.com/repos/<UPDATE_REPO>/releases/latest`다. User-Agent는 `GuraCleaner/<현재 버전>`, 시간 제한은 10초다. https만 허용한다.
- 서명은 Ed25519이고 대상은 zip 바이트 전체다. `.sig`는 64바이트 서명의 base64 한 줄이다. 공개 키는 `UpdateKeys.publicKey`(base64, 32바이트)에 둔다. 개인 키는 로그인 키체인의 일반 암호 항목에 둔다. 서비스는 `io.github.hongnamkim.guracleaner.update-signing`, 계정은 `ed25519`다. 개인 키를 파일로 남기지 않는다.
- 업데이트와 옮기기는 사용자 권한으로만 한다(root 금지). 외부 명령은 인자 배열로 부르고 문자열을 조립하지 않는다. 예외는 재실행 도우미의 고정 셸 문장 하나이고, 값은 위치 인자로만 넘긴다.
- 테스트는 임시 폴더, 테스트 키(테스트 안에서 생성), 가짜 HTTP만 쓴다. 실제 `/Applications`, 로그인 키체인, GitHub를 건드리지 않는다. CLAUDE.md 안전 규칙 1~6은 그대로 적용된다.
- 원조 구라제거기의 이름, 아이콘, 화면을 쓰지 않는다.
- 이 기능이 들어간 첫 버전은 `0.2.0`이다.
- 모든 커밋 메시지 끝에 `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` 줄을 넣는다.

## 설계 문서와 다르게 정한 것 (계획 판단)

- **시트 제목에서 버전 번호를 뺀다.** 설계 4.2의 "새 버전 0.2.0이 있습니다"는 버전 끝자리에 따라 조사(이/가)가 바뀐다(0.2.2 → "가"). 그래서 제목은 "새 버전이 있습니다"로 하고, 버전은 부제 `"0.1.0 → 0.2.0"`에 둔다.
- **실패하면 시트 안에 사유를 보여 주고 [닫기]를 둔다.** 닫으면 업데이트 버튼이 다시 보인다(상태가 `.available`로 돌아감). 다시 시도할 수 있게 하려는 것이다.

## Review Focus

1. **확인 실패:** GitHub가 403(요청 한도 초과)이나 500을 주거나, JSON이 깨졌거나, 인터넷이 없을 수 있다. 이때는 버튼도 오류도 없이 조용히 넘어가고, 검사는 영향받지 않아야 한다. → Task 1 `parseRejectsMalformed`, Task 5 `checkFailureStaysIdle`
2. **쓸 권한 없음:** 관리자가 아닌 계정에서 업데이트하면 권한 안내 사유를 보여 주고, 기존 앱은 그대로여야 한다. → Task 4 `unwritableDestinationKeepsOldApp`
3. **이상한 zip:** 앱이 둘이거나, 이름이나 번들 ID가 다르거나, 버전이 낮거나 태그와 다르거나, 서명 후 내용이 바뀐 zip이 올 수 있다. 모두 설치하지 않아야 한다. → Task 4 `rejects…` 테스트들
4. **버전 표기:** `v0.2.0`과 `0.2.0`은 같고, `0.10.0`은 `0.9.0`보다 높다. `0.2.0-beta` 같은 표기는 업데이트로 보지 않는다. → Task 1 `versionOrdering`, `rejectsPrereleaseTag`
5. **DMG나 임시 위치에서 실행:** 업데이트 버튼은 숨기고 안내 줄을 띄운다. 옮길 때 읽기 전용 원본(DMG)은 휴지통으로 보내지 않는다. → Task 6 `locationClassification`, `readOnlyOriginalIsKept`

## 파일 구조

```
Sources/GuraCleanerCore/Update/
  AppVersion.swift        AppVersion
  ReleaseFeed.swift       LatestRelease, ReleaseFeed (GitHub 응답 해석)
  UpdateSignature.swift   UpdateSignature, UpdateKeys
  UpdateInstaller.swift   UpdateError, UpdateInstaller (확인·풀기·검증·교체)
  AppMover.swift          AppLocation, AppMover
  UpdateModel.swift       UpdateHTTP, URLSessionUpdateHTTP, UpdateModel
Sources/GuraCleaner/
  UpdateViews.swift       업데이트 버튼·시트·안내 줄
  AppRelaunch.swift       재실행 도우미, App Translocation 해석(dlsym)
  GuraCleanerApp.swift    조립 (수정)
  ContentView.swift       머리글에 버튼·안내 줄 (수정)
Tests/GuraCleanerCoreTests/
  AppVersionTests.swift  ReleaseFeedTests.swift  UpdateSignatureTests.swift
  UpdateInstallerTests.swift  AppMoverTests.swift  UpdateModelTests.swift
  UpdateTestSupport.swift   가짜 앱 번들·zip·테스트 키 도우미
scripts/
  app.env  build-app.sh (수정)  update-key.swift  release.sh
  dmg/background.png  dmg/background@2x.png
assets/AppIcon.png  assets/AppIcon.svg   (이미 커밋됨)
site/index.html  README.md   (수정)
```

## 태스크 의존성

- Task 1 → 2 → 3(메인 세션, 키 만들기) → 4 → 5 → 6 → 7 → 8 → 9(메인 세션, 소유자와 실제 확인)
- Task 3과 Task 9는 소유자 맥의 키체인과 GitHub 계정을 쓰므로 컨트롤러가 직접 한다.

---

### Task 1: 버전과 최신 릴리스 해석

**Files:**
- Create: `Sources/GuraCleanerCore/Update/AppVersion.swift`, `Sources/GuraCleanerCore/Update/ReleaseFeed.swift`
- Test: `Tests/GuraCleanerCoreTests/AppVersionTests.swift`, `Tests/GuraCleanerCoreTests/ReleaseFeedTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public struct AppVersion: Comparable, Hashable, Sendable, CustomStringConvertible {
      public let components: [Int]
      public init?(_ string: String)   // "0.2.0", "v0.2.0" 허용. 1~4개의 0 이상 정수만. "0.2.0-beta", "", "a.b", "1..2" 거부
      public var description: String   // components를 "."로 이음
  }   // 비교: 짧은 쪽을 0으로 채운다 (0.2 == 0.2.0)
  public struct LatestRelease: Equatable, Sendable {
      public let version: AppVersion; public let notes: String
      public let zipURL: URL; public let signatureURL: URL
  }
  public enum ReleaseFeed {
      public static func latestReleaseURL(repository: String) -> URL?   // repository가 ^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$ 일 때만
      public static func parse(_ data: Data) -> LatestRelease?
      public static func update(from data: Data, current: AppVersion) -> LatestRelease?   // parse 후 version > current일 때만
  }
  ```

- [ ] **Step 1: 실패하는 테스트 작성**
  - `versionOrdering`:
    - `AppVersion("0.10.0")! > AppVersion("0.9.0")!`
    - `AppVersion("v0.2.0") == AppVersion("0.2.0")`
    - `AppVersion("0.2") == AppVersion("0.2.0")`
    - `AppVersion("0.2.0")!.description == "0.2.0"`
  - `rejectsPrereleaseTag`: `"0.2.0-beta"`, `""`, `"a.b"`, `"1..2"`, `"-1.0"`, `"1.2.3.4.5"`는 모두 nil
  - `parsesLatestRelease`:
    - 입력 JSON: `{"tag_name":"v0.2.0","body":"노트","assets":[...]}`. 자산은 `GuraCleaner-0.2.0.zip`, `GuraCleaner-0.2.0.zip.sig`, `GuraCleaner-0.2.0.dmg`이고, 각각 `https://github.com/.../download/v0.2.0/<이름>` 주소를 가진다.
    - 기대: version 0.2.0, notes `"노트"`, zip·sig URL이 일치한다.
  - `parseRejectsMalformed`: 다음은 모두 nil이다.
    - `.sig` 자산이 없음
    - 자산 이름이 버전과 다름(`GuraCleaner-0.1.0.zip`)
    - `http://` 주소
    - 태그를 해석할 수 없음
    - 깨진 JSON
  - `nullBodyIsEmptyNotes`: `"body":null`이면 notes는 `""`
  - `updateOnlyWhenNewer`: 현재 0.2.0에 대해 0.2.0이면 nil, 0.1.9이면 nil, 0.2.1이면 값이 있음
  - `latestReleaseURLValidatesRepository`:
    - `"HongnamKim/gura-cleaner"`는 `https://api.github.com/repos/HongnamKim/gura-cleaner/releases/latest`
    - `"a/b/c"`, `"../x"`, `""`, `"a b/c"`는 nil

- [ ] **Step 2:** `swift test --filter "AppVersionTests|ReleaseFeedTests"` → 컴파일 실패(타입 없음)
- [ ] **Step 3:** 구현한다. JSON은 `JSONSerialization` 또는 `Decodable`로 읽고, `browser_download_url`의 scheme이 https인지 확인한다.
- [ ] **Step 4:** 같은 명령을 실행해서 통과하는지 확인하고, 전체 `swift test`도 통과하는지 확인한다.
- [ ] **Step 5: Commit** — `feat: 앱 버전 비교와 최신 릴리스 해석 추가`

### Task 2: 서명 확인과 서명 도구

**Files:**
- Create: `Sources/GuraCleanerCore/Update/UpdateSignature.swift`, `scripts/update-key.swift`
- Test: `Tests/GuraCleanerCoreTests/UpdateSignatureTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public enum UpdateSignature {
      /// signature: 64바이트 서명의 base64(앞뒤 공백·줄바꿈 허용). publicKey: 32바이트 공개 키의 base64. 해석 실패는 false.
      public static func isValid(_ data: Data, signature: String, publicKey: String) -> Bool
  }
  public enum UpdateKeys {
      /// Task 3에서 실제 공개 키로 바꾼다. 그 전에는 빈 문자열이라 모든 업데이트가 거부된다(안전한 기본값).
      public static let publicKey = ""
  }
  ```
- `scripts/update-key.swift` (실행: `swift scripts/update-key.swift <명령>`):
  - `generate`
    - 키체인(서비스와 계정은 Global Constraints대로)에 항목이 이미 있으면 `이미 서명 키가 있습니다`를 출력하고 exit 1로 끝낸다.
    - 없으면 새 개인 키를 `SecItemAdd`로 저장하고 공개 키 base64를 출력한다.
  - `public-key`: 저장된 개인 키에서 공개 키 base64를 출력한다.
  - `sign <파일>`: `<파일>.sig`에 서명 base64와 줄바꿈을 쓴다.
  - `verify <파일>`: 저장된 키의 공개 키로 `<파일>.sig`를 확인한다. 맞으면 exit 0, 틀리면 1.
  - `selftest`: 키체인을 쓰지 않는다. 메모리에서 키를 만들어 서명·확인 왕복과 틀린 서명 거부를 확인하고, `selftest ok`를 출력한다.
  - 개인 키는 `security` 명령의 인자로 넘기지 않는다(`ps`에 보임). Security 프레임워크 API만 쓴다.

- [ ] **Step 1: 실패하는 테스트 작성**
  - `validSignatureAccepted`: 테스트 안에서 `Curve25519.Signing.PrivateKey()`로 키를 만들어 데이터에 서명한다. base64 서명(끝에 `\n` 붙임)과 공개 키 base64로 확인하면 true다.
  - `tamperedDataRejected`: 데이터 1바이트를 바꾸면 false다.
  - `wrongKeyRejected`: 다른 키의 공개 키로 확인하면 false다.
  - `garbageRejected`: 서명이 `"abc"`이거나, 공개 키가 `""`이거나, 서명 길이가 63바이트이면 false다.
  - `placeholderKeyRejectsEverything`: `UpdateSignature.isValid(data, signature: 유효한 서명, publicKey: UpdateKeys.publicKey)`가 false다. 이 테스트는 Task 3에서 지운다.
- [ ] **Step 2:** `swift test --filter UpdateSignatureTests` → 실패
- [ ] **Step 3:** 구현한다(`Curve25519.Signing.PublicKey(rawRepresentation:)`, `isValidSignature`). 그다음 `scripts/update-key.swift`를 쓴다.
- [ ] **Step 4:**
  - 테스트가 통과하는지 확인한다.
  - `swift scripts/update-key.swift selftest`가 `selftest ok`를 출력하는지 확인한다.
  - **`generate`, `sign`, `verify`, `public-key`는 실행하지 않는다.** 로그인 키체인을 쓰기 때문이다. 이 명령들은 Task 3에서 컨트롤러가 실행한다.
- [ ] **Step 5: Commit** — `feat: 업데이트 서명 확인과 서명 도구 추가`

### Task 3: 서명 키 만들기 (메인 세션, 소유자 맥)

**Files:**
- Modify: `Sources/GuraCleanerCore/Update/UpdateSignature.swift` (`UpdateKeys.publicKey`), `Tests/GuraCleanerCoreTests/UpdateSignatureTests.swift` (`placeholderKeyRejectsEverything` 삭제)
- Create: `docs/notes/update-signing-key.md`

- [ ] **Step 1:** 소유자에게 알리고 진행한다. 내용은 이렇다.
  - 로그인 키체인에 서명 키를 하나 만든다.
  - 키를 잃어버리면 이후 업데이트에 서명할 수 없다.
  - `swift` 스크립트는 실행할 때마다 새로 컴파일되므로, 서명할 때마다 "키체인 접근 허용" 창(로그인 암호)이 뜰 수 있다.
- [ ] **Step 2:** `swift scripts/update-key.swift generate`를 실행하고, 출력된 공개 키를 `UpdateKeys.publicKey`에 넣는다.
- [ ] **Step 3:** 왕복 확인을 한다.
  1. 임시 파일을 만들고 `sign`, `verify`를 실행한다. exit 0이어야 한다.
  2. 그 파일과 `.sig`로 Core의 `UpdateSignature.isValid`가 true인지 일회성 테스트로 확인한다. 이 테스트는 커밋하지 않는다.
- [ ] **Step 4:** `docs/notes/update-signing-key.md`에 다음을 적는다.
  - 키 위치(서비스와 계정 이름)
  - 백업 방법: `security find-generic-password -s io.github.hongnamkim.guracleaner.update-signing -a ed25519 -w`로 꺼내 비밀번호 관리자에 보관한다. 이 출력은 어디에도 붙여 넣지 않는다.
  - 복구 방법
  - 키를 잃었을 때의 영향
- [ ] **Step 5:** `swift test`로 전체 테스트가 통과하는지 확인한다. Commit — `feat: 업데이트 공개 키 등록`

### Task 4: 업데이트 설치기

**Files:**
- Create: `Sources/GuraCleanerCore/Update/UpdateInstaller.swift`, `Tests/GuraCleanerCoreTests/UpdateTestSupport.swift`
- Test: `Tests/GuraCleanerCoreTests/UpdateInstallerTests.swift`

**Interfaces:**
- Consumes: `AppVersion`, `UpdateSignature.isValid`, `CommandRunner.run`
- Produces:
  ```swift
  public enum UpdateError: Error, Equatable, Sendable {
      case downloadFailed, badSignature, invalidPackage, notWritable, failed(String)
      public var reason: String   // Global Constraints의 사유 문구. failed(m)은 m(비면 "알 수 없는 오류")
  }
  public struct UpdateInstaller: Sendable {
      public init(publicKey: String, currentApp: URL, bundleID: String, currentVersion: AppVersion,
                  run: @escaping @Sendable (String, [String]) -> (status: Int32, stdout: String, stderr: String) = CommandRunner.run)
      /// 서명 확인 → `ditto -x -k`로 풀기 → 검증 → currentApp 교체. 실패하면 UpdateError를 던지고 currentApp은 그대로 둔다.
      public func install(zip: URL, signature: URL, version: AppVersion) throws
  }
  ```
- 검증 규칙(설계 6.3):
  - 푼 폴더의 최상위 항목이 `currentApp.lastPathComponent` 하나뿐이고, 그것이 심볼릭 링크가 아닌 폴더여야 한다.
  - 그 앱의 `CFBundleIdentifier`가 `bundleID`와 같아야 한다.
  - `CFBundleShortVersionString`이 `version`과 같고 `currentVersion`보다 높아야 한다.
  - `/usr/bin/codesign --verify --deep --strict <앱>`이 exit 0이어야 한다.
  - 이 중 하나라도 어기면 `invalidPackage`다.
  - 풀기는 `FileManager.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: currentApp, create: true)` 아래에서 한다. 이 폴더를 만들지 못하면 `notWritable`이다.
  - 교체는 `FileManager.replaceItemAt`로 한다. 권한 오류(`NSFileWriteNoPermissionError`, `EACCES`, `EPERM`)는 `notWritable`, 그 밖의 오류는 `failed(설명)`이다.
  - 성공하든 실패하든 작업 폴더는 지운다.
- `UpdateTestSupport.swift` 도우미(테스트 전용):
  - `makeFakeApp(in dir: URL, name: String = "구라청소기.app", bundleID: String, version: String) throws -> URL`
    - `Contents/Info.plist`와 `Contents/MacOS/GuraCleaner`(`/usr/bin/true` 복사본)를 만든다.
    - `CFBundleExecutable`은 `GuraCleaner`로 한다.
    - `codesign --force --sign - <앱>`으로 ad-hoc 서명한다.
  - `zip(_ items: [URL], to: URL)`: `ditto -c -k --keepParent`로 만든다. 항목이 여러 개면 임시 폴더에 모아서 `--keepParent` 없이 압축한다.
  - `testKey()`: 개인 키와 공개 키 base64를 돌려준다.
  - `signFile(_:key:) -> URL`: `.sig` 파일을 쓴다.

- [ ] **Step 1: 실패하는 테스트 작성**
  - 공통 준비: 임시 폴더 `Applications/`에 현재 앱(0.1.0, ID `io.github.hongnamkim.guracleaner`)을 만들고, 새 앱(0.2.0)을 zip해서 테스트 키로 서명한다.
  - `installsValidUpdate`: 설치 후 `Applications/구라청소기.app`의 버전이 `"0.2.0"`이다. 작업 폴더는 남지 않는다.
  - `rejectsBadSignature`: `.sig`를 다른 키로 만들면 `badSignature`가 나오고, 현재 앱은 여전히 0.1.0이다.
  - `rejectsTwoApps`: zip에 앱 두 개가 있으면 `invalidPackage`
  - `rejectsWrongName`: `다른이름.app`이면 `invalidPackage`
  - `rejectsOtherBundleID`: `com.example.other`이면 `invalidPackage`
  - `rejectsLowerVersion`: 현재 0.2.0, zip 0.1.5, version 인자 0.1.5이면 `invalidPackage`
  - `rejectsVersionMismatch`: zip의 앱은 0.2.0인데 version 인자가 0.3.0이면 `invalidPackage`
  - `rejectsTamperedBundle`: 서명(codesign) 뒤에 실행 파일 1바이트를 바꾸고 zip·서명하면 `invalidPackage`
  - `unwritableDestinationKeepsOldApp`: `Applications/` 권한을 0o555로 하면 정확히 `notWritable`이 나오고, 현재 앱은 0.1.0 그대로다. 테스트 끝에 권한을 0o755로 되돌린다.
  - `errorReasons`: 각 case의 `reason`이 Global Constraints 문구와 같고, `.failed("")`이면 `"알 수 없는 오류"`다.
- [ ] **Step 2:** `swift test --filter UpdateInstallerTests` → 실패
- [ ] **Step 3:** 구현한다.
- [ ] **Step 4:** 같은 명령으로 통과하는지 확인하고, 전체 `swift test`도 확인한다.
- [ ] **Step 5: Commit** — `feat: 서명 확인 후 앱을 교체하는 업데이트 설치기 추가`

### Task 5: 업데이트 확인·내려받기·화면 상태

**Files:**
- Create: `Sources/GuraCleanerCore/Update/UpdateModel.swift`
- Test: `Tests/GuraCleanerCoreTests/UpdateModelTests.swift`

**Interfaces:**
- Consumes: `ReleaseFeed`, `LatestRelease`, `AppVersion`, `UpdateError`
- Produces:
  ```swift
  public protocol UpdateHTTP: Sendable {
      func data(from url: URL, userAgent: String) async throws -> (Data, Int)   // (본문, 상태 코드)
      func download(from url: URL, userAgent: String) async throws -> URL        // 호출자가 옮기거나 지우는 임시 파일
  }
  public struct URLSessionUpdateHTTP: UpdateHTTP {
      public init()   // data는 시간 제한 10초, download는 120초. https가 아니면 URLError(.unsupportedURL)를 던짐
  }
  @MainActor public final class UpdateModel: ObservableObject {
      public enum State: Equatable { case idle, available(LatestRelease), downloading(LatestRelease), failed(LatestRelease, String) }
      @Published public private(set) var state: State = .idle
      public init(repository: String?, currentVersion: AppVersion?, http: any UpdateHTTP,
                  install: @escaping @Sendable (_ zip: URL, _ signature: URL, _ version: AppVersion) throws -> Void,
                  relaunch: @escaping @MainActor () -> Void)
      public var currentVersion: AppVersion? { get }
      public func check() async            // repository나 currentVersion이 nil이면 아무것도 안 함. 상태 코드 200이 아니거나 해석 실패, 오류면 .idle 유지
      public func installUpdate() async    // .available에서만 동작. .downloading → zip·sig를 0700 임시 폴더에 받음 → install(Task.detached) → relaunch()
      public func dismissFailure()         // .failed(r, _) → .available(r)
  }
  ```
- 실패 문구는 `"업데이트하지 못했습니다: " + UpdateError.reason`이다. 내려받기 오류는 `downloadFailed`, install이 던진 `UpdateError`는 그대로, 그 밖의 오류는 `failed(설명)`으로 바꾼다.
- `check()`의 User-Agent는 `"GuraCleaner/\(currentVersion)"`이다.
- 받은 임시 파일은 성공하든 실패하든 지운다. 성공하면 교체 후 `relaunch()`가 앱을 끝낸다.

- [ ] **Step 1: 실패하는 테스트 작성** (가짜 `UpdateHTTP`, `Box`로 호출 기록)
  - `checkFindsNewerRelease`: 0.1.0이고 응답(200)이 0.2.0이면 `.available`이다. 요청 URL이 `…/repos/HongnamKim/gura-cleaner/releases/latest`이고 User-Agent가 `GuraCleaner/0.1.0`이다.
  - `checkFailureStaysIdle`: 403 응답, 깨진 JSON, 던져진 오류, 같은 버전에 대해 모두 `.idle`이다.
  - `noRepositoryNoRequest`: repository가 nil이면 요청 0회, `.idle`이다.
  - `installSuccessRelaunches`:
    - install에 zip과 sig 경로가 전달된다. 두 파일의 내용이 가짜 HTTP가 준 바이트와 같다.
    - version은 0.2.0이다.
    - relaunch가 1회 호출된다.
    - 임시 파일이 남지 않는다.
  - `installErrorShowsReason`: install이 `UpdateError.badSignature`를 던지면 상태가 `.failed(r, "업데이트하지 못했습니다: 서명이 맞지 않습니다")`이고 relaunch 0회다.
  - `downloadErrorShowsReason`: download가 던지면 사유가 `"내려받지 못했습니다"`다.
  - `dismissFailureReturnsToAvailable`: 실패 뒤 `dismissFailure()`를 부르면 `.available(r)`이다.
  - `installIgnoredWhenIdle`: `.idle`에서 `installUpdate()`를 불러도 요청 0회다.
- [ ] **Step 2:** `swift test --filter UpdateModelTests` → 실패
- [ ] **Step 3:** 구현한다.
- [ ] **Step 4:** 통과하는지 확인하고, 전체 `swift test`도 확인한다.
- [ ] **Step 5: Commit** — `feat: 업데이트 확인·내려받기 상태 모델 추가`

### Task 6: 앱 위치 판단과 응용 프로그램 폴더로 옮기기

**Files:**
- Create: `Sources/GuraCleanerCore/Update/AppMover.swift`
- Test: `Tests/GuraCleanerCoreTests/AppMoverTests.swift`

**Interfaces:**
- Produces:
  ```swift
  public enum AppLocation: Equatable, Sendable {
      case notBundle                                // 경로 확장자가 .app이 아님 (swift run)
      case applications                             // 부모 폴더가 applicationsDirectory
      case elsewhere(original: URL?, readOnly: Bool)
      // 임시 위치(App Translocation)면 original은 해석한 원래 경로(모르면 nil). 아니면 bundleURL 자신.
      // readOnly: original이 nil이거나, original의 부모 폴더에 쓸 수 없으면 true
  }
  public struct AppMover: Sendable {
      public init(applicationsDirectory: URL = URL(fileURLWithPath: "/Applications"),
                  trash: @escaping @Sendable (URL) throws -> Void = { try FileManager.default.trashItem(at: $0, resultingItemURL: nil) },
                  run: @escaping @Sendable (String, [String]) -> (status: Int32, stdout: String, stderr: String) = CommandRunner.run)
      public func location(bundleURL: URL, isTranslocated: Bool, originalURL: URL?) -> AppLocation
      /// bundleURL을 applicationsDirectory/<같은 이름>으로 복사하고 새 위치를 돌려준다. 실패하면 던진다(기존 앱과 원본은 그대로).
      public func moveToApplications(bundleURL: URL, location: AppLocation) throws -> URL
  }
  ```
- 옮기는 순서(설계 4.3, 6.5):
  1. `applicationsDirectory/.<이름>.moving-<UUID>`로 복사한다(`FileManager.copyItem`).
  2. `/usr/bin/xattr -dr com.apple.quarantine <임시 사본>`을 실행한다.
  3. 같은 이름의 기존 앱이 있으면 `trash`로 보낸다.
  4. 임시 사본을 최종 이름으로 바꾼다.
  5. `location`이 `.elsewhere(original: u?, readOnly: false)`이면 `u`를 `trash`로 보낸다. 이 단계의 실패는 무시한다.
  - 1~4단계에서 실패하면 임시 사본을 지우고 던진다.

- [ ] **Step 1: 실패하는 테스트 작성** (임시 폴더의 `Applications/`, `Downloads/`, 가짜 `trash`는 `Trash/`로 옮기기)
  - `locationClassification`:
    - `Applications/구라청소기.app` → `.applications`
    - `Downloads/구라청소기.app` → `.elsewhere(original: 그 경로, readOnly: false)`
    - 임시 위치 실행(`isTranslocated: true`)이고 원래 경로를 모름 → `.elsewhere(original: nil, readOnly: true)`
    - `/x/GuraCleaner`(확장자 없음) → `.notBundle`
  - `readOnlyOriginalIsKept`: `Downloads/` 권한이 0o555이면 `readOnly: true`이고, 옮긴 뒤에도 원본이 남는다. 테스트 끝에 권한을 복구한다.
  - `movesAndTrashesOriginal`: 다운로드 원본을 옮긴다.
    - `Applications/구라청소기.app`이 생긴다.
    - 원본은 `Trash/`에 있다.
    - 반환값은 새 경로다.
    - `Applications/`에 `.moving-` 항목이 남지 않는다.
  - `replacesExistingAppViaTrash`: 기존 `Applications/구라청소기.app`(0.1.0)은 `Trash/`로 가고, 새 앱(0.2.0)이 자리를 차지한다.
  - `removesQuarantine`: 원본에 `com.apple.quarantine`을 붙여 둔다(`xattr -w`). 옮긴 앱의 Info.plist와 번들 폴더에 그 속성이 없어야 한다(`xattr -p` 실패).
  - `failureLeavesEverything`: `Applications/` 권한이 0o555이면 던진다. 원본과 기존 앱은 그대로이고 `Trash/`는 비어 있다.
- [ ] **Step 2:** `swift test --filter AppMoverTests` → 실패
- [ ] **Step 3:** 구현한다.
- [ ] **Step 4:** 통과하는지 확인하고, 전체 `swift test`도 확인한다.
- [ ] **Step 5: Commit** — `feat: 앱 위치 판단과 응용 프로그램 폴더로 옮기기 추가`

### Task 7: 화면과 조립

**Files:**
- Create: `Sources/GuraCleaner/UpdateViews.swift`, `Sources/GuraCleaner/AppRelaunch.swift`
- Modify: `Sources/GuraCleaner/GuraCleanerApp.swift`, `Sources/GuraCleaner/ContentView.swift`

**Interfaces:**
- Consumes: `UpdateModel`, `URLSessionUpdateHTTP`, `UpdateInstaller`, `UpdateKeys.publicKey`, `AppMover`, `AppLocation`, `AppVersion`, `AppModel.isBusy`
- `AppRelaunch.swift`:
  - `func relaunch(at appURL: URL)`
    - `/bin/sh -c 'while /bin/kill -0 "$1" 2>/dev/null; do /bin/sleep 0.2; done; /usr/bin/open "$2"' sh <현재 PID> <앱 경로>`를 `Process`로 띄운 뒤 `NSApp.terminate(nil)`을 부른다.
    - 경로는 위치 인자로만 넘긴다.
  - `func translocation(of bundleURL: URL) -> (isTranslocated: Bool, original: URL?)`
    - `dlopen("/System/Library/Frameworks/Security.framework/Security")`과 `dlsym`으로 `SecTranslocateIsTranslocatedURL`과 `SecTranslocateCreateOriginalPathForURL`을 찾는다.
    - 찾지 못하면 경로에 `/AppTranslocation/`가 있는지로 판단하고, original은 nil로 둔다.

조립(`GuraCleanerApp`):
- `Bundle.main`에서 읽는다.
  - `GuraUpdateRepository` → repository(없으면 nil)
  - `CFBundleShortVersionString` → `AppVersion`
  - `CFBundleIdentifier`
- 위치는 시작할 때 한 번 계산한다(`AppMover().location(…)`).
- `UpdateModel`의 install 클로저는 `UpdateInstaller(publicKey: UpdateKeys.publicKey, currentApp: Bundle.main.bundleURL, …).install`이다. relaunch 클로저는 `relaunch(at: Bundle.main.bundleURL)`이다.
- 창의 `.task`에서 검사와 함께 실행한다. 위치가 `.applications`일 때만 `await updateModel.check()`를 부른다. 검사를 기다리게 하지 않는다(별도 Task).

화면(`ContentView` 머리글, `UpdateViews`):
- 업데이트 버튼
  - 위치가 `.applications`이고 상태가 `.available`·`.downloading`·`.failed`일 때만 보인다. 자리는 "다시 검사" 왼쪽이다.
  - 문구는 `"업데이트 \(새 버전)"`이다.
  - `model.isBusy`이면 끈다.
  - 누르면 시트를 연다.
- 시트
  - 제목 `"새 버전이 있습니다"`, 부제 `"\(현재) → \(새 버전)"`
  - 릴리스 노트는 `ScrollView` 안의 `Text(verbatim:)`로 보여 주고, 높이는 최대 240이다.
  - 상태에 따라 내용이 바뀐다.
    - `.available`: [나중에]는 시트를 닫고, [업데이트]는 `installUpdate()`를 부른다. [업데이트]는 `model.isBusy`일 때 끈다.
    - `.downloading`: `ProgressView`와 `"내려받는 중…"`. 버튼은 없다.
    - `.failed`: 사유 문구와 [닫기]. [닫기]는 `dismissFailure()`를 부르고 시트를 닫는다.
- 안내 줄
  - 위치가 `.elsewhere`이면 머리글 아래에 `"응용 프로그램 폴더로 옮겨야 업데이트할 수 있습니다."`와 [옮기기]를 보여 준다. 버튼은 `model.isBusy`일 때 끈다.
  - [옮기기]: `moveToApplications`가 성공하면 `relaunch(at: 새 경로)`, 실패하면 문구를 `"옮기지 못했습니다. Finder에서 직접 옮겨 주세요"`로 바꾸고 버튼을 숨긴다.
- `.notBundle`(swift run)이면 버튼, 안내 줄, 확인 모두 없다.

- [ ] **Step 1:** 구현한다.
- [ ] **Step 2:**
  - `swift build`에 경고가 없는지 확인한다.
  - `swift test`가 전체 통과하는지 확인한다.
  - `swift run GuraCleaner`로 5초 동안 실행해 본다. `.notBundle`이므로 버튼과 안내 줄이 없어야 한다. 클릭은 하지 않는다.
- [ ] **Step 3:** 실제 번들에서의 화면 확인은 Task 9에서 컨트롤러가 소유자와 함께 한다. 보고서에 "구현자가 확인하지 않은 항목"으로 적는다.
- [ ] **Step 4: Commit** — `feat: 업데이트 버튼·시트와 옮기기 안내 추가`

### Task 8: 아이콘·DMG·릴리스 스크립트·안내 문서

**Files:**
- Modify: `scripts/app.env`, `scripts/build-app.sh`, `site/index.html`, `README.md`
- Create: `scripts/release.sh`, `scripts/dmg/background.png`, `scripts/dmg/background@2x.png`

**Interfaces:**
- Consumes: `assets/AppIcon.png`, `scripts/update-key.swift sign|verify`
- Produces:
  - `build/구라청소기.app`
  - `build/GuraCleaner-<VERSION>.zip`
  - `build/GuraCleaner-<VERSION>.dmg`

- [ ] **Step 1: `scripts/app.env`**
  - `VERSION="0.2.0"`으로 바꾼다.
  - `UPDATE_REPO="HongnamKim/gura-cleaner"`를 추가한다.
  - 빌드 스크립트는 환경 변수 `UPDATE_REPO_OVERRIDE`가 있으면 그 값을 쓴다(Task 9의 시험 빌드용). 예: `UPDATE_REPO="${UPDATE_REPO_OVERRIDE:-$UPDATE_REPO}"`. 이 값은 빌드할 때만 바뀌고, 앱 안에는 실행 중에 바꾸는 장치가 없다.
- [ ] **Step 2: `scripts/build-app.sh`** (기존 단계를 유지하고 다음을 더한다)
  1. 아이콘: `assets/AppIcon.png`에서 `sips -z`로 16, 32, 128, 256, 512 크기와 각각의 @2x를 `AppIcon.iconset`에 만든다. `iconutil -c icns`로 `Contents/Resources/AppIcon.icns`를 만들고, Info.plist에 `CFBundleIconFile` = `AppIcon`을 넣는다.
  2. Info.plist에 `GuraUpdateRepository` = `$UPDATE_REPO`를 넣는다.
  3. zip은 지금처럼 만든다.
  4. DMG(설계 4.4, 6.6):
     1. 준비 폴더에 앱, `Applications -> /Applications` 심볼릭 링크, `.background/background.png`·`background@2x.png`를 둔다.
     2. `hdiutil create -srcfolder <준비 폴더> -volname "$APP_NAME" -fs HFS+ -format UDRW`로 이미지를 만든다.
     3. `hdiutil attach -readwrite -noverify -noautoopen`으로 마운트한다.
     4. `osascript`(Finder)로 아이콘 보기, 창 크기 640×400, 아이콘 크기 128, 배경 그림, 앱 (160,190)과 Applications (480,190) 위치를 저장하고 창을 닫는다.
     5. `sync`, `hdiutil detach`를 한다.
     6. `hdiutil convert -format UDZO`로 `build/GuraCleaner-$VERSION.dmg`를 만든다.
     - 이전 산출물과 마운트는 시작할 때 정리한다.
  - Finder 자동화가 macOS 권한 창 때문에 실패하면(-1743 등) 오류를 분명히 출력하고 멈춘다.
  - 배경 그림(640×400, @2x 1280×800):
    - 밝은 바탕에 왼쪽 앱 자리와 오른쪽 응용 프로그램 자리를 잇는 화살표가 있다.
    - 아래에 "구라청소기를 응용 프로그램 폴더로 끌어다 놓으세요" 문구가 있다.
    - 만드는 방법은 자유다(원조 요소 금지).
- [ ] **Step 3: `scripts/release.sh <버전> <노트 파일>`**
  - 다음을 확인하고, 하나라도 아니면 멈춘다.
    - `app.env`의 `VERSION`이 인자와 같다.
    - 현재 브랜치가 `main`이다.
    - 작업 트리가 깨끗하다.
    - 태그 `v<버전>`이 없다.
    - `UPDATE_REPO_OVERRIDE`가 비어 있다.
  - 순서: `build-app.sh` → `swift scripts/update-key.swift sign build/GuraCleaner-<버전>.zip` → `verify` → `gh release create v<버전> <dmg> <zip> <zip.sig> --target main --title "구라청소기 <버전>" --notes-file <노트 파일>`
  - **구현자는 이 스크립트를 실행하지 않는다.** `bash -n`으로 문법만 확인한다.
- [ ] **Step 4: `site/index.html`**
  - 내려받기 자산 찾기 정규식을 `/\.dmg$/`로 바꾼다.
  - 설치 방법을 DMG 기준으로 고친다.
    1. "내려받기"로 `GuraCleaner-<버전>.dmg`를 받아 연다.
    2. 창에서 `구라청소기`를 응용 프로그램 폴더로 끌어다 놓는다.
    3. 처음 열 때 "그래도 열기"를 누른다(지금 문구 유지).
    4. 제거 안내(지금 문구 유지).
  - "알아 둘 점"에 두 줄을 추가한다.
    - "앱을 열 때마다 새 버전이 있는지 GitHub에 확인합니다. 이때 IP 주소와 앱 버전이 GitHub에 전달됩니다."
    - "0.1.0을 쓰고 있다면 0.2.0을 한 번 직접 받아 주세요. 그 뒤부터는 앱 안에서 업데이트됩니다."
- [ ] **Step 5: `README.md`**
  - 설치 방법을 Step 4와 같은 순서로 고친다.
  - "기능"에 "새 버전 확인과 앱 안에서 업데이트(소유자 서명 확인)"를 넣는다.
  - "알아 둘 점"에 Step 4의 두 줄을 넣는다.
  - "원작자와 무관" 문구는 그대로 둔다.
- [ ] **Step 6: 검증**
  - `scripts/build-app.sh`를 실행한다. Finder 권한 창이 막으면 그 사실을 보고하고, DMG 외 단계까지만 확인한다.
  - `lipo -archs` → `x86_64 arm64`
  - `plutil -extract CFBundleIconFile raw` → `AppIcon`
  - `plutil -extract GuraUpdateRepository raw` → `HongnamKim/gura-cleaner`
  - `UPDATE_REPO_OVERRIDE=HongnamKim/x scripts/build-app.sh` 뒤에 같은 키가 `HongnamKim/x`이다. 확인 뒤 기본값으로 다시 빌드한다.
  - `hdiutil imageinfo build/GuraCleaner-0.2.0.dmg`가 성공한다.
  - `hdiutil attach -nobrowse -readonly`로 붙였을 때 앱과 `Applications` 링크가 있다. 확인 뒤 detach한다.
  - `bash -n scripts/release.sh`
  - `swift test`
- [ ] **Step 7: Commit** — `build: 아이콘·DMG·서명 릴리스 스크립트와 설치 안내 갱신`

### Task 9: 실제 확인 (메인 세션, 소유자와 함께)

설계 9장의 실제 확인을 한다. 사용하는 시험 저장소는 `HongnamKim/gura-cleaner-update-test`(공개, 임시)다.

- [ ] **Step 1: DMG 설치**
  1. `build/GuraCleaner-0.2.0.dmg`에 격리 속성을 붙인 복사본을 연다.
  2. 끌어다 놓기 창, 아이콘, 배경을 확인한다.
  3. DMG 안에서 앱을 바로 실행해 본다. 안내 줄이 뜨는지, [옮기기]를 누르면 `/Applications`에 설치되고 다시 실행되는지, 이때 업데이트 버튼이 숨겨지는지 확인한다.
  4. 다운로드 폴더에서 실행한 경우(App Translocation)도 같은 흐름인지, 원본이 휴지통으로 가는지 확인한다.
- [ ] **Step 2: 시험 저장소 준비**
  1. 소유자 확인 후 `gh repo create HongnamKim/gura-cleaner-update-test --public --add-readme`로 만든다(릴리스 태그가 가리킬 커밋이 있어야 한다).
  2. `UPDATE_REPO_OVERRIDE=HongnamKim/gura-cleaner-update-test`로 0.2.0을 빌드해 `/Applications`에 설치하고 실행한다. 아직 버튼이 없어야 한다.
- [ ] **Step 3: 정상 업데이트**
  1. `app.env`를 임시로 0.2.1로 바꿔 같은 설정으로 빌드한다. 이 변경은 커밋하지 않는다.
  2. zip에 서명해서 시험 저장소에 `v0.2.1` 정식 릴리스로 zip, sig, dmg를 올린다.
  3. 앱을 다시 연다.
  4. "업데이트 0.2.1" 버튼이 나오는지, 시트, 내려받기, 교체, 재실행을 확인한다. 실행 중인 앱 정보에 0.2.1이 보여야 한다.
- [ ] **Step 4: 서명이 틀린 업데이트**
  1. 0.2.2를 빌드하고, `.sig`를 다른 파일의 서명으로 바꿔 올린다.
  2. 시트에 "업데이트하지 못했습니다: 서명이 맞지 않습니다"가 나오고 앱이 0.2.1 그대로인지 확인한다.
- [ ] **Step 5: 정리**
  - `app.env`를 0.2.0으로 되돌린다.
  - 시험 저장소를 지운다. `delete_repo` 권한이 필요하므로, 소유자가 `! gh auth refresh -h github.com -s delete_repo`를 실행하거나 웹에서 지운다.
  - `/Applications`의 시험 빌드는 정식 0.2.0으로 바꾼다.
  - 결과를 `docs/notes/2026-12-06-update-verification.md`에 적는다.
  - `CLAUDE.md` "현재 상태"를 갱신한다: "0.2.0: 인앱 업데이트·DMG 설치. 남은 일: README 스크린샷, 소유자 아이콘으로 교체, 목록 확장 계획."
- [ ] **Step 6: Commit** — `docs: 인앱 업데이트 실제 확인 결과 기록`

정식 0.2.0 릴리스(`scripts/release.sh 0.2.0 <노트>`)는 브랜치 마무리 단계에서 한다. 순서는 최종 검토 → PR 병합 → main에서 릴리스다. 노트에는 0.1.0 사용자 안내를 넣는다.
