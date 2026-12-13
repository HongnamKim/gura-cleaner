# 더블클릭 한 번으로 설치 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** DMG 창에서 앱을 더블클릭하면 앱이 스스로 응용 프로그램 폴더에 설치되어 다시 열리고, "설치가 끝났습니다" 안내와 함께 DMG 디스크를 꺼내며, 원하면 받은 DMG를 휴지통으로 옮긴다.

**Architecture:** 판단·기록·디스크 이미지 조회는 `GuraCleanerCore`에 두고 가짜 폴더·가짜 명령으로 시험한다(Task 1·2). 앱(`GuraCleaner`)은 켜질 때 그 판단으로 지금의 `AppMover.moveToApplications`를 부르고 다시 열며, 다시 열린 앱이 완료 줄을 보인다(Task 3). DMG 창에서는 응용 프로그램 폴더 바로가기를 뺀다(Task 4). 가상 맥으로 확인하고(Task 5) 0.8.1로 낸다(Task 6).

**Tech Stack:** Swift 6 / SwiftUI, swift-testing, `hdiutil`, bash(`scripts/build-app.sh`), Tart 가상 맥(`~/gura-vm-research/bin/`), `gh`

**Spec:** `docs/specs/2026-12-13-one-click-install-design.md`

## Global Constraints

- macOS 13 이상, Apple 실리콘 전용. 화면과 문서는 한국어.
- 앱이 지우는 것은 사용자가 받은 설치 파일(DMG) 하나뿐이다. 사용자가 [설치 파일 휴지통으로]를 누를 때만, `FileManager.trashItem`으로 휴지통에만 옮긴다. 경로는 설치에 쓴 볼륨을 `hdiutil info`가 알려 준 원본이고 확장자가 `.dmg`일 때만이다. root 권한을 쓰지 않는다.
- 인앱 업데이트(`UpdateInstaller`, `UpdateModel`, 릴리스 자산 이름, 번들 ID, 앱 이름 `구라청소기.app`)는 바꾸지 않는다.
- 쓰기 가능한 곳(다운로드 폴더 등)에서 켜졌을 때는 지금처럼 [옮기기] 버튼을 쓴다. 자동 설치는 읽기 전용 위치(`AppLocation.elsewhere(readOnly: true)`)에서만 한다.
- 응용 프로그램 폴더에 더 새 버전이 있으면 자동으로 설치하지 않는다. 같은 버전이나 옛 버전이면 바꾼다.
- 실제 저장소(`HongnamKim/gura-cleaner`)에 시험 릴리스를 올리지 않는다. 가상 맥 시험은 로컬 DMG에 격리 속성을 붙여서 한다.
- 메인 맥에 보안 프로그램을 받거나 설치하지 않는다.
- 완료 줄 문구: "설치가 끝났습니다. 다음부터는 응용 프로그램 폴더나 Launchpad에서 여세요." 버튼: "설치 파일 휴지통으로", "닫기". DMG 배경 문구: "구라청소기를 더블클릭하세요".

## Review Focus

- 임시 위치 실행(App Translocation)인데 원래 경로를 모를 때(`original: nil`): 자동 설치는 하고, 디스크 꺼내기·휴지통 버튼은 없이 완료 줄만 보인다(Task 1 Step 1 `readOnlyWithoutOriginalInstalls`, Task 3 Step 3).
- 응용 프로그램 폴더에 더 새 버전이 있을 때: 자동 설치하지 않고 [옮기기] 안내 줄이 보인다(Task 1 Step 1 `newerInstalledBlocks`, Task 5 Step 4).
- 복사 실패(관리자가 아닌 계정 등): 앱은 그대로 쓸 수 있고 "옮기지 못했습니다" 안내 줄이 보인다(Task 3 Step 3, 기존 `failureLeavesEverything`).
- 완료 표시가 남아 있는 채로 다시 열리지 않았을 때·인앱 업데이트 뒤: 완료 줄은 응용 프로그램 폴더에서 처음 열릴 때 한 번만, 업데이트 뒤에는 보이지 않는다(Task 1 Step 1 `noticeTakenOnce`, Task 6 Step 5).
- `hdiutil info`에 이미지가 여럿이거나 볼륨 이름이 한글일 때: 설치에 쓴 볼륨의 원본만 고른다(Task 2 Step 1 `picksImageByMountPoint`).

