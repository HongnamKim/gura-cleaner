# 구라청소기 1차 버전 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 맥에 설치된 국내 보안 프로그램 4종(ASTx, CrossWeb EX, IPinside, SoftForum/AnySign)을 찾아서, 관리자 비밀번호 한 번으로 흔적까지 지우는 SwiftUI 앱을 만든다.

**Architecture:** 로직은 테스트 가능한 라이브러리 `GuraCleanerCore`에 두고, 앱 타깃 `GuraCleaner`는 화면과 조립만 맡는다. 흐름은 내장 목록(`Catalog`) → `Scanner`(읽기 전용) → `RemovalPlanner` → `ScriptBuilder` 순서다. 마지막에 만든 셸 스크립트 하나를 `osascript`로 root 권한으로 실행하고, 출력을 파싱한 뒤 다시 검사해서 결과 보고서를 만든다. 모든 시스템 접근은 프로토콜 뒤에 둔다. 그래서 테스트는 가짜 루트 폴더와 가짜 프로브로 돈다.

**Tech Stack:** Swift 6.4 툴체인(Swift 5 언어 모드), SwiftUI, Swift Package Manager, Swift Testing, Security 프레임워크, CryptoKit. 외부 패키지는 쓰지 않는다.

**Spec:** `docs/specs/2026-12-06-gura-cleaner-design.md`

## Global Constraints

- 지원 OS는 macOS 13(Ventura) 이상이다. Apple Silicon과 Intel을 둘 다 지원하는 유니버설 빌드로 만든다.
- 화면 문구는 한국어로 쓴다.
- 앱 이름은 "구라청소기", 부제는 "맥용 보안 프로그램 제거기"다. 영문 식별자는 `GuraCleaner`(실행 파일)와 `gura-cleaner`(저장소)다.
- 앱 이름, 번들 ID, 버전은 `scripts/app.env` 한 곳에서만 정의한다.
- 앱 정보 화면에 "구라제거기에 대한 오마주이며 원작자(BLUEnLIVE)와 무관합니다."를 표시한다.
- 관리자 비밀번호는 앱이 제거 한 번에 한 번만 묻는다(`osascript` 1회). 단, 신뢰 설정이 걸린 인증서를 지울 때는 그보다 먼저 macOS가 인증서마다 자체 확인 창을 띄운다(위험 실험 R5, `docs/notes/2026-12-06-risk-spike.md`).
- 애플 서명은 하지 않는다. ad-hoc 서명만 한다.
- `CLAUDE.md`의 안전 규칙 1~6이 모든 태스크에 적용된다. 요약하면 이렇다: NPKI 금지, 정확한 경로만, 내장 데이터만, root 스크립트 값은 이스케이프, 인증서는 지문이나 DN 전체+자체 서명으로만 매칭, 실제 시스템 삭제는 사용자 확인 후.
- 모든 커밋 메시지 끝에 `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` 줄을 넣는다.

## 설계 문서와 다르게 정한 것 (계획 판단)

- **결과 상태는 "삭제됨/실패"만 구현한다.** 설계 5.4.1의 "재시동 후 정리됨/직접 조치 필요"는 1차 목록 4종에 해당하는 프로그램이 없다(설계 5.4.1 마지막 문단). 그런 프로그램을 목록에 추가할 때 함께 만든다.
- **같은 라벨의 개인 키는 삭제하지 않는다(설계 5.2.1).** 이 맥에서 발견되지 않았다. 라벨만으로 지우면 안전 규칙 5("이름만 보고 지우지 않는다")와 충돌한다.
- **CrossWeb EX의 서비스 Label과 실행 파일 경로는 파일 이름에서 추정한 값이다.** plist가 깨진 심볼릭 링크라 Label을 읽을 수 없다. 해당 Label이 없으면 bootout은 "없음"으로 성공 처리되므로 해가 없다.
- **목록 확장(TouchEn nxKey 등)은 이 계획의 범위 밖이다.** 실제 설치와 조사가 필요해서 별도 계획으로 한다.
- **GitHub Release 생성(공개 배포)은 이 계획에 넣지 않는다.** 배포 시점에 소유자가 정한다.
- **신뢰 설정 제거는 앱 프로세스에서 Security API(`SecTrustSettingsRemoveTrustSettings`)로 직접 한다.** 위험 실험에서 root 스크립트로는 관리자 영역 신뢰를 지울 수 없음을 확인했다(macOS 확인 창 필요). 실행 순서는 ① 신뢰 제거(macOS 확인 창, 인증서마다) → ② root 스크립트(osascript 비밀번호 창) → ③ 사용자 스크립트(로그인 키체인 인증서 삭제)다. ①에서 취소하면 아무것도 지우지 않는다. 신뢰 제거에 실패한 인증서는 ②·③에서 지우지 않는다(숨은 신뢰 항목이 남지 않게). 이 결정은 사용자가 확인했다.

## Review Focus

1. **깨진 심볼릭 링크:** CrossWeb EX의 LaunchAgent처럼 대상이 사라진 링크도 "있음"으로 찾고, 링크만 지워야 한다(`lstat` 기준). → Task 5 `brokenSymlinkIsFound`, Task 7 `scriptExecutesAgainstTempFiles`
2. **일부만 남은 프로그램:** 사용자가 앱을 이미 휴지통에 버려서 빈 폴더, plist, 인증서만 남은 경우에도 목록에 나오고 끝까지 지워져야 한다. → Task 5 `findsProgramFromPathOnly`, `certificateOnlyProgramListed`
3. **경로의 공백·한글·특수문자, 그리고 root에서의 `~`:** `/Library/Application Support/…`, 따옴표, `$`, 백틱이 들어간 경로도 정확히 그 파일만 지워야 한다. root 스크립트에는 `~`가 남으면 안 된다(root의 `~`는 `/var/root`다). → Task 7 `scriptExecutesAgainstTempFiles`, `scriptHasNoTilde`
4. **비밀번호 창·확인 창 취소:** macOS 신뢰 확인 창이나 앱의 비밀번호 창에서 취소하면, 그 뒤 단계는 하나도 실행하지 않고 오류 메시지 없이 목록으로 돌아가야 한다. → Task 8 `cancelledPasswordDeletesNothing`, `cancelledTrustDialogDeletesNothing`, Task 9 `cancelledPasswordReturnsToReady`
5. **지운 뒤에도 남아 있음:** 데몬이 되살아나거나 삭제가 조용히 실패한 경우다. 스크립트가 성공을 보고해도 다시 검사에서 발견되면 "삭제됨"이 아니라 실패("삭제 후에도 남아 있음")로 보여야 한다. → Task 8 `stillPresentAfterRemoval`

## 파일 구조

```
Package.swift
Sources/GuraCleanerCore/
  Models.swift          모델 타입 (SecurityProgram, FoundItem, CertificateInfo 등)
  SafetyGuard.swift     삭제 경로 검증
  Catalog.swift         내장 제거 목록 4종
  Certificates.swift    DER 파싱, 인증서 매칭
  Scanner.swift         프로브 프로토콜 + LocalFileSystem + Scanner
  SystemProbes.swift    실제 시스템 연결부 (libproc, launchctl, security, pkgutil)
  RemovalPlan.swift     RemovalStep, RemovalPlanner
  ScriptBuilder.swift   셸 스크립트 생성, ResultParser
  Runners.swift         ScriptRunner (사용자 셸, osascript 관리자), 신뢰 설정 제거(Security API)
  RemovalService.swift  제거 실행과 보고서
  AppModel.swift        화면 상태
  DisplayText.swift     항목 표시 문구
Sources/GuraCleaner/
  GuraCleanerApp.swift  @main, 조립, 앱 정보
  ContentView.swift  ProgramRow.swift  ConfirmSheet.swift  ResultView.swift
Tests/GuraCleanerCoreTests/
  *Tests.swift, Fixtures/test-ca.der, Fixtures/test-leaf.der
scripts/
  app.env  build-app.sh  spike/risk-spike.sh
docs/notes/
  2026-12-06-risk-spike.md  2026-12-06-real-machine-verification.md
```

## 태스크 의존성

- Task 1(위험 실험)과 Task 12(실제 맥 검증)는 사용자가 비밀번호를 입력해야 하므로 메인 세션에서 사용자와 함께 진행한다.
- 의존 관계는 이렇다: 2 → 3, 4 → 5 → 6, 7은 2·4에 의존, 8 → 7, 9 → 8, 10 → 6·8·9, 11 → 10, 12 → 11·1.

---

### Task 1: 위험 실험 (일회성 실험, 테스트 없음)

설계 7장의 위험 중 더미로 확인할 수 있는 것(R3, R4, R5)과 신뢰 설정 내보내기를 먼저 확인한다. R1(앱 관리 권한)과 R2(ASTx 자기 보호)는 실제 대상이 필요해서 Task 12에서 확인한다.

**Files:**
- Create: `scripts/spike/risk-spike.sh`
- Create: `docs/notes/2026-12-06-risk-spike.md`

- [ ] **Step 1: 사용자에게 알리고 확인받기**

  다음 내용을 알리고 진행 여부를 묻는다.
  - 더미 LaunchDaemon(`io.github.hongnamkim.guracleaner.spike`)과 더미 루트 인증서("GuraCleaner Spike CA")를 시스템에 잠깐 추가했다가 지운다.
  - 관리자 비밀번호 창이 두 번(setup, teardown) 뜬다. 취소 테스트를 하면 한 번 더 뜬다.

- [ ] **Step 2: `scripts/spike/risk-spike.sh` 작성**

  `setup`, `teardown`, `cancel-test` 세 가지 하위 명령을 둔다. 작업 폴더는 `${TMPDIR}gura-spike/`에 고정한다(실행 사이에 유지되어야 하므로).
  - **setup:**
    1. 사용자 권한으로 openssl 테스트 CA를 만든다: `-subj "/C=KR/O=GuraCleaner Spike/CN=GuraCleaner Spike CA"`, `ca.pem`.
    2. root 스크립트를 만들어 아래 osascript 형식으로 실행한다. 스크립트 내용은 세 가지다.
       - plist 작성: Label은 위 이름, `ProgramArguments ["/bin/sleep","600"]`, `RunAtLoad true`, 위치는 `/Library/LaunchDaemons/io.github.hongnamkim.guracleaner.spike.plist`.
       - `launchctl bootstrap system <plist>`
       - `security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain ca.pem`
  - **teardown:** Task 7의 스크립트 머리말(`step`/`bootout`/`untrust` 함수)을 그대로 붙인 root 스크립트를 실행한다. 순서는 이렇다.
    1. `bootout system/<label>`
    2. `/bin/rm -f -- <plist>`
    3. `untrust -d ca.pem`
    4. `security delete-certificate -Z <SHA1> /Library/Keychains/System.keychain`
  - **cancel-test:** `echo hi`만 하는 root 스크립트를 실행한다. 사용자는 비밀번호 창에서 "취소"를 누른다.
  - **osascript 형식(Task 8과 동일):** 아래 명령으로 실행한다.

```bash
/usr/bin/osascript -e 'on run argv' \
  -e 'do shell script "/bin/sh " & quoted form of (item 1 of argv) with administrator privileges without altering line endings' \
  -e 'end run' "$script_file"
```

