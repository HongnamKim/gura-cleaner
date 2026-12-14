# 애플 서명·공증 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 릴리스 앱·업데이트 zip·DMG에 Developer ID 서명과 공증을 붙여, 처음 받은 사람이 경고 없이 설치하고 기존 사용자는 인앱 업데이트로 넘어오게 한다.

**Architecture:** `scripts/build-app.sh`가 매번 앱 서명(hardened runtime) → 앱 공증·staple → zip·DMG 만들기 → DMG 서명·공증·staple을 한다. `scripts/release.sh`는 올리기 전에 zip 안 앱과 DMG의 서명·공증을 확인한다. 앱 코드는 바꾸지 않는다.

**Tech Stack:** bash, `codesign`, `xcrun notarytool`, `xcrun stapler`, `spctl`, `hdiutil`, `ditto`, `gh`, Tart 가상 맥(`~/gura-vm-research/bin/`)

**Spec:** `docs/specs/2026-12-13-developer-id-signing-design.md`

## Global Constraints

- 서명 인증서 이름: `Developer ID Application: Hongnam Kim (5D95U85AK8)`. 공증 프로필 이름: `notarytool`. 둘 다 `scripts/app.env`에만 정의한다.
- 앱 서명은 `--options runtime --timestamp`. entitlement는 넣지 않는다.
- 서명·공증이 안 된 빌드는 릴리스되지 않는다. 실패하면 ad-hoc으로 넘어가지 않고 멈춘다.
- 앱 코드(`Sources/`)와 인앱 업데이트 동작은 바꾸지 않는다. 권한 도우미 전환과 팀 ID 확인 강화는 하지 않는다.
- 실제 저장소(`HongnamKim/gura-cleaner`)에 시험 릴리스를 올리지 않는다. 버전 올리기·정식 릴리스는 이 계획 밖이다.
- 메인 맥에 보안 프로그램을 받거나 설치하지 않는다. 그런 일은 가상 맥에서만 한다.
- 스크립트 출력·문서는 한국어. 맥 화면 안내는 실제 화면 언어 그대로(Xcode 영어, macOS 한국어).
- 처음 `codesign`이 비밀 키를 쓸 때 키체인 창이 뜬다. 소유자가 "항상 허용"을 눌러야 한다.

## Review Focus

- 서명 인증서가 키체인에 없거나 이름이 다를 때: `swift build` 전에 이유를 말하고 멈춘다(Task 1 Step 4).
- 공증이 거절될 때(Invalid): 공증 기록을 보여 주고 멈추며 zip·DMG를 만들지 않는다(Task 1 Step 5).
- 공증 안 된 결과물(네트워크·시간 초과로 중간에 멈춘 빌드, 예전 ad-hoc 빌드)이 릴리스로 올라가는 것: `release.sh` 확인이 막는다(Task 2 Step 3).
- 이미 설치된 ad-hoc 0.7.0에서 서명된 새 버전으로 인앱 업데이트: 바뀌고 다시 열린다(Task 4 Step 5).
- 처음 받은 사람이 DMG 안에서 바로 실행(App Translocation): 경고 없이 열리고 [옮기기] 안내가 보인다(Task 4 Step 3).

---

### Task 1: 빌드에 서명·공증 넣기

**Files:**
- Modify: `scripts/app.env`
- Modify: `scripts/build-app.sh` (맨 위 설명, 변수, 사전 확인, 64행 `codesign` 줄, 끝의 `hdiutil convert` 뒤)

**Interfaces:**
- Produces: `app.env`의 `SIGN_IDENTITY`, `NOTARY_PROFILE`(Task 2가 씀). 빌드 결과 `build/구라청소기.app`(공증 결과가 붙음), `build/GuraCleaner-<버전>.zip`(그 앱을 담음), `build/GuraCleaner-<버전>.dmg`(서명·공증 결과가 붙음).

- [ ] **Step 1: `scripts/app.env`에 두 값 추가**