---

### Task 1: 자동 설치 판단과 설치 표시 (Core)

**Files:**
- Create: `Sources/GuraCleanerCore/Update/LaunchInstall.swift`
- Test: `Tests/GuraCleanerCoreTests/LaunchInstallTests.swift`

**Interfaces:**
- Consumes: `AppLocation`, `AppMover(applicationsDirectory:trash:run:)`, `AppVersion`(이미 있음), 테스트 도우미 `makeFakeApp(in:bundleID:version:)`(이미 있음).
- Produces:
  - `extension AppMover { public func installedVersion(appName: String) -> AppVersion? }` — `applicationsDirectory/<appName>/Contents/Info.plist`의 `CFBundleShortVersionString`. 없거나 못 읽으면 nil.
  - `extension AppMover { public func shouldInstallOnLaunch(location: AppLocation, appName: String, ownVersion: AppVersion?) -> Bool }` — `location`이 `.elsewhere(_, readOnly: true)`이고 `ownVersion`이 있으며, 설치된 버전이 없거나 `ownVersion` 이하일 때만 true.
  - `public struct InstallNotice: Equatable, Sendable { public let volumePath: String?; public init(volumePath: String?) }`
  - `public enum InstallNoticeStore { public static func save(_ notice: InstallNotice, to defaults: UserDefaults); public static func take(from defaults: UserDefaults) -> InstallNotice? }` — 키 `GuraInstallNotice`. `take`는 읽고 지운다. 볼륨 경로가 없는 표시도 구분해 저장한다.

- [ ] **Step 1: 실패하는 시험 쓰기** — `LaunchInstallTests`(임시 폴더의 `Applications`를 쓰는 `AppMover`, `UserDefaults(suiteName: "gura-test-\(UUID())")`):
  - `readOnlyWithoutInstalledInstalls`: `.elsewhere(original: dmgApp, readOnly: true)`, 설치본 없음, own `0.8.1` → true
  - `readOnlyWithoutOriginalInstalls`: `.elsewhere(original: nil, readOnly: true)` → true
  - `writableOrApplicationsDoesNot`: `.elsewhere(readOnly: false)`, `.applications`, `.notBundle` → 모두 false
  - `newerInstalledBlocks`: 설치본 `0.9.0`, own `0.8.1` → false
  - `sameOrOlderInstalledReplaces`: 설치본 `0.8.1`·`0.8.0`, own `0.8.1` → true
  - `unknownOwnVersionDoesNot`: own nil → false
  - `installedVersionReadsPlist`: 설치본 `0.8.0` → `AppVersion("0.8.0")`, 설치본 없음 → nil
  - `noticeTakenOnce`: `save(InstallNotice(volumePath: "/Volumes/구라청소기"))` → `take` == 그 값, 다시 `take` == nil. `volumePath: nil`로 저장해도 `take`가 `InstallNotice(volumePath: nil)`을 돌려준다.
- [ ] **Step 2: 실행해 실패 확인** — `swift test --filter LaunchInstallTests` → 컴파일 오류(이름 없음).
- [ ] **Step 3: 구현** — 위 Interfaces 그대로. 표시는 `[String: String]` 사전(볼륨 경로 없으면 빈 사전)으로 저장한다.
- [ ] **Step 4: 실행해 통과 확인** — `swift test --filter LaunchInstallTests` → 8개 통과. `swift test` 전체 통과.
- [ ] **Step 5: 커밋** — `git commit -m "feat: DMG에서 켜졌을 때 자동 설치 판단과 설치 표시"`

### Task 2: 설치 디스크 꺼내기와 설치 파일 찾기 (Core)

**Files:**
- Create: `Sources/GuraCleanerCore/Update/DiskImage.swift`
- Create: `Tests/GuraCleanerCoreTests/Fixtures/hdiutil-info.plist`(실제 `hdiutil info -plist` 결과를 바탕으로, 이미지 두 개: 하나는 `/Volumes/구라청소기`에 연결된 `/Users/tester/Downloads/GuraCleaner-0.8.1.dmg`, 다른 하나는 다른 볼륨의 `.dmg`)
- Test: `Tests/GuraCleanerCoreTests/DiskImageTests.swift`