- [ ] **Step 3: setup 실행 후 관찰**

  다음을 실행해서 결과를 기록한다.
  - `sfltool dumpbtm | grep -c guracleaner.spike` → 개수 기록(R4).
  - `security trust-settings-export -d "${TMPDIR}gura-spike/admin-trust.plist"` → 확인 창 없이 exit 0이어야 한다. plist의 `trustList` 키에 spike CA의 SHA-1(대문자 16진수)이 있어야 한다.
  - `security trust-settings-export "${TMPDIR}gura-spike/user-trust.plist"` → 사용자 영역에 설정이 없을 때의 exit code와 메시지를 기록한다.

- [ ] **Step 4: teardown 실행 후 관찰**

  - 비밀번호 창이 한 번만 뜨고, 추가 확인 창이 없어야 한다(R5).
  - 출력 줄이 `RESULT\t<n>\tok` 형식이고 줄바꿈이 `\n`인지 확인한다. `od -c`로 `\r`이 없는지 본다(R3).
  - `security find-certificate -c "GuraCleaner Spike CA" /Library/Keychains/System.keychain` → 결과가 없어야 한다.
  - `security dump-trust-settings -d`에 spike CA가 없어야 한다.
  - 다시 `sfltool dumpbtm | grep -c guracleaner.spike` → 개수를 기록한다(R4).
  - 이미 내려간 서비스에 `launchctl bootout system/<label>`을 한 번 더 실행해서 오류 메시지 원문을 기록한다(Task 7의 `bootout` 함수 패턴 확인용).

- [ ] **Step 5: cancel-test 실행 후 관찰**

  osascript의 exit code, 그리고 stderr에 `(-128)`이 들어 있는지 기록한다.

- [ ] **Step 6: 결과 문서화**

  `docs/notes/2026-12-06-risk-spike.md`에 R3, R4, R5, 신뢰 설정 내보내기, bootout 메시지 결과를 적는다.
  - **중단 조건:** R5에서 추가 확인 창이 뜨거나 실패한 경우, 또는 `trust-settings-export -d`가 확인 창을 띄운 경우에는 여기서 멈추고 사용자에게 보고한다. 설계 변경이 필요하다.
  - bootout 메시지가 Task 7 `bootout` 함수의 패턴과 다르면, 관찰한 문구를 Task 7 패턴에 추가하라고 노트에 적는다.

- [ ] **Step 7: Commit**

```bash
git add scripts/spike/risk-spike.sh docs/notes/2026-12-06-risk-spike.md
git commit -m "chore: 권한·인증서·BTM 위험 실험 결과 기록" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 2: 패키지 뼈대, 모델, SafetyGuard

**Files:**
- Create: `Package.swift`, `Sources/GuraCleanerCore/Models.swift`, `Sources/GuraCleanerCore/SafetyGuard.swift`
- Create: `Sources/GuraCleaner/GuraCleanerApp.swift` (자리표시. Task 10에서 교체)
- Test: `Tests/GuraCleanerCoreTests/SafetyGuardTests.swift`

**Interfaces:**
- Produces: 아래 `Models.swift` 타입 전부. 그리고 `SafetyGuard.validatedPath(_ raw: String, home: String) throws -> String`, `enum SafetyViolation: Error, Equatable { case notAbsolute, containsGlob, containsParentReference, forbiddenLocation, protectedData }`

- [ ] **Step 1: `Package.swift` 작성**

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GuraCleaner",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "GuraCleaner", targets: ["GuraCleaner"])],
    targets: [
        .target(name: "GuraCleanerCore"),
        .executableTarget(name: "GuraCleaner", dependencies: ["GuraCleanerCore"]),
        .testTarget(name: "GuraCleanerCoreTests", dependencies: ["GuraCleanerCore"]),
    ],
    swiftLanguageModes: [.v5]
)
```

  자리표시 앱은 이렇게 만든다: `@main struct GuraCleanerApp: App { var body: some Scene { WindowGroup { Text("구라청소기") } } }`

- [ ] **Step 2: `Models.swift` 작성**

  아래 블록은 실제 코드가 아니라 **타입과 필드 목록**이다. 모든 타입은 `public`이고, 필드는 `public let`이다. 각 struct에는 public memberwise init을 둔다.

```swift
public enum LaunchdDomain: String, Sendable, Hashable { case system, user }   // user = gui/<uid>
public struct LaunchdService: Sendable, Hashable { label: String; domain: LaunchdDomain; plistPath: String? }
public struct DNAttribute: Sendable, Hashable { oid: String; value: String }
public struct DistinguishedName: Sendable, Hashable {
    attributes: Set<DNAttribute>
    init(attributes:)
    init(cn: String? = nil, o: String? = nil, ou: String? = nil, l: String? = nil,
         st: String? = nil, c: String? = nil, email: String? = nil)  // nil은 넣지 않음
    var commonName: String?
    // OID: cn 2.5.4.3, o 2.5.4.10, ou 2.5.4.11, l 2.5.4.7, st 2.5.4.8, c 2.5.4.6, email 1.2.840.113549.1.9.1
}
public enum CertificateMatcher: Sendable, Hashable {
    case sha1(String)                       // 대문자 16진수 40자, 콜론 없음
    case selfSignedSubject(DistinguishedName)
}
public struct SecurityProgram: Sendable, Hashable, Identifiable {
    id: String; name: String; vendor: String; summary: String
    launchdServices: [LaunchdService]; processPaths: [String]; paths: [String]
    certificates: [CertificateMatcher]; receiptIDs: [String]
}
public enum KeychainLocation: Sendable, Hashable {
    case system                              // path == "/Library/Keychains/System.keychain"
    case login(path: String)
    var path: String
}
public struct CertificateInfo: Sendable, Hashable {
    sha1: String; subject: DistinguishedName; issuer: DistinguishedName; notBefore: Date?
    der: Data; keychain: KeychainLocation; adminTrusted: Bool; userTrusted: Bool
    var isSelfSigned: Bool { subject == issuer }
}
public struct RunningProcess: Sendable, Hashable { pid: Int32; executablePath: String }
public enum FoundItem: Sendable, Hashable {
    case launchdService(LaunchdService), process(RunningProcess), path(String),
         certificate(CertificateInfo), receipt(String)
}
public struct ScanResult: Sendable, Hashable, Identifiable { program: SecurityProgram; items: [FoundItem]; var id: String { program.id } }
```

- [ ] **Step 3: 실패하는 테스트 작성 — `SafetyGuardTests.swift`**

```swift
import Testing
@testable import GuraCleanerCore

let home = "/Users/tester"

@Test func expandsTildeAndStripsTrailingSlash() throws {
    #expect(try SafetyGuard.validatedPath("~/Library/Application Support/AhnLab", home: home)
            == "/Users/tester/Library/Application Support/AhnLab")
    #expect(try SafetyGuard.validatedPath("/Applications/IPinside.app/", home: home) == "/Applications/IPinside.app")
}
@Test func rejectsNPKIAndEverythingInside() {
    for p in ["~/Library/Preferences/NPKI", "~/Library/Preferences/NPKI/yessign", "/Users/tester/Library/Preferences/npki"] {
        #expect(throws: SafetyViolation.protectedData) { try SafetyGuard.validatedPath(p, home: home) }
    }
}
@Test func rejectsAncestorsOfProtectedData() {
    for p in ["~/Library/Preferences", "~/Library", "~", "/Users", "/"] {
        #expect(throws: (any Error).self) { try SafetyGuard.validatedPath(p, home: home) }
    }
}
@Test func rejectsForbiddenExactLocationsCaseInsensitively() {
    for p in ["/Applications", "/applications/", "/Library", "/Library/LaunchDaemons", "/Library/LaunchAgents",
              "/Library/Application Support", "/Library/Internet Plug-Ins", "/System", "/tmp", "/private/tmp",
              "/usr", "~/Library/Application Support", "~/Library/LaunchAgents"] {
        #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath(p, home: home) }
    }
}
@Test func rejectsSystemAndKeychainTrees() {
    #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath("/System/Library/Foo", home: home) }
    #expect(throws: SafetyViolation.forbiddenLocation) { try SafetyGuard.validatedPath("/Library/Keychains/System.keychain", home: home) }
}
@Test func rejectsRelativeGlobAndDotComponents() {
    #expect(throws: SafetyViolation.notAbsolute) { try SafetyGuard.validatedPath("Applications/AhnLab", home: home) }
    #expect(throws: SafetyViolation.containsGlob) { try SafetyGuard.validatedPath("/Applications/*", home: home) }
    #expect(throws: SafetyViolation.containsParentReference) { try SafetyGuard.validatedPath("/Applications/AhnLab/../..", home: home) }
    #expect(throws: SafetyViolation.containsParentReference) { try SafetyGuard.validatedPath("/Applications/./AhnLab", home: home) }
}
@Test func allowsCatalogStylePaths() throws {
    for p in ["/Applications/AhnLab", "/Library/LaunchDaemons/com.ahnlab.astxd.plist",
              "/Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin", "/tmp/astxd"] {
        #expect(try SafetyGuard.validatedPath(p, home: home) == p)
    }
}
```

- [ ] **Step 4: `swift test` 실행 → 컴파일 실패(SafetyGuard 없음) 확인**

- [ ] **Step 5: `SafetyGuard.validatedPath` 구현**

  아래 순서로 검사한다. 비교는 모두 소문자로 한다(APFS는 기본적으로 대소문자를 구분하지 않는다). 반환값은 대소문자를 바꾸지 않은 경로다(확장하고 끝의 `/`만 제거).
  1. `~` 또는 `~/`로 시작하면 home으로 확장한다.
  2. `/`로 시작하지 않으면 `notAbsolute`.
  3. `*`, `?`, `[`, `]`가 있으면 `containsGlob`.
  4. 경로 구성 요소에 `.`이나 `..`이 있으면 `containsParentReference`.
  5. 끝의 `/`를 제거한다. 단 `/` 자체는 남긴다.
  6. 보호 데이터는 `home + "/Library/Preferences/NPKI"`다. 경로가 이것과 같거나, 이것의 하위이면 `protectedData`. 경로가 이것의 상위(보호 경로가 `path + "/"`로 시작)이면 `forbiddenLocation`이다. 단 위 테스트처럼 `/`나 `~` 같은 상위 경로는 어느 오류든 상관없다.
  7. 경로가 아래 목록과 정확히 같으면 `forbiddenLocation`.
     - 시스템: `/`, `/Applications`, `/Library`, `/Library/LaunchDaemons`, `/Library/LaunchAgents`, `/Library/Application Support`, `/Library/Internet Plug-Ins`, `/Library/Keychains`, `/System`, `/Users`, `/usr`, `/bin`, `/sbin`, `/etc`, `/var`, `/tmp`, `/private`, `/private/tmp`, `/private/var`, `/opt`
     - 사용자: home, `home/Library`, `home/Library/Application Support`, `home/Library/LaunchAgents`, `home/Library/Preferences`, `home/Library/Keychains`
  8. 경로가 `/System/`, `/Library/Keychains/`, `home/Library/Keychains/` 중 하나로 시작하면 `forbiddenLocation`.

- [ ] **Step 6: `swift test` 실행 → 전부 PASS. `swift build`도 성공 확인**

- [ ] **Step 7: Commit**

```bash
git add Package.swift Sources Tests
git commit -m "feat: 패키지 뼈대, 모델, 삭제 경로 검증(SafetyGuard) 추가" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>"
```

---