```
SIGN_IDENTITY="Developer ID Application: Hongnam Kim (5D95U85AK8)"
NOTARY_PROFILE="notarytool"
```

- [ ] **Step 2: `build-app.sh` 고치기**

- 맨 위 설명에 "Developer ID로 서명하고 공증한다"를 넣는다.
- 변수 `NOTARY_ZIP="build/notary-upload.zip"`를 두고, 처음 `rm -rf` 목록과 끝 정리에 넣는다.
- 사전 확인(`swift build` 앞): `security find-identity -v -p codesigning` 출력에 `"$SIGN_IDENTITY"`가 따옴표째 있는지 `grep -qF`로 본다. 없으면 "서명 인증서($SIGN_IDENTITY)가 키체인에 없습니다. docs/notes/apple-signing.md를 보세요."로 멈춘다.
- 함수 `notarize <파일>`: `xcrun notarytool submit "$1" --keychain-profile "$NOTARY_PROFILE" --wait --timeout 30m --output-format json`. 제출 명령이 실패하면(네트워크, 시간 초과) 멈춘다. JSON의 `status`와 `id`는 `plutil -extract <키> raw -o - -`로 읽는다. `status`가 `Accepted`가 아니면 상태를 출력하고 `xcrun notarytool log "$id" --keychain-profile "$NOTARY_PROFILE"`를 보여 준 뒤 멈춘다.
- 64행을 `codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP"`로 바꾸고, 바로 뒤에 `ditto -c -k --keepParent "$APP" "$NOTARY_ZIP"` → `notarize "$NOTARY_ZIP"` → `xcrun stapler staple "$APP"` → `rm -f "$NOTARY_ZIP"`. 그 뒤 지금처럼 `$ZIP`을 만든다.
- `hdiutil convert … -o "$DMG"` 뒤: `codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DMG"` → `notarize "$DMG"` → `xcrun stapler staple "$DMG"`.

- [ ] **Step 3: 빌드하고 결과 확인**

Run: `scripts/build-app.sh` (몇 분. 키체인 창이 뜨면 소유자가 "항상 허용")
그다음:
- `codesign -dv --verbose=2 "build/구라청소기.app" 2>&1` → `Authority=Developer ID Application: Hongnam Kim (5D95U85AK8)`, `TeamIdentifier=5D95U85AK8`, `flags=` 값에 `(runtime)`이 있다.
- `xcrun stapler validate "build/구라청소기.app"` → `The validate action worked!`
- `spctl -a -vv -t exec "build/구라청소기.app"` → `accepted`, `source=Notarized Developer ID`
- `xcrun stapler validate build/GuraCleaner-0.7.0.dmg` → `The validate action worked!`
- `spctl -a -vv -t open --context context:primary-signature build/GuraCleaner-0.7.0.dmg` → `accepted`, `source=Notarized Developer ID`
- zip을 임시 폴더에 `ditto -x -k`로 푼 앱도 `xcrun stapler validate` 통과.
- `ls build/notary-upload.zip` → 없음.

- [ ] **Step 4: 인증서가 없을 때 멈추는지**

`scripts/app.env`의 `SIGN_IDENTITY`를 잠시 `"Developer ID Application: Nobody (XXXXXXXXXX)"`로 바꾸고 `scripts/build-app.sh` 실행.
Expected: `swift build` 출력 없이 "서명 인증서(…)가 키체인에 없습니다" 오류, 종료 코드 1. `SIGN_IDENTITY`를 Step 1의 값으로 되돌린다(`git checkout`은 Step 1 추가까지 지우므로 쓰지 않는다).

- [ ] **Step 5: 공증이 거절될 때 멈추는지**

`build-app.sh`에서 `--options runtime`을 잠시 빼고 실행.
Expected: 공증 상태 `Invalid`와 공증 기록(hardened runtime 미사용 이유)이 출력되고 종료 코드 1. `build/GuraCleaner-0.7.0.zip`·`.dmg`가 새로 생기지 않는다. `--options runtime`을 되돌린다.