**Interfaces:**
- Produces:
  - `public struct DiskImage: Sendable { public init(run: @escaping @Sendable (String, [String]) -> (status: Int32, stdout: String, stderr: String) = { CommandRunner.run($0, $1) }) }`
  - `public func imageFile(mountPoint: String) -> URL?` — `/usr/bin/hdiutil info -plist`의 `images[].system-entities[].mount-point`가 `mountPoint`와 같은(끝의 `/` 무시) 이미지의 `image-path`. 확장자가 `.dmg`(대소문자 무시)가 아니거나, 명령 실패·형식 오류·못 찾음이면 nil.
  - `@discardableResult public func detach(mountPoint: String) -> Bool` — `/usr/bin/hdiutil detach <mountPoint>`(강제 옵션 없음), 종료 코드 0이면 true.

- [ ] **Step 1: 실패하는 시험 쓰기** — 가짜 `run`이 픽스처를 돌려준다:
  - `picksImageByMountPoint`: `/Volumes/구라청소기`와 `/Volumes/구라청소기/` → `/Users/tester/Downloads/GuraCleaner-0.8.1.dmg`
  - `unknownMountPointIsNil`: `/Volumes/없음` → nil
  - `nonDmgImageIsNil`: 그 볼륨의 `image-path`가 `.sparseimage`인 변형 → nil
  - `commandFailureIsNil`: status 1 → nil, stdout `"not a plist"` → nil
  - `imageFileRunsHdiutilInfo`: 받은 인자 == `("/usr/bin/hdiutil", ["info", "-plist"])`
  - `detachRunsHdiutilDetach`: 받은 인자 == `("/usr/bin/hdiutil", ["detach", "/Volumes/구라청소기"])`, status 0 → true, 1 → false
- [ ] **Step 2: 실행해 실패 확인** — `swift test --filter DiskImageTests` → 컴파일 오류.
- [ ] **Step 3: 구현** — `PropertyListSerialization`으로 읽는다.
- [ ] **Step 4: 실행해 통과 확인** — `swift test --filter DiskImageTests` 통과, `swift test` 전체 통과.
- [ ] **Step 5: 커밋** — `git commit -m "feat: 설치에 쓴 디스크 이미지 찾기와 꺼내기"`

### Task 3: 켜질 때 자동 설치와 완료 줄 (앱)

**Files:**
- Modify: `Sources/GuraCleaner/GuraCleanerApp.swift`(init, `AppDelegate.applicationDidFinishLaunching`, `body`)
- Modify: `Sources/GuraCleaner/UpdateViews.swift`(`MoveBanner`, 새 `InstallDoneBanner`)
- Modify: `Sources/GuraCleaner/ContentView.swift`(완료 줄 자리)

**Interfaces:**
- Consumes: Task 1의 `shouldInstallOnLaunch`, `InstallNotice`, `InstallNoticeStore`; Task 2의 `DiskImage`; 기존 `AppMover.moveToApplications`, `relaunch(at:)`, `translocation(of:)`.

동작(화면 코드라 단위 시험 대신 빌드와 Task 5의 가상 맥으로 확인한다):
- init에서 `location`을 구한 뒤 `shouldInstallOnLaunch(location:appName: bundleURL.lastPathComponent, ownVersion: version)`이 true면 `moveToApplications`를 부른다.
  - 성공: `InstallNoticeStore.save(InstallNotice(volumePath: <원래 경로의 볼륨 마운트 지점, URLResourceKey.volumeURLKey; 원래 경로를 모르면 nil>), to: .standard)`, 새 위치를 `pendingRelaunch`(파일 전역 `@MainActor var pendingRelaunch: URL?`)에 둔다.
  - 실패: `MoveBanner`가 처음부터 "옮기지 못했습니다…"로 보이게 한다(`MoveBanner(model:location:failed:)` 초기값).