### Task 3: 내장 제거 목록

**Files:**
- Create: `Sources/GuraCleanerCore/Catalog.swift`
- Test: `Tests/GuraCleanerCoreTests/CatalogTests.swift`

**Interfaces:**
- Consumes: `SecurityProgram`, `LaunchdService`, `CertificateMatcher`, `DistinguishedName`, `SafetyGuard` (Task 2)
- Produces: `public enum Catalog { public static let programs: [SecurityProgram] }`

- [ ] **Step 1: 실패하는 테스트 작성**

```swift
@Test func catalogHasFourProgramsWithUniqueIDs() {
    #expect(Catalog.programs.map(\.id) == ["ahnlab-astx", "initech-crosswebex", "interezen-ipinside", "softforum-anysign"])
}
@Test func everyCatalogPathPassesSafetyGuard() throws {
    for p in Catalog.programs { for path in p.paths { _ = try SafetyGuard.validatedPath(path, home: "/Users/tester") } }
}
@Test func everyValueHasSafeFormat() {
    let label = #/^[A-Za-z0-9._-]+$/#, sha1 = #/^[0-9A-F]{40}$/#   // Swift 5 모드에서는 #/…/# 형식을 쓴다
    for p in Catalog.programs {
        for s in p.launchdServices { #expect(s.label.wholeMatch(of: label) != nil) }
        for case .sha1(let h) in p.certificates { #expect(h.wholeMatch(of: sha1) != nil) }
        for id in p.receiptIDs { #expect(id.wholeMatch(of: label) != nil) }
        for path in p.processPaths { #expect(path.hasPrefix("/")) }
        #expect(!(p.launchdServices.isEmpty && p.paths.isEmpty && p.certificates.isEmpty))
    }
}
@Test func astxUsesLabelsFromPlistNotFileNames() {
    let astx = Catalog.programs[0]
    #expect(astx.launchdServices.map(\.label) == ["com.astx.firewall.Daemon", "com.astx.firewall.Agent", "com.ahnlab.astx.astxUpdate"])
}
```

- [ ] **Step 2: `swift test` → 실패 확인**

- [ ] **Step 3: `Catalog.swift` 작성 — 아래 데이터를 정확히 사용한다(설계 5.5와 조사 결과)**

| id<br>이름<br>회사<br>한 줄 설명 | launchdServices (label, domain, plistPath) | processPaths | paths | certificates |
|---|---|---|---|---|
| `ahnlab-astx`<br>AhnLab Safe Transaction<br>안랩<br>키보드·화면 해킹 방지, 개인 방화벽 | (`com.astx.firewall.Daemon`, system, `/Library/LaunchDaemons/com.ahnlab.astxd.plist`), (`com.astx.firewall.Agent`, user, `/Library/LaunchAgents/com.ahnlab.astxagent.plist`), (`com.ahnlab.astx.astxUpdate`, system, nil) | `/Applications/AhnLab/ASTx/astxd`, `/Applications/AhnLab/ASTx/astxAgent.app/Contents/MacOS/astxAgent` | `/Applications/AhnLab`, `/Library/LaunchDaemons/com.ahnlab.astxd.plist`, `/Library/LaunchAgents/com.ahnlab.astxagent.plist`, `/Library/Application Support/ahnlab`, `~/Library/Application Support/AhnLab` | `.selfSignedSubject(DistinguishedName(cn: "ASTxLocalCA", o: "AhnLab ASTx"))` |
| `initech-crosswebex`<br>INISAFE CrossWeb EX<br>이니텍<br>공동인증서 로그인·전자서명 | (`com.initech.INISAFECrossWebEXSvc`, user, `/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist`) ※추정 Label | `/Applications/CrossWebEX/INISAFECrossWebEXSvc.app/Contents/MacOS/INISAFECrossWebEXSvc` ※추정 | `/Applications/CrossWebEX`, `/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist`, `/Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin`, `/Library/Internet Plug-Ins/npinilinecrosswebex.plugin` | `.sha1("D7E9ECDCDD8092E44009BB94639BACAF59BB2F45")` |
| `interezen-ipinside`<br>IPinside<br>인터리젠<br>접속 단말 정보 수집(부정 거래 방지) | (`com.interezen.nwsdaemon`, system, `/Library/LaunchDaemons/com.interezen.nwsdaemon.plist`) | `/Applications/IPinside.app/Contents/MacOS/NWSDaemon`, `/Applications/IPinside.app/Contents/MacOS/IPinside` | `/Applications/IPinside.app`, `/Library/LaunchDaemons/com.interezen.nwsdaemon.plist` | `.selfSignedSubject(DistinguishedName(cn: "INTEREZEN CA", o: "INTEREZEN", ou: "INTEREZEN", l: "SEOUL", st: "SEOUL", c: "KR", email: "HJKIM@INTEREZEN.CO.KR"))` |
| `softforum-anysign`<br>SoftForum (AnySign)<br>한컴위드(구 소프트포럼)<br>전자서명·키보드 보안 | 없음 | 없음 | `/Applications/SoftForum` | `.sha1("6249E16CCBA1F20770CF86EFC594501240574558")`, `.sha1("057B9535B8C2D165D65051D01228CACA4E35BC36")` |

  모든 프로그램의 `receiptIDs`는 `[]`다(이 맥에 pkg 설치 기록이 없음).

- [ ] **Step 4: `swift test` → PASS**

- [ ] **Step 5: Commit** — `git add Sources/GuraCleanerCore/Catalog.swift Tests/GuraCleanerCoreTests/CatalogTests.swift`, 메시지 `feat: 1차 제거 목록 4종 추가`

---

### Task 4: 인증서 파싱과 매칭

**Files:**
- Create: `Sources/GuraCleanerCore/Certificates.swift`
- Create: `Tests/GuraCleanerCoreTests/Fixtures/test-ca.der`, `Tests/GuraCleanerCoreTests/Fixtures/test-leaf.der`
- Modify: `Package.swift` — testTarget에 `resources: [.copy("Fixtures")]` 추가
- Create: `Tests/GuraCleanerCoreTests/TestSupport.swift` — 여러 테스트 파일이 함께 쓰는 도우미
- Test: `Tests/GuraCleanerCoreTests/CertificateTests.swift`

  `TestSupport.swift`에 둘 도우미:
  - `fixture(_ name: String) -> Data`: `Bundle.module`의 `Fixtures/<name>.der`
  - `ca()`, `leaf()`: 각 픽스처를 `CertificateInfo.parse(der:keychain: .system)`한 결과
  - `info(subject:issuer:sha1:keychain: = .system, adminTrusted: = false, userTrusted: = false, notBefore: = nil) -> CertificateInfo`: der는 `Data()`
  - `caDN = DistinguishedName(cn: "GuraCleaner Test CA", o: "GuraCleaner Test", c: "KR")`, `astxDN = DistinguishedName(cn: "ASTxLocalCA", o: "AhnLab ASTx")`
  - `final class Box<T>: @unchecked Sendable { var value: T }`: 동시성 클로저에서 값을 바꿀 때 쓴다

  이후 태스크에서 새로 필요한 공용 도우미도 이 파일에 추가한다.

**Interfaces:**
- Produces:
  - `extension CertificateInfo { public static func parse(der: Data, keychain: KeychainLocation, adminTrusted: Bool = false, userTrusted: Bool = false) throws -> CertificateInfo }`
  - `public enum CertificateError: Error, Equatable { case invalidDER }`
  - `public enum CertificateMatching { public static func matches(_ cert: CertificateInfo, _ matcher: CertificateMatcher) -> Bool; public static func findMatches(in certs: [CertificateInfo], matchers: [CertificateMatcher]) -> [CertificateInfo] }`

- [ ] **Step 1: 테스트용 인증서 만들기 (개인 키는 커밋하지 않는다)**

```bash
W=$(mktemp -d); F=Tests/GuraCleanerCoreTests/Fixtures; mkdir -p $F
openssl req -x509 -newkey rsa:2048 -nodes -keyout $W/ca.key -out $W/ca.pem -days 3650 -subj "/C=KR/O=GuraCleaner Test/CN=GuraCleaner Test CA"
openssl req -newkey rsa:2048 -nodes -keyout $W/leaf.key -out $W/leaf.csr -subj "/CN=localhost"
openssl x509 -req -in $W/leaf.csr -CA $W/ca.pem -CAkey $W/ca.key -CAcreateserial -out $W/leaf.pem -days 3650
openssl x509 -in $W/ca.pem -outform der -out $F/test-ca.der
openssl x509 -in $W/leaf.pem -outform der -out $F/test-leaf.der
openssl x509 -inform der -in $F/test-ca.der -noout -fingerprint -sha1
```

  마지막 줄이 출력한 지문에서 콜론을 빼고, 테스트의 `testCASHA1` 상수에 붙여 넣는다.

- [ ] **Step 2: 실패하는 테스트 작성**

```swift
let testCASHA1 = "<Step 1 출력>"

@Test func parsesSelfSignedCA() throws {
    let ca = try CertificateInfo.parse(der: fixture("test-ca"), keychain: .system)
    #expect(ca.subject == caDN); #expect(ca.issuer == caDN); #expect(ca.isSelfSigned)
    #expect(ca.sha1 == testCASHA1); #expect(ca.subject.commonName == "GuraCleaner Test CA"); #expect(ca.notBefore != nil)
}
@Test func parsesLeafIssuedByCA() throws {
    let leaf = try CertificateInfo.parse(der: fixture("test-leaf"), keychain: .system)
    #expect(leaf.subject == DistinguishedName(cn: "localhost")); #expect(leaf.issuer == caDN); #expect(!leaf.isSelfSigned)
}
@Test func invalidDERThrows() { #expect(throws: CertificateError.invalidDER) { try CertificateInfo.parse(der: Data([1, 2, 3]), keychain: .system) } }
@Test func sha1MatcherMatchesOnlyThatHash() {
    #expect(CertificateMatching.matches(info(subject: caDN, issuer: caDN, sha1: "AA"), .sha1("AA")))
    #expect(!CertificateMatching.matches(info(subject: caDN, issuer: caDN, sha1: "BB"), .sha1("AA")))
}
@Test func selfSignedSubjectRequiresFullDNAndSelfSigned() {
    let ca = info(subject: caDN, issuer: caDN, sha1: "AA")
    #expect(CertificateMatching.matches(ca, .selfSignedSubject(caDN)))
    #expect(!CertificateMatching.matches(ca, .selfSignedSubject(DistinguishedName(cn: "GuraCleaner Test CA"))))   // O, C 빠짐
    #expect(!CertificateMatching.matches(info(subject: caDN, issuer: DistinguishedName(cn: "Other"), sha1: "CC"), .selfSignedSubject(caDN)))
}
@Test func findMatchesAddsLeavesIssuedByMatchedCAOnly() {
    let ca = info(subject: caDN, issuer: caDN, sha1: "AA")
    let leaf = info(subject: DistinguishedName(cn: "localhost"), issuer: caDN, sha1: "BB")
    let unrelated = info(subject: DistinguishedName(cn: "localhost"), issuer: DistinguishedName(cn: "localhost"), sha1: "CC")
    #expect(Set(CertificateMatching.findMatches(in: [ca, leaf, unrelated], matchers: [.selfSignedSubject(caDN)])) == [ca, leaf])
}
```

- [ ] **Step 3: `swift test` → 실패 확인**