- [ ] **Step 6: 커밋**

```bash
git add scripts/app.env scripts/build-app.sh
git commit -m "feat: 빌드에 Developer ID 서명과 공증 넣기"
```

### Task 2: 릴리스 전 서명·공증 확인

**Files:**
- Modify: `scripts/release.sh` (2행 설명, `codesign --verify --deep --strict "$CHECK_APP"` 줄 뒤)

**Interfaces:**
- Consumes: Task 1의 `SIGN_IDENTITY`, 공증된 `$ZIP`·`$DMG`.

- [ ] **Step 1: 확인 추가**

`codesign --verify` 줄 뒤에 다음을 넣는다. 하나라도 어긋나면 `fail`로 멈춘다(문구는 무엇이 틀렸는지 한 줄로).
- `codesign -dv --verbose=2 "$CHECK_APP" 2>&1`에 정확히 `Authority=$SIGN_IDENTITY` 줄이 있다(`grep -qxF`).
- `spctl -a -vv -t exec "$CHECK_APP" 2>&1`에 정확히 `source=Notarized Developer ID` 줄이 있다.
- `xcrun stapler validate "$CHECK_APP"` 성공.
- `xcrun stapler validate "$DMG"` 성공.
- `spctl -a -vv -t open --context context:primary-signature "$DMG" 2>&1`에 정확히 `source=Notarized Developer ID` 줄이 있다.

2행 설명의 흐름에 "서명·공증 확인"을 넣는다.

- [ ] **Step 2: 문법 확인**

Run: `bash -n scripts/release.sh` → 출력 없음.

- [ ] **Step 3: 확인 명령을 실제 결과물로 시험**

`release.sh` 전체는 main·태그 조건 때문에 돌릴 수 없으므로, Step 1의 확인 명령을 그대로 셸에서 돌린다.
- Task 1의 zip을 푼 앱과 DMG: 다섯 확인 모두 통과.
- ad-hoc 사본(`ditto`로 복사한 앱에 `codesign --force --sign - --timestamp=none`): Authority·spctl·stapler 확인이 모두 실패.
- 공증 전 서명만 한 DMG(`hdiutil create`로 만든 작은 DMG에 `codesign --timestamp --sign "$SIGN_IDENTITY"`): stapler·spctl 확인 실패.

- [ ] **Step 4: 커밋**

```bash
git add scripts/release.sh
git commit -m "feat: 릴리스 전에 서명과 공증을 확인"
```

### Task 3: 문서

**Files:**
- Create: `docs/notes/apple-signing.md`
- Modify: `README.md:68,74`, `site/index.html:93`, `docs/specs/2026-12-06-hoax-cleaner-design.md:24,28,68,237`, `docs/notes/update-signing-key.md` (릴리스 절차, 업데이트 시험 빌드)

- [ ] **Step 1: `docs/notes/apple-signing.md` 쓰기**

`docs/notes/update-signing-key.md`와 같은 형식으로: 인증서 이름·팀 ID·발급 CA(Developer ID G2)·만료 2028-01-12, 비밀 키는 소유자 맥 로그인 키체인("Hongnam Kim")에만 있음, 공증 프로필 `notarytool`(개발 전용 Apple 계정, 앱 암호 이름 `notarytool`), `.p12` 백업 방법(키체인 접근에서 인증서를 비밀 키와 함께 내보내기, 암호 걸기), 다른 맥에서는 새로 만들지 말고 `.p12`를 옮긴다(Developer ID 인증서는 개수 제한), 만료 뒤에도 이미 공증한 앱은 실행됨·새 빌드에는 갱신 필요, **폐기하면 이미 배포한 앱도 막힐 수 있으니 비밀 키가 유출됐을 때만 폐기**, Xcode에서는 "Account Holder" 오류가 나서 키체인 접근 CSR(인증서 지원 → 인증 기관에서 인증서 요청…, 디스크에 저장됨) + 웹(Certificates → + → Developer ID Application)으로 발급했다는 기록, 중간 인증서 Developer ID - G2가 키체인에 있어야 한다는 것.