- `pendingRelaunch`가 있으면 창은 `ContentView` 대신 가운데에 `ProgressView("응용 프로그램 폴더에 설치하는 중…")`만 보이고 검사·업데이트 확인을 시작하지 않는다. `applicationDidFinishLaunching`이 `relaunch(at:)`를 부른다.
- `location == .applications`이면 init에서 `InstallNoticeStore.take(from: .standard)`를 한 번 읽어 `ContentView`에 넘기고, 값이 있으면 머리글 아래(지금 `MoveBanner` 자리)에 `InstallDoneBanner`를 보인다.
- `InstallDoneBanner`(모양은 `MoveBanner`와 같게, 앞에 `checkmark.circle.fill`):
  - 나타날 때 `volumePath`가 있으면 백그라운드에서 `imageFile(mountPoint:)`를 먼저 구하고 `detach(mountPoint:)`한다. 구한 파일이 실제로 있으면 [설치 파일 휴지통으로]를 보인다.
  - [설치 파일 휴지통으로]: `FileManager.default.trashItem`. 성공하면 문구를 "설치가 끝났습니다. 설치 파일은 휴지통으로 옮겼습니다."로, 실패하면 "설치 파일을 휴지통으로 옮기지 못했습니다."로 바꾸고 버튼을 감춘다.
  - [닫기]: 줄을 감춘다.
- `MoveBanner`의 [옮기기]가 성공하면 다시 열기 전에 `InstallNoticeStore.save(InstallNotice(volumePath: <읽기 전용이면 볼륨 마운트 지점, 아니면 nil>))`를 한다.

- [ ] **Step 1: 구현** — 위 동작대로.
- [ ] **Step 2: 빌드·시험** — `swift build` 경고 없이 성공(기존 경고 제외), `swift test` 전체 통과.
- [ ] **Step 3: 코드로 확인** — 실제 동작은 서명·공증된 DMG가 있어야 하므로 Task 5에서 본다. 여기서는 코드를 읽어 아래를 확인하고 장부에 적는다: `original: nil`이면 `volumePath`가 nil이라 디스크 꺼내기·휴지통 버튼이 없다; 복사 실패면 `failed: true`로 시작한다; 업데이트의 `relaunch`는 표시를 저장하지 않는다.
- [ ] **Step 4: 커밋** — `git commit -m "feat: DMG에서 켜면 응용 프로그램 폴더에 설치하고 완료를 알림"`

### Task 4: DMG 창과 설치 안내 문서

**Files:**
- Modify: `scripts/build-app.sh:105-145`(바로가기 링크와 그 위치 지정 줄 빼기, 앱 아이콘 가운데 `{320, 170}`, 주석)
- Modify: `scripts/dmg/background.png`(640×400), `scripts/dmg/background@2x.png`(1280×800) — 지금 그림과 같은 배경·글꼴 느낌, 화살표 없이 아래쪽 가운데에 "구라청소기를 더블클릭하세요". 그림은 작업 공간의 일회용 스크립트로 만들고 그림만 커밋한다.
- Modify: `README.md:66-68`, `site/index.html:91-93`, `docs/specs/2026-12-06-in-app-update-design.md`(13, 22, 46행과 4.4 DMG 창 그림)
- Test: 작업 공간의 `dmg-check.sh`(만든 DMG를 읽기 전용으로 연결해 `Applications` 항목 없음, `구라청소기.app` 있음, `.background/background.tiff` 있음, 연결 해제), `docs-check.sh`

- [ ] **Step 1: 실패하는 확인 쓰기** — `dmg-check.sh`, `docs-check.sh`(README·site 2단계가 "더블클릭", "끌어다 놓" 없음; 업데이트 설계에 "끌어다 놓기 창" 없음).
- [ ] **Step 2: 실행해 실패 확인** — 지금 `build/`의 DMG와 문서로 둘 다 FAIL.
- [ ] **Step 3: 구현** — 그림, `build-app.sh`, 문서. README·site 설치 단계:
  1. DMG를 받아 엽니다.
  2. 창에서 `구라청소기`를 더블클릭합니다. 처음 열 때 macOS가 인터넷에서 받은 앱인지 물으면 [열기]를 누릅니다. 응용 프로그램 폴더에 저절로 설치되고 "설치가 끝났습니다" 안내가 뜹니다.
  3. "선택한 프로그램 제거"를 누르면 …(지금 3단계에서 "앱을 열고 " 뺀 그대로)