- [ ] **Step 4: 구현**
  - **parse:** 다음 API를 쓴다.
    - `SecCertificateCreateWithData`로 인증서를 만든다. nil이면 `invalidDER`.
    - `SecCertificateCopyValues(cert, [kSecOIDX509V1SubjectName, kSecOIDX509V1IssuerName, kSecOIDX509V1ValidityNotBefore] as CFArray, nil)`로 값을 읽는다.
    - subject와 issuer는 `kSecPropertyKeyValue` 배열의 각 항목에서 `kSecPropertyKeyLabel`(OID 문자열)과 `kSecPropertyKeyValue`(문자열)를 꺼내 `DNAttribute`로 만든다.
    - notBefore는 `CFAbsoluteTime` 숫자다.
    - sha1은 `Insecure.SHA1.hash(data: der)`의 대문자 16진수다.
  - **findMatches:**
    1. 먼저 matcher 중 하나에 맞는 CA 인증서를 고른다.
    2. 그다음 `!isSelfSigned`이고 issuer가 고른 CA 중 하나의 subject와 같은 인증서를 추가한다.
    3. 중복은 제거하고 입력 순서를 유지한다.

- [ ] **Step 5: `swift test` → PASS**

- [ ] **Step 6: Commit** — Fixtures, Package.swift, Certificates.swift, 테스트. 메시지 `feat: 인증서 파싱·매칭 추가`

---

### Task 5: Scanner

**Files:**
- Create: `Sources/GuraCleanerCore/Scanner.swift`
- Test: `Tests/GuraCleanerCoreTests/ScannerTests.swift`

**Interfaces:**
- Consumes: `Catalog.programs`, `SafetyGuard`, `CertificateMatching.findMatches`
- Produces:

```swift
public protocol FileSystemProbe: Sendable { func itemExists(atPath path: String) -> Bool }   // lstat 기준: 깨진 링크도 true
public struct LocalFileSystem: FileSystemProbe { public init(root: String = "/") }        // "/x" → root + "/x"
public protocol ProcessLister: Sendable { func runningProcesses() -> [RunningProcess] }
public protocol LaunchdProbe: Sendable { func isLoaded(_ service: LaunchdService) -> Bool }
public protocol CertificateSource: Sendable { func certificates() -> [CertificateInfo] }
public protocol ReceiptSource: Sendable { func installedReceiptIDs() -> Set<String> }
public struct Scanner: Sendable {
    public init(home: String, fileSystem: any FileSystemProbe, processes: any ProcessLister,
                launchd: any LaunchdProbe, certificates: any CertificateSource, receipts: any ReceiptSource)
    public func scan(_ programs: [SecurityProgram]) -> [ScanResult]
}
```

- [ ] **Step 1: 실패하는 테스트 작성**

  공통 준비는 이렇다. 테스트들은 `struct ScannerTests`의 메서드로 두고, `init()`에서 새 임시 루트를 만든다.
  - 가짜 루트: 임시 폴더를 만든다. `LocalFileSystem(root: tmp)`에 home은 `/Users/tester`다.
  - `scanner(processes:launchd:certs:)`: 인자를 주지 않으면 빈 가짜 프로브로 Scanner를 만든다.
  - 가짜 프로브: `FakeProcesses([RunningProcess])`, `FakeLaunchd(loaded: Set<String>)`, `FakeCerts([CertificateInfo])`, `FakeReceipts(Set<String>)`.
  - `make(_ relPath:)`는 루트 아래에 폴더를 만드는 도우미다.

```swift
@Test func emptySystemFindsNothing() { #expect(scanner().scan(Catalog.programs).isEmpty) }
@Test func findsProgramFromPathOnly() {        // Review Focus 2
    make("/Applications/AhnLab")
    let r = scanner().scan(Catalog.programs)
    #expect(r.map(\.program.id) == ["ahnlab-astx"]); #expect(r[0].items == [.path("/Applications/AhnLab")])
}
@Test func brokenSymlinkIsFound() throws {      // Review Focus 1
    make("/Library/LaunchAgents")
    try FileManager.default.createSymbolicLink(atPath: root + "/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist",
                                               withDestinationPath: "/nonexistent/x.plist")
    let items = scanner().scan(Catalog.programs).first { $0.program.id == "initech-crosswebex" }!.items
    #expect(items.contains(.path("/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist")))
    #expect(items.contains { if case .launchdService(let s) = $0 { s.label == "com.initech.INISAFECrossWebEXSvc" } else { false } })
}
@Test func tildePathsUseHome() {
    make("/Users/tester/Library/Application Support/AhnLab")
    #expect(scanner().scan(Catalog.programs)[0].items == [.path("/Users/tester/Library/Application Support/AhnLab")])
}
@Test func loadedServiceWithoutPlistIsFound() {
    let r = scanner(launchd: FakeLaunchd(loaded: ["com.ahnlab.astx.astxUpdate"])).scan(Catalog.programs)
    #expect(r[0].items == [.launchdService(LaunchdService(label: "com.ahnlab.astx.astxUpdate", domain: .system, plistPath: nil))])
}
@Test func processMatchesExactExecutablePathOnly() {
    let procs = [RunningProcess(pid: 10, executablePath: "/Applications/AhnLab/ASTx/astxd"),
                 RunningProcess(pid: 11, executablePath: "/Applications/AhnLab/ASTx/astxd-other"),
                 RunningProcess(pid: 12, executablePath: "/tmp/astxd")]
    #expect(scanner(processes: FakeProcesses(procs)).scan(Catalog.programs)[0].items == [.process(procs[0])])
}
@Test func certificateOnlyProgramListed() {     // Review Focus 2
    let c = info(subject: DistinguishedName(cn: "Softforum Application Root Authority"), issuer: DistinguishedName(cn: "Softforum Application Root Authority"),
                 sha1: "6249E16CCBA1F20770CF86EFC594501240574558")
    let r = scanner(certs: FakeCerts([c])).scan(Catalog.programs)
    #expect(r.map(\.program.id) == ["softforum-anysign"]); #expect(r[0].items == [.certificate(c)])
}
@Test func protectedPathInCatalogIsNeverReported() {
    make("/Users/tester/Library/Preferences/NPKI")
    let evil = SecurityProgram(id: "evil", name: "e", vendor: "e", summary: "e", launchdServices: [], processPaths: [],
                               paths: ["~/Library/Preferences/NPKI"], certificates: [], receiptIDs: [])
    #expect(scanner().scan([evil]).isEmpty)
}
```

- [ ] **Step 2: `swift test` → 실패 확인**

- [ ] **Step 3: 구현**
  - **`LocalFileSystem.itemExists`:** `FileManager.default.attributesOfItem(atPath:)`가 throw하지 않으면 true다. 이 함수는 마지막 링크를 따라가지 않는다. `fileExists`는 링크를 따라가므로 쓰지 않는다.
  - **`scan`:** `certificates()`와 `runningProcesses()`는 scan 한 번에 한 번만 호출한다. 항목 순서는 서비스 → 프로세스 → 경로 → 인증서 → 설치 기록이다.
    - 서비스: plistPath(`~` 확장)가 있거나 `isLoaded`이면 찾은 것으로 본다.
    - 경로: `SafetyGuard`를 통과하고 존재하는 것만 넣는다. 위반하면 건너뛴다.
  - 항목이 하나 이상인 프로그램만 반환하고, 목록 순서를 유지한다.

- [ ] **Step 4: `swift test` → PASS**

- [ ] **Step 5: Commit** — 메시지 `feat: Scanner와 프로브 프로토콜 추가`

---

### Task 6: 실제 시스템 연결부

**Files:**
- Create: `Sources/GuraCleanerCore/SystemProbes.swift`
- Test: `Tests/GuraCleanerCoreTests/SystemProbeTests.swift`

**Interfaces:**
- Consumes: Task 5 프로토콜, `CertificateInfo.parse`
- Produces:

```swift
public enum CommandRunner {
    public static func run(_ executable: String, _ arguments: [String]) -> (status: Int32, stdout: String, stderr: String)
}
public struct LibprocProcessLister: ProcessLister { public init() }                  // proc_listallpids + proc_pidpath
public struct LaunchctlProbe: LaunchdProbe { public init(uid: uid_t) }              // launchctl print system/<l> | gui/<uid>/<l>, status 0
public struct SecurityCLICertificateSource: CertificateSource { public init(home: String) }
public struct PkgutilReceiptSource: ReceiptSource { public init() }                 // pkgutil --pkgs
public enum SecurityOutputParser {
    public static func pemBlocks(_ text: String) -> [Data]                          // 각 CERTIFICATE 블록의 DER
    public static func trustedSHA1s(exportedPlist: Data) -> Set<String>             // trustList 키, 대문자
}
```

- [ ] **Step 1: 실패하는 테스트 작성**

  `TestSupport.swift`에 `pem(_ der: Data) -> String` 도우미를 추가한다: base64를 64자마다 줄바꿈하고 `-----BEGIN CERTIFICATE-----`/`-----END CERTIFICATE-----` 줄로 감싼다. 각 줄은 `\n`으로 끝난다.

```swift
@Test func pemBlocksIgnoresHashLines() throws {
    let text = "SHA-256 hash: 00\nSHA-1 hash: 11\n" + pem(fixture("test-ca")) + "SHA-1 hash: 22\n" + pem(fixture("test-leaf"))
    #expect(SecurityOutputParser.pemBlocks(text) == [fixture("test-ca"), fixture("test-leaf")])
}
@Test func trustedSHA1sReadsTrustListKeysUppercased() throws {
    let plist = try PropertyListSerialization.data(fromPropertyList: ["trustList": ["86f6117f7fb9db79b7e05530b3a9eee70b872d93": [String: Any]()], "trustVersion": 1], format: .xml, options: 0)
    #expect(SecurityOutputParser.trustedSHA1s(exportedPlist: plist) == ["86F6117F7FB9DB79B7E05530B3A9EEE70B872D93"])
}
@Test func trustedSHA1sEmptyOnGarbage() { #expect(SecurityOutputParser.trustedSHA1s(exportedPlist: Data("x".utf8)).isEmpty) }
@Test func libprocListsOwnProcess() {
    #expect(LibprocProcessLister().runningProcesses().contains { $0.pid == getpid() && !$0.executablePath.isEmpty })
}
@Test func launchctlProbeFalseForUnknownLabel() {
    #expect(!LaunchctlProbe(uid: getuid()).isLoaded(LaunchdService(label: "io.github.hongnamkim.guracleaner.nonexistent", domain: .system, plistPath: nil)))
}
```

- [ ] **Step 2: `swift test` → 실패 확인**

- [ ] **Step 3: 구현**
  - **`CommandRunner`:** `Process`로 실행하고, stdout과 stderr를 끝까지 읽는다. 파이프가 막히지 않도록 `readDataToEndOfFile`을 `waitUntilExit`보다 먼저 호출한다.
  - **`SecurityCLICertificateSource.certificates()`:**
    1. `security find-certificate -a -p /Library/Keychains/System.keychain`의 결과를 `.system`으로 읽는다.
    2. `security find-certificate -a -p <home>/Library/Keychains/login.keychain-db`의 결과를 `.login(path:)`으로 읽는다.
    3. 신뢰 설정을 읽는다. `security trust-settings-export -d <tmp>/admin.plist`와 `security trust-settings-export <tmp>/user.plist`를 실행한다. 실패하면 빈 집합으로 본다. 여기서 `adminTrusted`와 `userTrusted`를 정한다.
    4. 임시 파일은 지운다. 파싱에 실패한 블록은 건너뛴다.