- [ ] **Step 2: README와 내려받기 페이지**

- `README.md` 설치 방법 3번("처음 열면 경고가 뜹니다 …")을 지우고 4번을 3번으로 당긴다. 알아 둘 점의 "아직 애플 서명이 없어서 처음 실행할 때 경고가 뜹니다." 줄을 지운다.
- `site/index.html` 93행 `<li>`(처음 열면 경고 …)를 지운다.

- [ ] **Step 3: 설계 문서**

- 24행 → `- 애플 Developer ID로 서명하고 공증해서 배포한다(2026-12-13, \`docs/specs/2026-12-13-developer-id-signing-design.md\`).`
- 28행 → `- **[완료]** 애플 서명·공증. 2026-12-13 Apple Developer Program 등록 후 적용했다(\`docs/specs/2026-12-13-developer-id-signing-design.md\`).`
- 68행 SMAppService 판단 칸 → `서명(Developer ID)이 있어야 한다. 서명은 갖췄지만 전환하지 않기로 했다(2026-12-13, 서명 설계 비목표).`
- 237행 → `- 정식 권한 도우미로 전환은 하지 않기로 했다(2026-12-13). 애플 서명·공증은 적용했다.`

- [ ] **Step 4: 릴리스 절차 노트**

`docs/notes/update-signing-key.md`:
- 릴리스 절차에 필요한 것으로 "이 맥에 Developer ID 인증서와 공증 프로필(`docs/notes/apple-signing.md`)"을 넣는다.
- 진행 순서를 "빌드(앱 서명·공증 → zip·DMG → DMG 서명·공증) → zip 서명 → 서명 확인 → zip 내용·서명·공증 확인 → …"로 바꾸고, zip 내용 확인 항목에 Task 2의 다섯 확인을 적는다.
- 뜰 수 있는 창에 "codesign이 키 'Hongnam Kim'을 쓰려 함: 처음 한 번 '항상 허용'"과 "공증 대기 두 번, 몇 분씩(인터넷 필요)"을 넣는다.
- 업데이트 시험 빌드에 "시험 빌드도 서명·공증된다"를 한 줄 넣는다.

- [ ] **Step 5: 커밋**

```bash
git add docs/notes/apple-signing.md README.md site/index.html docs/specs/2026-12-06-hoax-cleaner-design.md docs/notes/update-signing-key.md
git commit -m "docs: 애플 서명·공증 안내와 설치 방법 갱신"
```

### Task 4: 가상 맥 검증

시험 저장소 만들기·올리기·지우기는 공개 저장소에 대한 일이라 **할 때마다 소유자에게 먼저 묻는다.** 화면 클릭(경고 확인, 관리자 비밀번호, [업데이트])은 소유자가 하거나 computer use로 한다(`~/gura-vm-research/HANDOFF.md`: Tart 창이 여럿이면 computer use가 먼저 뜬 창만 잡는다).

**Files:**
- Create: `docs/notes/2026-12-13-signing-verification.md`
- Modify: `docs/notes/update-signing-key.md` (시험에 쓴 버전 번호), `CLAUDE.md` (현재 상태)

- [ ] **Step 1: 시험 빌드 두 개**