- [ ] **Step 4: 빌드와 확인** — `scripts/build-app.sh`(서명·공증 포함, 몇 분) → `dmg-check.sh`, `docs-check.sh` 모두 PASS. 배경 그림을 눈으로 확인한다.
- [ ] **Step 5: 커밋** — `git commit -m "feat: DMG 창을 더블클릭 설치 안내로 바꿈"`

### Task 5: 가상 맥 확인

**Files:**
- Create: `docs/notes/2026-12-13-one-click-install-verification.md`

- [ ] **Step 1: 준비** — `tart clone gg-base gg-install`, 화면 있게 실행. 소유자가 시스템 설정에서 앱 허용을 기본값(확인된 개발자 포함)으로 바꾼다(`gg-base`는 App Store만 허용). Task 4의 DMG를 `~/Downloads`에 넣고 `com.apple.quarantine`을 Safari 형식(`0083;<16진 시각>;Safari;<UUID>`)으로 붙인다.
- [ ] **Step 2: 처음 설치** — 소유자가 DMG를 열어 창 모양(앱 아이콘과 문구만)을 확인하고 앱을 더블클릭 → [열기]. 확인: `/Applications/구라청소기.app`에서 실행 중, 완료 줄 보임, `/Volumes/구라청소기` 없음, `spctl -a -vv -t exec` → `source=Notarized Developer ID`.
- [ ] **Step 3: 휴지통 버튼** — [설치 파일 휴지통으로] → 다운로드 폴더 권한 창이 뜨는지 소유자가 본다. DMG가 `~/.Trash`로 갔는지 본다. **권한 창이 뜨면** 설계대로 버튼을 뺀다: Task 3의 `InstallDoneBanner`에서 버튼과 `imageFile` 조회를 빼고(디스크 꺼내기는 남김) 다시 빌드해 Step 2를 반복한다.
- [ ] **Step 4: 더 새 버전이 있을 때** — 설치본의 `CFBundleShortVersionString`을 `9.0`으로 바꾼 뒤 DMG 앱을 다시 연다 → 자동 설치하지 않고 [옮기기] 안내 줄, 설치본 버전은 `9.0` 그대로.
- [ ] **Step 5: 기록과 커밋** — 결과 표와 찾은 문제를 노트에 쓴다. `git commit -m "docs: 더블클릭 설치 가상 맥 확인 기록"`. 가상 맥 복제본은 소유자 확인 뒤 지운다.

### Task 6: 0.8.1 릴리스

- [ ] **Step 1: PR과 병합** — 브랜치를 올리고 PR을 만든 뒤 병합한다(소유자가 릴리스까지 진행하라고 함).
- [ ] **Step 2: main에서 버전과 상태** — `CLAUDE.md` 현재 상태에 "더블클릭 설치(feat/one-click-install)·0.8.1 릴리스" 한 줄, `scripts/app.env`의 `VERSION="0.8.1"`. 커밋 두 개(`docs: 현재 상태에 0.8.1 릴리스 추가`, `chore: 버전 0.8.1`) 후 푸시.
- [ ] **Step 3: 릴리스** — 노트(작업 공간) 작성 후 `scripts/release.sh 0.8.1 <노트>`. 종료 코드 0.
- [ ] **Step 4: 공개 파일 확인** — GitHub에서 받은 DMG·zip: 공증·staple, 앱 버전 0.8.1, DMG 안에 `Applications` 항목 없음, `releases/latest` → v0.8.1.
- [ ] **Step 5: 실제 업데이트 확인** — 새 가상 맥 복제본에 실제 0.8.0 DMG를 설치해 열고 [업데이트] → 0.8.1로 바뀌어 다시 열림, 완료 줄은 보이지 않음. 결과를 Task 5 노트에 더해 main에 커밋·푸시한다. 복제본은 소유자 확인 뒤 지운다.