- [ ] **Step 4: `swift test` → PASS**

- [ ] **Step 5: Commit** — 메시지 `feat: 실제 시스템 프로브(libproc, launchctl, security, pkgutil) 추가`

---

### Task 7: 제거 계획과 스크립트 생성

**Files:**
- Create: `Sources/GuraCleanerCore/RemovalPlan.swift`, `Sources/GuraCleanerCore/ScriptBuilder.swift`
- Test: `Tests/GuraCleanerCoreTests/ScriptBuilderTests.swift`

**Interfaces:**
- Consumes: `ScanResult`, `FoundItem`, `SafetyGuard`, `CertificateInfo`, `CommandRunner`(테스트에서 스크립트 실행)
- Produces:

```swift
public enum StepRunner: Sendable, Hashable { case trustSettings, rootScript, userScript }   // 실행 순서도 이 순서다
public enum RemovalStep: Sendable, Hashable {
    case bootout(target: String)                       // "system/<label>" | "gui/<uid>/<label>"
    case killProcess(pid: Int32, executablePath: String)
    case deletePath(String)
    case removeTrust(der: Data, admin: Bool)          // 스크립트가 아니라 앱 프로세스에서 Security API로 실행(Task 8)
    case deleteCertificate(sha1: String, keychainPath: String)
    case forgetReceipt(String)
    public var runner: StepRunner     // removeTrust → .trustSettings, deleteCertificate(keychainPath != System) → .userScript, 나머지 .rootScript
}
public struct PlannedStep: Sendable, Hashable { public let index: Int; public let programID: String; public let item: FoundItem; public let step: RemovalStep }
public struct RemovalPlanner: Sendable {
    public init(home: String, uid: uid_t,
                resolveSymlinks: @escaping @Sendable (String) -> String = { URL(fileURLWithPath: $0).resolvingSymlinksInPath().path })
    public func plan(_ results: [ScanResult]) throws -> [PlannedStep]
}
public enum ScriptBuilder {
    public static func shellQuote(_ value: String) -> String
    public static func script(for steps: [PlannedStep]) throws -> String
}
public enum ScriptBuildError: Error, Equatable { case invalidValue(String) }
public enum StepOutcome: Sendable, Hashable { case succeeded, failed(String) }
public enum ResultParser { public static func parse(_ output: String, expected: [Int]) -> [Int: StepOutcome] }
```

- [ ] **Step 1: 실패하는 테스트 작성**

  이 파일의 도우미는 세 가지다.
  - `planned(_ index: Int, _ step: RemovalStep) -> PlannedStep`: programID `"t"`, item `.path("/x")`
  - `runAsUser(_ script: String) throws -> String`: 스크립트를 임시 파일로 쓰고 `CommandRunner.run("/bin/sh", [file])`의 stdout을 반환한다
  - `tempDir() -> String`: `FileManager.default.temporaryDirectory` 아래에 새 폴더를 만든다

```swift
@Test func shellQuoteEscapesSingleQuotes() {
    #expect(ScriptBuilder.shellQuote("a'b") == "'a'\\''b'")
    #expect(ScriptBuilder.shellQuote("/Library/Application Support/x") == "'/Library/Application Support/x'")
}
@Test func plannerOrdersStepsPerProgram() throws {
    let cert = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "A", count: 40), adminTrusted: true)
    let r = ScanResult(program: Catalog.programs[0], items: [
        .launchdService(.init(label: "com.astx.firewall.Daemon", domain: .system, plistPath: nil)),
        .launchdService(.init(label: "com.astx.firewall.Agent", domain: .user, plistPath: nil)),
        .process(.init(pid: 87240, executablePath: "/Applications/AhnLab/ASTx/astxd")),
        .path("/Applications/AhnLab"), .certificate(cert)])
    let steps = try RemovalPlanner(home: "/Users/tester", uid: 501, resolveSymlinks: { $0 }).plan([r])
    #expect(steps.map(\.step) == [.bootout(target: "system/com.astx.firewall.Daemon"), .bootout(target: "gui/501/com.astx.firewall.Agent"),
        .killProcess(pid: 87240, executablePath: "/Applications/AhnLab/ASTx/astxd"), .deletePath("/Applications/AhnLab"),
        .removeTrust(der: cert.der, admin: true), .deleteCertificate(sha1: cert.sha1, keychainPath: "/Library/Keychains/System.keychain")])
    #expect(steps.map(\.index) == Array(0...5))
}
@Test func plannerRejectsPathWhoseParentResolvesIntoNPKI() {
    let planner = RemovalPlanner(home: "/Users/tester", uid: 501,
                                 resolveSymlinks: { $0 == "/Applications/Evil" ? "/Users/tester/Library/Preferences/NPKI" : $0 })
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Applications/Evil/yessign")])
    #expect(throws: SafetyViolation.protectedData) { try planner.plan([r]) }
}
@Test func runnerSplit() {
    #expect(RemovalStep.removeTrust(der: Data(), admin: true).runner == .trustSettings)
    #expect(RemovalStep.removeTrust(der: Data(), admin: false).runner == .trustSettings)
    #expect(RemovalStep.deleteCertificate(sha1: "A", keychainPath: "/Users/t/Library/Keychains/login.keychain-db").runner == .userScript)
    #expect(RemovalStep.deleteCertificate(sha1: "A", keychainPath: "/Library/Keychains/System.keychain").runner == .rootScript)
    #expect(RemovalStep.deletePath("/Applications/AhnLab").runner == .rootScript)
}
@Test func scriptHasHeaderQuotedStepsAndExit() throws {
    let s = try ScriptBuilder.script(for: [planned(0, .deletePath("/Library/Application Support/ahnlab"))])
    #expect(s.hasPrefix("#!/bin/sh\nset -u\n")); #expect(s.hasSuffix("exit 0\n"))
    #expect(s.contains("step 0 /bin/rm -rf -- '/Library/Application Support/ahnlab'\n"))
}
@Test func scriptHasNoTilde() throws {          // Review Focus 3
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Users/tester/Library/Application Support/AhnLab")])
    let steps = try RemovalPlanner(home: "/Users/tester", uid: 501, resolveSymlinks: { $0 }).plan([r])
    #expect(!(try ScriptBuilder.script(for: steps)).contains("~"))
}
@Test func scriptRejectsInvalidValues() {
    #expect(throws: ScriptBuildError.self) { try ScriptBuilder.script(for: [planned(0, .deleteCertificate(sha1: "ABC; rm -rf /", keychainPath: "/Library/Keychains/System.keychain"))]) }
    #expect(throws: ScriptBuildError.self) { try ScriptBuilder.script(for: [planned(0, .bootout(target: "system/a b"))]) }
    #expect(throws: SafetyViolation.self) { try ScriptBuilder.script(for: [planned(0, .deletePath("/"))]) }
    #expect(throws: ScriptBuildError.self) { try ScriptBuilder.script(for: [planned(0, .removeTrust(der: Data(), admin: true))]) }   // 스크립트 단계가 아님
}
@Test func scriptExecutesAgainstTempFiles() throws {   // Review Focus 1, 3
    let dir = tempDir()                                // 실제 /private/var/folders/... 아래
    let odd = dir + "/it's $HOME `x` 공백.txt", link = dir + "/broken.plist", keep = dir + "/keep.txt"
    FileManager.default.createFile(atPath: odd, contents: Data()); FileManager.default.createFile(atPath: keep, contents: Data())
    try FileManager.default.createSymbolicLink(atPath: link, withDestinationPath: "/nonexistent")
    let r = ScanResult(program: Catalog.programs[0], items: [.path(odd), .path(link)])
    let steps = try RemovalPlanner(home: "/Users/tester", uid: getuid()).plan([r])
    let out = try runAsUser(try ScriptBuilder.script(for: steps))
    #expect(ResultParser.parse(out, expected: [0, 1]) == [0: .succeeded, 1: .succeeded])
    #expect(!FileManager.default.fileExists(atPath: odd)); #expect((try? FileManager.default.attributesOfItem(atPath: link)) == nil)
    #expect(FileManager.default.fileExists(atPath: keep))
}
@Test func killexactOnlyKillsMatchingExecutable() throws {
    let p = Process(); p.executableURL = URL(fileURLWithPath: "/bin/sleep"); p.arguments = ["30"]; try p.run()
    _ = try runAsUser(try ScriptBuilder.script(for: [planned(0, .killProcess(pid: p.processIdentifier, executablePath: "/bin/not-sleep"))]))
    #expect(p.isRunning)
    _ = try runAsUser(try ScriptBuilder.script(for: [planned(0, .killProcess(pid: p.processIdentifier, executablePath: "/bin/sleep"))]))
    p.waitUntilExit(); #expect(!p.isRunning)
}
@Test func bootoutOfMissingServiceCountsAsSuccess() throws {
    let out = try runAsUser(try ScriptBuilder.script(for: [planned(0, .bootout(target: "gui/\(getuid())/io.github.hongnamkim.guracleaner.nonexistent"))]))
    #expect(ResultParser.parse(out, expected: [0]) == [0: .succeeded])
}
@Test func parseResults() {
    #expect(ResultParser.parse("RESULT\t0\tok\nnoise\nRESULT\t2\tfail\tPermission denied\n", expected: [0, 1, 2])
            == [0: .succeeded, 1: .failed("실행되지 않음"), 2: .failed("Permission denied")])
}
```

- [ ] **Step 2: `swift test` → 실패 확인**

- [ ] **Step 3: `RemovalPlanner.plan` 구현**

  결과 순서대로 프로그램마다 단계를 만든다. index는 전체에 걸쳐 0부터 매긴다.
  - **서비스:** bootout. system이면 `system/<label>`, user이면 `gui/<uid>/<label>`.
  - **프로세스:** killProcess.
  - **경로:** deletePath. 두 가지를 검증한다. 하나는 `SafetyGuard.validatedPath(path)`, 다른 하나는 `resolveSymlinks(부모 폴더) + "/" + 마지막 이름`이다. 둘 중 하나라도 위반하면 그대로 throw한다.
  - **인증서:**
    1. `adminTrusted`이면 `removeTrust(admin: true)`
    2. `userTrusted`이면 `removeTrust(admin: false)`
    3. 마지막으로 `deleteCertificate(sha1, keychain.path)`
  - **설치 기록:** forgetReceipt.

- [ ] **Step 4: `ScriptBuilder.script` 구현 — 머리말은 아래 그대로 쓴다**

```sh
#!/bin/sh
set -u
step() { idx=$1; shift; if out=$("$@" 2>&1); then printf 'RESULT\t%s\tok\n' "$idx"; else printf 'RESULT\t%s\tfail\t%s\n' "$idx" "$(printf '%s' "$out" | /usr/bin/tr '\t\n' '  ')"; fi; }
killexact() { /usr/sbin/lsof -a -p "$1" -d txt -Fn 2>/dev/null | /usr/bin/grep -qxF "n$2" || return 0; /bin/kill -TERM "$1" 2>/dev/null; /bin/sleep 1; /bin/kill -0 "$1" 2>/dev/null && /bin/kill -KILL "$1" 2>/dev/null; return 0; }
bootout() { out=$(/bin/launchctl bootout "$1" 2>&1) && return 0; case "$out" in *"No such process"*|*"Could not find"*|*"not find specified service"*) return 0;; esac; printf '%s' "$out"; return 1; }
```

  단계 줄은 아래 형식이다. 값은 모두 `shellQuote`를 거친다. 스크립트 마지막 줄은 `exit 0`이다.