- 시험 저장소: `HongnamKim/gura-cleaner-sign-test`(공개, 소유자 확인 뒤 `gh repo create`).
- 옛 앱(ad-hoc 0.7.0): `git worktree add /private/tmp/claude-501/s/606290733842/scratchpad/gura-main main` → 그 폴더에서 `UPDATE_REPO_OVERRIDE=HongnamKim/gura-cleaner-sign-test scripts/build-app.sh`.
- 새 앱(서명 0.7.1): 이 브랜치에서 `app.env`의 `VERSION`을 잠시 `0.7.1`로(커밋하지 않음) → `UPDATE_REPO_OVERRIDE=HongnamKim/gura-cleaner-sign-test scripts/build-app.sh` → `swift scripts/update-key.swift sign build/GuraCleaner-0.7.1.zip` → `gh release create v0.7.1 build/GuraCleaner-0.7.1.dmg build/GuraCleaner-0.7.1.zip build/GuraCleaner-0.7.1.zip.sig --repo HongnamKim/gura-cleaner-sign-test --title "시험 0.7.1" --notes "서명·공증 시험"` → `app.env`를 0.7.0으로 되돌린다.

- [ ] **Step 2: 가상 맥 준비**

`tart clone gg-base gg-sign` → 화면 있게 실행 → `vm.sh ssh gg-sign …`로 macOS 버전 기록.

- [ ] **Step 3: 처음 설치**

가상 맥 Safari로 시험 릴리스의 `GuraCleaner-0.7.1.dmg`를 받는다. 확인할 것:
- 받은 DMG에 `com.apple.quarantine`이 있다.
- DMG를 열고 앱을 DMG 안에서 바로 실행 → 경고 없이 열리고 "응용 프로그램 폴더로 옮겨야 …" 안내와 [옮기기]가 보인다.
- [옮기기] → `/Applications/구라청소기.app`이 경고 없이 다시 열린다.
- 가상 맥에서 `spctl -a -vv -t exec /Applications/구라청소기.app` → `source=Notarized Developer ID`.

- [ ] **Step 4: 제거 (hardened runtime에서 관리자 권한)**

목록에 있는 프로그램 하나를 가상 맥에 설치한다(`docs/notes/2026-12-08-vm-measurement*`에서 이미 실측한 pkg, `measure.sh` 방식). 앱에서 고르고 "선택한 프로그램 제거" → 관리자 비밀번호 창이 뜨고(암호 `admin`) 제거 결과가 성공으로 나온다. `vm.sh snap`으로 지우기 전·뒤를 비교해 목록 경로가 없어졌는지 본다.

- [ ] **Step 5: 업데이트 (ad-hoc 0.7.0 → 서명 0.7.1)**

새 복제본 `gg-sign2`에 옛 앱(Step 1)을 `/Applications`에 넣고(격리 속성을 붙여 "그래도 열기"로 연다) 실행 → 업데이트 버튼 → [업데이트] → 0.7.1로 바뀌고 다시 열린다. `codesign -dv`로 바뀐 앱의 `TeamIdentifier=5D95U85AK8` 확인. 업데이트 뒤 macOS가 다시 묻는 허용 창이 있었는지 적는다.

- [ ] **Step 6: 기록과 정리**

- `docs/notes/2026-12-13-signing-verification.md`: 환경, Step 3~5 결과 표, 찾은 문제(있으면 원인·처리).
- `docs/notes/update-signing-key.md` "시험에 쓴 버전 번호": 0.7.1을 실제 서명 키로 서명해 시험 저장소에 올렸으므로 다음 정식 릴리스는 0.7.2 이상(0.8.0 권장)으로 낸다.
- `CLAUDE.md` 현재 상태에 한 줄: 애플 서명·공증(feat/developer-id-signing), 설계·인증서 노트·검증 노트 경로.
- 소유자 확인 뒤 시험 저장소 삭제(`gh repo delete HongnamKim/gura-cleaner-sign-test`), `git worktree remove`, 가상 맥 복제본 `tart delete`.
- `app.env`가 0.7.0, `UPDATE_REPO_OVERRIDE` 없이 다시 빌드할 필요는 없다(릴리스 때 빌드).

- [ ] **Step 7: 커밋**

```bash
git add docs/notes/2026-12-13-signing-verification.md docs/notes/update-signing-key.md CLAUDE.md
git commit -m "docs: 서명·공증 가상 맥 검증 기록"
```