| 단계 | 줄 | 사전 검증 (실패 시 `invalidValue`) |
|---|---|---|
| bootout | `step N bootout <t>` | `^(system\|gui/[0-9]+)/[A-Za-z0-9._-]+$` |
| killProcess | `step N killexact <pid> <exe>` | pid > 1, exe가 `/`로 시작 |
| deletePath | `step N /bin/rm -rf -- <p>` | `SafetyGuard.validatedPath(p, home: "/nonexistent-home")`를 다시 통과해야 함(SafetyViolation을 그대로 throw) |
| removeTrust | (스크립트에 넣지 않는다) | 항상 `invalidValue`. Task 8에서 Security API로 실행한다 |
| deleteCertificate | `step N /usr/bin/security delete-certificate -Z <sha1> <kc>` | sha1 `^[0-9A-F]{40}$`, kc가 `/`로 시작 |
| forgetReceipt | `step N /usr/sbin/pkgutil --forget <id>` | `^[A-Za-z0-9._-]+$` |

  위험 실험(`docs/notes/2026-12-06-risk-spike.md`)에서 본 메시지는 `Boot-out failed: 3: No such process`로, 위 패턴과 일치한다.

  **`ResultParser`:** `RESULT\t<n>\tok` 또는 `RESULT\t<n>\tfail\t<msg>` 줄만 읽는다. expected 중 출력에 없는 번호는 `.failed("실행되지 않음")`으로 채운다.

- [ ] **Step 5: `swift test` → PASS**

- [ ] **Step 6: Commit** — 메시지 `feat: 제거 계획·스크립트 생성·결과 파싱 추가`

---

### Task 8: 실행기와 RemovalService

**Files:**
- Create: `Sources/GuraCleanerCore/Runners.swift`, `Sources/GuraCleanerCore/RemovalService.swift`
- Test: `Tests/GuraCleanerCoreTests/RemovalServiceTests.swift`

**Interfaces:**
- Consumes: `RemovalPlanner`, `RemovalStep.runner`, `ScriptBuilder`, `ResultParser`, `ScanResult`
- Produces:

```swift
public protocol ScriptRunner: Sendable { func run(script: String) async throws -> String }
public enum ScriptRunnerError: Error, Equatable { case cancelled, failed(String) }
public struct UserShellRunner: ScriptRunner { public init() }
public struct AdminAppleScriptRunner: ScriptRunner {
    public init()
    static func error(status: Int32, stderr: String) -> ScriptRunnerError   // stderr에 "(-128)" → .cancelled, 그 외 .failed(stderr)
}
public protocol TrustSettingsEditor: Sendable { func removeTrust(der: Data, admin: Bool) throws }   // TrustEditError를 던진다
public enum TrustEditError: Error, Equatable { case cancelled, failed(String) }
public struct SecurityTrustSettingsEditor: TrustSettingsEditor {
    public init()
    static func error(for status: OSStatus) -> TrustEditError?   // 0·errSecItemNotFound → nil, errAuthorizationCanceled(-60006) → .cancelled, 그 외 .failed(메시지)
}
public struct FailedItem: Sendable, Hashable { public let item: FoundItem; public let reason: String }
public struct ProgramReport: Sendable, Hashable, Identifiable { public let program: SecurityProgram; public let removed: [FoundItem]; public let failed: [FailedItem]; public var id: String }
public struct RemovalReport: Sendable, Hashable { public let programs: [ProgramReport] }
public final class RemovalService: Sendable {
    public init(planner: RemovalPlanner, rescan: @escaping @Sendable ([SecurityProgram]) -> [ScanResult],
                trustEditor: any TrustSettingsEditor, adminRunner: any ScriptRunner, userRunner: any ScriptRunner)
    public func remove(_ selected: [ScanResult]) async throws -> RemovalReport
}
```

- [ ] **Step 1: 실패하는 테스트 작성**

  이 파일의 도우미는 다음과 같다.
  - `FakeRunner(failing: [Int: String] = [:], throwing: ScriptRunnerError? = nil)`: 받은 스크립트를 `scripts`에 기록한다(`@unchecked Sendable` 클래스). 스크립트의 `step N ` 줄에서 번호를 뽑는다. 실패 맵에 있으면 `RESULT\tN\tfail\t<msg>`, 없으면 `RESULT\tN\tok`를 돌려준다. `throwing`을 주면 그 오류를 던진다.
  - `FakeTrustEditor(throwing: TrustEditError? = nil)`: 호출마다 `admin` 값을 `calls: [Bool]`에 기록한다(`@unchecked Sendable` 클래스). `throwing`을 주면 그 오류를 던진다.
  - `service(admin:user:trust: = FakeTrustEditor(), rescan:)`: `RemovalPlanner(home: "/Users/tester", uid: 501, resolveSymlinks: { $0 })`로 RemovalService를 만든다.
  - `pathResult(_ p: String) -> ScanResult`: `Catalog.programs[0]`에 `.path(p)` 항목 하나

```swift
@Test func cancelledPasswordDeletesNothing() async {      // Review Focus 4
    let user = FakeRunner()
    let svc = service(admin: FakeRunner(throwing: .cancelled), user: user, rescan: { _ in [] })
    await #expect(throws: ScriptRunnerError.cancelled) { try await svc.remove([pathResult("/Applications/AhnLab")]) }
    #expect(user.scripts.isEmpty)
}
@Test func cancelledTrustDialogDeletesNothing() async {   // Review Focus 4
    let admin = FakeRunner(), user = FakeRunner()
    let cert = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "A", count: 40), adminTrusted: true)
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Applications/AhnLab"), .certificate(cert)])
    let svc = service(admin: admin, user: user, trust: FakeTrustEditor(throwing: .cancelled), rescan: { _ in [] })
    await #expect(throws: ScriptRunnerError.cancelled) { try await svc.remove([r]) }
    #expect(admin.scripts.isEmpty); #expect(user.scripts.isEmpty)
}
@Test func allStepsSucceedAndCleanRescanGivesRemoved() async throws {
    let cert = info(subject: caDN, issuer: caDN, sha1: String(repeating: "B", count: 40),
                    keychain: .login(path: "/Users/tester/Library/Keychains/login.keychain-db"), userTrusted: true)
    let user = FakeRunner(), trust = FakeTrustEditor()
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Applications/AhnLab"), .certificate(cert)])
    let report = try await service(admin: FakeRunner(), user: user, trust: trust, rescan: { _ in [] }).remove([r])
    #expect(report.programs[0].removed == r.items); #expect(report.programs[0].failed.isEmpty)
    #expect(trust.calls == [false]); #expect(user.scripts.count == 1); #expect(user.scripts[0].contains("delete-certificate -Z '"))
}
@Test func failedStepIsReportedWithMessage() async throws {
    let report = try await service(admin: FakeRunner(failing: [0: "Operation not permitted"]), user: FakeRunner(), rescan: { _ in [] })
        .remove([pathResult("/Applications/AhnLab")])
    #expect(report.programs[0].failed == [FailedItem(item: .path("/Applications/AhnLab"), reason: "Operation not permitted")])
    #expect(report.programs[0].removed.isEmpty)
}
@Test func stillPresentAfterRemoval() async throws {       // Review Focus 5
    let respawned = FoundItem.process(RunningProcess(pid: 999, executablePath: "/Applications/AhnLab/ASTx/astxd"))
    let r = pathResult("/Applications/AhnLab")
    let report = try await service(admin: FakeRunner(), user: FakeRunner(),
        rescan: { _ in [ScanResult(program: r.program, items: [.path("/Applications/AhnLab"), respawned])] }).remove([r])
    #expect(Set(report.programs[0].failed) == [FailedItem(item: .path("/Applications/AhnLab"), reason: "삭제 후에도 남아 있음"),
                                               FailedItem(item: respawned, reason: "삭제 후에도 남아 있음")])
    #expect(report.programs[0].removed.isEmpty)
}
@Test func failedTrustRemovalKeepsCertificate() async throws {   // 숨은 신뢰 항목이 남지 않게
    let cert = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "C", count: 40), adminTrusted: true)
    let admin = FakeRunner()
    let r = ScanResult(program: Catalog.programs[0], items: [.path("/Applications/AhnLab"), .certificate(cert)])
    let report = try await service(admin: admin, user: FakeRunner(), trust: FakeTrustEditor(throwing: .failed("거부됨")),
        rescan: { _ in [ScanResult(program: r.program, items: [.certificate(cert)])] }).remove([r])
    #expect(!admin.scripts[0].contains("delete-certificate"))
    #expect(report.programs[0].failed == [FailedItem(item: .certificate(cert), reason: "거부됨")])
    #expect(report.programs[0].removed == [.path("/Applications/AhnLab")])
}
@Test func trustEditorMapsStatus() {
    #expect(SecurityTrustSettingsEditor.error(for: errSecSuccess) == nil)
    #expect(SecurityTrustSettingsEditor.error(for: errSecItemNotFound) == nil)
    #expect(SecurityTrustSettingsEditor.error(for: OSStatus(errAuthorizationCanceled)) == .cancelled)
    guard case .failed = SecurityTrustSettingsEditor.error(for: errSecAuthFailed) else { Issue.record("expected .failed"); return }
}
@Test func adminRunnerMapsCancel() {
    #expect(AdminAppleScriptRunner.error(status: 1, stderr: "7:133: execution error: 사용자가 취소함. (-128)") == .cancelled)
    #expect(AdminAppleScriptRunner.error(status: 1, stderr: "0:94: execution error: User canceled. (-128)") == .cancelled)
    #expect(AdminAppleScriptRunner.error(status: 1, stderr: "boom") == .failed("boom"))
}
@Test func userShellRunnerReturnsStdout() async throws { #expect(try await UserShellRunner().run(script: "echo hi") == "hi\n") }
```

- [ ] **Step 2: `swift test` → 실패 확인**

- [ ] **Step 3: 구현**
  - **두 실행기 공통:** 스크립트는 `temporaryDirectory/gura-cleaner-<UUID>/run.sh`에 쓴다. 폴더 권한은 0700이고, 끝나면 폴더를 지운다.
  - **`UserShellRunner`:** `/bin/sh <file>`로 실행한다. 0이 아닌 종료 코드면 `.failed(stderr)`.
  - **`AdminAppleScriptRunner`:** Task 1과 같은 osascript 형식으로 실행하고, `without altering line endings`를 붙인다. 0이 아닌 종료 코드면 `error(status:stderr:)`. 블로킹 호출은 `Task.detached`에서 돈다. 취소 메시지는 시스템 언어로 바뀌므로 `(-128)`로만 판별한다.
  - **`SecurityTrustSettingsEditor.removeTrust`:** `SecCertificateCreateWithData`(nil이면 `.failed("인증서 형식 오류")`) → `SecTrustSettingsRemoveTrustSettings(cert, admin ? .admin : .user)` → `error(for:)`로 판정한다. `.failed`의 메시지는 `SecCopyErrorMessageString(status, nil)`, 없으면 `"OSStatus \(status)"`. macOS가 자체 확인 창을 띄우고 답할 때까지 막히는 호출이다. 단위 테스트에서 실제로 호출하지 않는다(창이 뜰 수 있음).
  - **`remove`:** (실행 순서: 신뢰 제거 → root 스크립트 → 사용자 스크립트)
    1. `planner.plan(selected)`을 실행한다.
    2. `.trustSettings` 단계를 순서대로 `trustEditor.removeTrust(der:admin:)`로 실행한다(`Task.detached`에서). `.cancelled`면 곧바로 `ScriptRunnerError.cancelled`를 던진다(스크립트는 하나도 실행하지 않음). `.failed(msg)`면 그 단계를 실패로 기록하고, 그 인증서 항목의 나머지 단계(인증서 삭제)는 스크립트에서 뺀다.
    3. root 단계(빠진 것 제외) 스크립트 → `adminRunner`. 여기서 오류가 나면 그대로 throw하고, 사용자 단계는 실행하지 않는다.
    4. user 단계(빠진 것 제외)가 있으면 → `userRunner`. `.failed(msg)`가 나면 user 단계 전부를 `.failed(msg)`로 처리한다.
    5. 결과를 파싱하고 `rescan(selected.map(\.program))`을 실행한다.
    6. 프로그램마다 결과를 나눈다.
       - **failed:** 단계 중 하나라도 실패한 항목이다. 사유는 첫 실패 메시지다. 그리고 rescan에서 발견된 항목 중 아직 failed에 없는 것도 넣는다. 사유는 "삭제 후에도 남아 있음"이다.
       - **removed:** 계획한 항목 중 failed에 없고 rescan에도 없는 것.

- [ ] **Step 4: `swift test` → PASS**

- [ ] **Step 5: Commit** — 메시지 `feat: 스크립트 실행기, 신뢰 설정 제거, RemovalService 추가`

---

### Task 9: 화면 상태(AppModel)와 표시 문구

**Files:**
- Create: `Sources/GuraCleanerCore/AppModel.swift`, `Sources/GuraCleanerCore/DisplayText.swift`
- Test: `Tests/GuraCleanerCoreTests/AppModelTests.swift`, `Tests/GuraCleanerCoreTests/DisplayTextTests.swift`

**Interfaces:**
- Consumes: `ScanResult`, `RemovalReport`, `ScriptRunnerError`
- Produces:

```swift
@MainActor public final class AppModel: ObservableObject {
    public enum Phase: Equatable { case scanning, ready, confirming, removing, finished(RemovalReport), failed(String) }
    @Published public private(set) var phase: Phase = .scanning
    @Published public private(set) var results: [ScanResult] = []
    @Published public var selectedIDs: Set<String> = []
    public init(scan: @escaping @Sendable () async -> [ScanResult], remove: @escaping @Sendable ([ScanResult]) async throws -> RemovalReport)
    public var selectedResults: [ScanResult] { get }   // results 순서 유지
    public var canRemove: Bool { get }                 // phase == .ready && !selectedIDs.isEmpty
    public var trustPromptCount: Int { get }           // 선택한 결과의 인증서 항목에서 adminTrusted·userTrusted 개수 합(= macOS 확인 창 수)
    public func rescan() async                         // 찾은 것 전부 선택
    public func requestRemoval()                       // canRemove일 때만 → .confirming
    public func cancelConfirmation()                   // → .ready
    public func confirmRemoval() async                 // → .removing → .finished / 취소면 조용히 rescan() 후 .ready(신뢰 제거가 일부 끝났을 수 있음) / 그 외 .failed
    public func finishAndRescan() async
}
extension FoundItem { public func displayText(home: String, timeZone: TimeZone = .current) -> String }
```

- [ ] **Step 1: 실패하는 테스트 작성**

  이 파일의 도우미: `resA`, `resB`는 서로 다른 프로그램의 ScanResult다(`Catalog.programs[0]`, `[2]`, 항목은 `.path` 하나씩). `reportA`는 resA 하나를 담은 RemovalReport, `emptyReport`는 `RemovalReport(programs: [])`다. `astxCert`는 `info(subject: astxDN, issuer: astxDN, sha1: …, adminTrusted: true, notBefore: 2026-12-02T08:36:06Z)`다.

```swift
@Test @MainActor func rescanSelectsEverythingFound() async {
    let m = AppModel(scan: { [resA, resB] }, remove: { _ in emptyReport }); await m.rescan()
    #expect(m.phase == .ready); #expect(m.selectedIDs == [resA.id, resB.id])
}
@Test @MainActor func emptyScanCannotRemove() async {
    let m = AppModel(scan: { [] }, remove: { _ in emptyReport }); await m.rescan()
    #expect(m.results.isEmpty); #expect(!m.canRemove); m.requestRemoval(); #expect(m.phase == .ready)
}
@Test @MainActor func confirmRemovesOnlySelected() async {
    let got = Box<[ScanResult]>()
    let m = AppModel(scan: { [resA, resB] }, remove: { got.value = $0; return reportA })
    await m.rescan(); m.selectedIDs = [resB.id]; m.requestRemoval(); #expect(m.phase == .confirming)
    await m.confirmRemoval(); #expect(got.value == [resB]); #expect(m.phase == .finished(reportA))
}
@Test @MainActor func cancelledPasswordReturnsToReady() async {   // Review Focus 4
    let count = Box(0)
    let m = AppModel(scan: { count.value += 1; return [resA] }, remove: { _ in throw ScriptRunnerError.cancelled })
    await m.rescan(); m.requestRemoval(); await m.confirmRemoval(); #expect(m.phase == .ready); #expect(count.value == 2)
}
@Test @MainActor func trustPromptCountCountsSelectedTrustSettings() async {
    let both = info(subject: astxDN, issuer: astxDN, sha1: String(repeating: "D", count: 40), adminTrusted: true, userTrusted: true)
    let r = ScanResult(program: Catalog.programs[0], items: [.certificate(both)])
    let m = AppModel(scan: { [r, resB] }, remove: { _ in emptyReport }); await m.rescan()
    #expect(m.trustPromptCount == 2); m.selectedIDs = [resB.id]; #expect(m.trustPromptCount == 0)
}
@Test @MainActor func otherErrorShowsFailed() async {
    let m = AppModel(scan: { [resA] }, remove: { _ in throw ScriptRunnerError.failed("x") })
    await m.rescan(); m.requestRemoval(); await m.confirmRemoval()
    guard case .failed(let msg) = m.phase else { Issue.record("not failed"); return }; #expect(msg.contains("x"))
}
@Test @MainActor func finishAndRescanRefreshes() async {
    let count = Box(0)
    let m = AppModel(scan: { count.value += 1; return [] }, remove: { _ in reportA })
    await m.rescan(); await m.finishAndRescan(); #expect(count.value == 2); #expect(m.phase == .ready)
}
// DisplayTextTests
@Test func pathShowsTildeForHome() {
    #expect(FoundItem.path("/Users/tester/Library/Application Support/AhnLab").displayText(home: "/Users/tester") == "~/Library/Application Support/AhnLab")
}
@Test func certificateShowsNameDateAndTrust() {   // notBefore = 2026-12-02T08:36:06Z
    #expect(FoundItem.certificate(astxCert).displayText(home: "/Users/tester", timeZone: TimeZone(identifier: "UTC")!)
            == "인증서 ASTxLocalCA · 발급일 2026-12-02 · 시스템 신뢰됨")
}
@Test func serviceProcessReceiptTexts() {
    #expect(FoundItem.launchdService(.init(label: "com.astx.firewall.Daemon", domain: .system, plistPath: nil)).displayText(home: "/h") == "백그라운드 서비스 com.astx.firewall.Daemon")
    #expect(FoundItem.process(.init(pid: 7, executablePath: "/a/b")).displayText(home: "/h") == "실행 중인 프로그램 /a/b (PID 7)")
    #expect(FoundItem.receipt("com.x.pkg").displayText(home: "/h") == "설치 기록 com.x.pkg")
}
```

- [ ] **Step 2: `swift test` → 실패 확인**

- [ ] **Step 3: 구현**
  - **인증서 문구:** `인증서 <CN 또는 sha1>`, notBefore가 있으면 ` · 발급일 yyyy-MM-dd`, adminTrusted 또는 userTrusted이면 ` · 시스템 신뢰됨`. 날짜 형식은 `en_US_POSIX`에 주어진 timeZone을 쓴다.
  - **경로 문구:** home 접두어만 `~`로 바꾼다.
  - **`.failed` 메시지:** `"문제가 생겼습니다: \(error)"`. `ScriptRunnerError.failed(msg)`이면 msg를 쓴다.

- [ ] **Step 4: `swift test` → PASS**

- [ ] **Step 5: Commit** — 메시지 `feat: 화면 상태 모델과 항목 표시 문구 추가`

---

### Task 10: SwiftUI 화면과 앱 조립

**Files:**
- Modify: `Sources/GuraCleaner/GuraCleanerApp.swift` (자리표시를 교체)
- Create: `Sources/GuraCleaner/ContentView.swift`, `ProgramRow.swift`, `ConfirmSheet.swift`, `ResultView.swift`

**Interfaces:**
- Consumes: `AppModel`, `Scanner`와 실제 프로브(Task 6), `RemovalPlanner`, `RemovalService`, `SecurityTrustSettingsEditor`, `AdminAppleScriptRunner`, `UserShellRunner`, `Catalog.programs`, `FoundItem.displayText`

화면 로직은 AppModel에 있으므로 이 태스크에는 단위 테스트가 없다. 검증은 실행해서 한다.

- [ ] **Step 1: 앱 조립(`GuraCleanerApp`)**
  - 조립 순서는 이렇다.
    - home = `FileManager.default.homeDirectoryForCurrentUser.path`, uid = `getuid()`.
    - `Scanner(home:, fileSystem: LocalFileSystem(), processes: LibprocProcessLister(), launchd: LaunchctlProbe(uid:), certificates: SecurityCLICertificateSource(home:), receipts: PkgutilReceiptSource())`
    - `RemovalService(planner: RemovalPlanner(home:uid:), rescan: { scanner.scan($0) }, trustEditor: SecurityTrustSettingsEditor(), adminRunner: AdminAppleScriptRunner(), userRunner: UserShellRunner())`
    - `AppModel(scan: { await Task.detached { scanner.scan(Catalog.programs) }.value }, remove: { try await service.remove($0) })`
  - `NSApplicationDelegateAdaptor`를 쓴다. 실행 시 `NSApp.setActivationPolicy(.regular)`와 `activate`를 호출한다(`swift run` 대비). 마지막 창을 닫으면 앱을 종료한다.
  - 창은 `WindowGroup` 하나이고, 크기는 `minWidth 560, minHeight 480`이다. 창이 나타나면 `await model.rescan()`.
  - 앱 정보: `CommandGroup(replacing: .appInfo)`에서 `NSApp.orderFrontStandardAboutPanel(options: [.credits: NSAttributedString(string: "구라제거기에 대한 오마주이며 원작자(BLUEnLIVE)와 무관합니다.\nhttps://github.com/HongnamKim/gura-cleaner")])`를 호출한다.
  - 제목: `Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "GuraCleaner (dev)"`

- [ ] **Step 2: 화면 작성 — 문구는 아래 그대로 쓴다**

| 상태 | 내용 |
|---|---|
| 공통 머리글 | 제목, 부제 "맥용 보안 프로그램 제거기", 오른쪽에 "다시 검사" 버튼(scanning/removing 중에는 비활성) |
| scanning | 진행 표시 + "검사하는 중…" |
| ready (결과 있음) | "설치된 보안 프로그램 N개를 찾았습니다". `ProgramRow` 목록(체크박스, 이름, 회사, 한 줄 설명, "흔적 N개", 펼치면 `displayText` 목록). 아래쪽에 "은행 업무 시 다시 설치될 수 있습니다"와 "선택한 프로그램 제거" 버튼(`canRemove`) |
| ready (결과 없음) | "설치된 보안 프로그램이 없습니다" |
| confirming | 시트 `ConfirmSheet`. 제목 "선택한 프로그램을 제거할까요?", 본문 "아래 항목을 지웁니다. 지운 항목은 되돌릴 수 없습니다.", 프로그램별 항목 목록, 안내 "다음 단계에서 macOS 관리자 비밀번호를 묻습니다."(`trustPromptCount` > 0이면 그 앞에 "인증서 신뢰 설정을 지우려고 macOS 확인 창이 먼저 N번 뜹니다." 줄 추가), 버튼 "취소"(cancelConfirmation)와 "제거"(confirmRemoval) |
| removing | 진행 표시 + "제거하는 중…" |
| finished | `ResultView`. 제목 "제거 결과", 프로그램별로 "삭제됨 N개" 목록과 "실패 N개" 목록(항목 — 사유). 실패가 하나도 없으면 맨 위에 "모두 지웠습니다". 버튼 "확인"(finishAndRescan) |
| failed | 메시지 + "다시 검사" 버튼 |

- [ ] **Step 3: 빌드와 실행 확인**
  - `swift build`가 성공해야 한다.
  - `swift run GuraCleaner`를 실행한다. 개발 맥에서는 4개 프로그램이 나와야 한다(검사는 읽기 전용).
  - 행을 펼쳐서 경로, 서비스, 인증서가 보이는지 확인한다.
  - 메뉴 → 구라청소기에 관하여 → 원작자와 무관하다는 문구를 확인한다.
  - **아래 두 가지는 실제 비밀번호 창이 뜨므로 구현자가 아니라 메인 세션이 사용자와 함께 확인한다.** 창에서는 반드시 "취소"를 누른다.
    1. 전체 선택 → "선택한 프로그램 제거" → 확인 시트에 "macOS 확인 창이 먼저 1번" 줄이 보임 → "제거" → 첫 창(macOS 신뢰 설정 확인)에서 "취소" → 목록으로 돌아옴.
    2. ASTx만 선택 해제 → "제거" → 앱 비밀번호 창(osascript)에서 "취소" → 목록으로 돌아옴.

- [ ] **Step 4: Commit** — 메시지 `feat: SwiftUI 화면과 앱 조립`

---

### Task 11: 패키징 스크립트와 설치 안내

**Files:**
- Create: `scripts/app.env`, `scripts/build-app.sh`
- Modify: `README.md` — "설치 방법" 섹션 추가

**Interfaces:**
- Consumes: `GuraCleaner` 실행 파일 제품
- Produces: `build/구라청소기.app`, `build/GuraCleaner-<VERSION>.zip`

- [ ] **Step 1: `scripts/app.env` 작성**

```sh
APP_NAME="구라청소기"
EXECUTABLE="GuraCleaner"
BUNDLE_ID="io.github.hongnamkim.guracleaner"
VERSION="0.1.0"
MIN_MACOS="13.0"
```

- [ ] **Step 2: `scripts/build-app.sh` 작성 (bash, `set -euo pipefail`, `app.env`를 source)**
  1. `swift build -c release --arch arm64 --arch x86_64 --product "$EXECUTABLE"`를 실행한다. 결과 경로는 `swift build -c release --arch arm64 --arch x86_64 --show-bin-path`로 얻는다.
  2. `build/$APP_NAME.app/Contents/{MacOS,Resources}`를 새로 만들고, 실행 파일을 복사한다.
  3. `Contents/Info.plist`를 만든다. 키 목록:
     - `CFBundleName`과 `CFBundleDisplayName` = `$APP_NAME`
     - `CFBundleExecutable` = `$EXECUTABLE`
     - `CFBundleIdentifier` = `$BUNDLE_ID`
     - `CFBundleShortVersionString`과 `CFBundleVersion` = `$VERSION`
     - `LSMinimumSystemVersion` = `$MIN_MACOS`
     - `CFBundlePackageType` = `APPL`
     - `NSHighResolutionCapable` = true
     - `NSHumanReadableCopyright` = "구라제거기에 대한 오마주이며 원작자(BLUEnLIVE)와 무관합니다."
  4. `codesign --force --sign - --timestamp=none "build/$APP_NAME.app"`
  5. `ditto -c -k --keepParent "build/$APP_NAME.app" "build/GuraCleaner-$VERSION.zip"`. 두 경로를 출력한다.

- [ ] **Step 3: 검증**
  - `scripts/build-app.sh`를 실행한다.
  - `lipo -archs "build/구라청소기.app/Contents/MacOS/GuraCleaner"` → `x86_64 arm64`
  - `codesign -dv "build/구라청소기.app" 2>&1 | grep -q "Signature=adhoc"`
  - `plutil -extract CFBundleIdentifier raw "build/구라청소기.app/Contents/Info.plist"` → `io.github.hongnamkim.guracleaner`
  - `open "build/구라청소기.app"` → 창 제목이 "구라청소기"이고 4개 프로그램이 나와야 한다. 앱 정보 문구도 확인한다.
  - **다운로드한 파일 흉내:**
    1. zip을 임시 폴더로 복사한다.
    2. `xattr -w com.apple.quarantine "0081;$(printf %x $(date +%s));Safari;" <zip>`로 격리 속성을 붙인다.
    3. `ditto -x -k <zip> <dir>`로 풀고 `open`한다.
    4. Gatekeeper 경고가 뜨는지 확인한다. 시스템 설정 → 개인정보 보호 및 보안 → "그래도 열기"로 열린다.
    5. 제거 → 비밀번호 창이 뜨는지 확인하고 **"취소"**를 누른다(서명 없는 격리 앱에서의 R3).
    6. 이 과정의 화면 순서를 메모해서 README 안내에 반영한다.

- [ ] **Step 4: README "설치 방법" 섹션 추가 (스크린샷은 배포 시 소유자가 추가)**

  다음 순서를 적는다.
  1. Releases에서 `GuraCleaner-<버전>.zip`을 받는다.
  2. 압축을 풀고 `구라청소기.app`을 응용 프로그램 폴더로 옮긴다.
  3. 처음 열면 경고가 뜬다 → 시스템 설정 → 개인정보 보호 및 보안 → 아래쪽 "그래도 열기" → 다시 열기.
  4. "선택한 프로그램 제거"를 누르면 macOS 관리자 비밀번호를 한 번 묻는다.

  "아직 개발 중" 경고는 첫 배포 때 소유자가 뗀다. 이 태스크에서는 그대로 둔다.

- [ ] **Step 5: Commit** — `scripts/app.env scripts/build-app.sh README.md`, 메시지 `build: 유니버설 앱 번들·zip 패키징과 설치 안내 추가`

---

### Task 12: 실제 맥 검증 (사용자 확인 필수)

설계 7장의 R1(앱 관리 권한)과 R2(ASTx 자기 보호)를 확인하고, R4(BTM)를 실제 대상으로 다시 확인한다. 개발 맥의 보안 프로그램 4종을 실제로 지운다.

**Files:**
- Create: `docs/notes/2026-12-06-real-machine-verification.md`
- Modify: `CLAUDE.md` — "현재 상태" 갱신

- [ ] **Step 1: 사용자에게 확인받기 (CLAUDE.md 안전 규칙 6)**

  다음을 알리고 명시적인 동의를 받는다.
  - 이 맥의 ASTx, CrossWeb EX, IPinside, SoftForum 흔적을 실제로 지운다. 되돌릴 수 없다.
  - 은행 업무를 보려면 다시 설치해야 한다.
  - 공동인증서 폴더는 건드리지 않는다.

- [ ] **Step 2: 지우기 전 기록 (읽기 전용)**

```bash
find ~/Library/Preferences/NPKI -type f -exec shasum {} + | sort | shasum   # NPKI 지문
ls -lad /Applications/AhnLab /Applications/CrossWebEX /Applications/IPinside.app /Applications/SoftForum /Library/LaunchDaemons/com.{ahnlab.astxd,interezen.nwsdaemon}.plist /Library/LaunchAgents/com.{ahnlab.astxagent,initech.INISAFECrossWebEXSvc}.plist "/Library/Internet Plug-Ins/"np*crossweb* 2>&1
security find-certificate -a /Library/Keychains/System.keychain | grep '"labl"' | sort -u
launchctl print system | grep -iE 'astx|interezen'; launchctl print gui/$(id -u) | grep -iE 'astx|initech'
sfltool dumpbtm | grep -iE 'astx|interezen|initech' | sort -u
pgrep -fl 'astx|NWSDaemon'
```

- [ ] **Step 3: 실행**

  `open "build/구라청소기.app"` → 모두 선택된 상태로 "선택한 프로그램 제거" → "제거" → 사용자가 macOS 신뢰 설정 확인 창(ASTxLocalCA)과 앱 비밀번호 창에 차례로 비밀번호를 입력한다. 결과 화면 내용을 기록한다. 지운 뒤 `security trust-settings-export -d`로 ASTxLocalCA의 SHA-1이 관리자 신뢰 목록에서 사라졌는지도 확인한다.
  - 앱 관리 권한 창이 뜨거나 `/Applications` 삭제가 "Operation not permitted"로 실패하면 R1이 발생한 것이다. 결과를 기록하고 사용자와 대응을 정한다. 설계 7장 R1의 대응은 "권한 켜기 안내 화면"이다.

- [ ] **Step 4: 지운 뒤 확인**
  - Step 2의 명령을 다시 실행한다. NPKI 지문은 같아야 하고, 나머지는 비어 있어야 한다.
  - 60초 뒤 `pgrep -fl 'astx|NWSDaemon'`이 비어 있어야 한다(R2 되살아남 여부).
  - "확인"을 누른 뒤 다시 검사했을 때 "설치된 보안 프로그램이 없습니다"가 나와야 한다.
  - BTM 잔여 여부(R4)를 기록한다.

- [ ] **Step 5: 문제가 있으면 고친다**

  superpowers:systematic-debugging으로 원인을 찾는다. 해당 태스크의 테스트에 재현 테스트를 추가한 뒤 고친다. 그다음 Step 2~4를 다시 한다. 다시 설치가 필요하면 사용자에게 요청한다.

- [ ] **Step 6: 기록과 상태 갱신**
  - `docs/notes/2026-12-06-real-machine-verification.md`에 전후 기록, R1·R2·R4 결과, 소요 시간을 적는다.
  - `CLAUDE.md`의 "현재 상태"를 바꾼다: "1차 버전 구현과 실제 맥 검증 완료. 남은 일: README 스크린샷, 첫 Release(소유자 결정), 목록 확장 계획."

- [ ] **Step 7: Commit** — 메시지 `docs: 실제 맥 제거 검증 결과 기록`
