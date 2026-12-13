# 내려받기 페이지 새 디자인 구현 계획

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `site/index.html`을 시안 A대로 다시 만들어, 제품 이름 없이 첫 화면에서 받고 아래에서 판단할 수 있는 페이지로 바꾼다.

**Architecture:** 한 HTML 파일에 CSS와 짧은 스크립트를 넣는다. 그림 두 장은 `site/images/`에 둔다. 색은 CSS 변수로 두고 `prefers-color-scheme: dark`에서 바꾼다. 내려받기 버튼은 지금처럼 GitHub API로 최신 DMG를 채운다.

**Tech Stack:** HTML, CSS, 바닐라 JS, `sips`, Python Pillow(흐린 사진), Chrome(확인)

**Spec:** `docs/specs/2026-12-13-download-page-design.md`

## Global Constraints

- 페이지 원문(제목, 검색용 설명, 본문, 그림 alt)에 제품 이름·제품 회사 이름을 쓰지 않는다.
- 외부 글꼴·라이브러리·추적 도구를 쓰지 않는다. 글꼴: `-apple-system, BlinkMacSystemFont, "Apple SD Gothic Neo", "Pretendard", "Noto Sans KR", sans-serif`.
- 문구와 간격의 기준은 시안 A다: 캔버스 `https://claude.ai/artifact/BzFiHatwcKCjZR6dwHLXLm`의 `project/Main.dc.html`(claude-artifacts `read_file`, slug `58f9d914-e59b-42bd-b78f-bd5900feedea`). 문구를 새로 짓지 않는다.
- 맨 아래 문구는 그대로: "구라청소기는 윈도우용 구라제거기에 대한 오마주이며, 원작자(BLUEnLIVE)와는 무관한 별개의 프로젝트입니다."
- 설치 안내, "알아 둘 점", 지원 목록 표는 넣지 않는다.
- `site/` 밖의 파일은 바꾸지 않는다(README의 `docs/images/main.png` 포함).

## Review Focus

- GitHub API가 막히거나(시간당 60회 제한, 오프라인) 실패할 때: 버튼은 릴리스 페이지로 가고 "내려받기", 아래 줄은 "macOS 13 이상 · Apple 실리콘 맥"으로 남는다(Task 2 Step 4).
- 최신 릴리스에 `.dmg`가 없을 때: 위와 같이 남는다(Task 2 Step 4).
- 휴대폰 너비(375px): 가로 스크롤이 생기지 않고 제목·카드가 한 줄씩 쌓인다(Task 2 Step 5).
- 다크 모드: 검은 아이콘과 검은 "지우지 않는 것" 상자가 배경에 묻히지 않는다(Task 2 Step 5).
- 자바스크립트가 꺼져 있을 때: 버튼은 릴리스 페이지 링크로 동작한다(Task 2 Step 4).

---

### Task 1: 페이지용 그림

**Files:**
- Create: `site/images/app-icon.png`, `site/images/main-blurred.png`

**Interfaces:**
- Produces: 페이지가 쓰는 경로 `images/app-icon.png`(240×240), `images/main-blurred.png`(1800×1016)

- [ ] **Step 1: 아이콘 줄이기**

Run: `mkdir -p site/images && sips -Z 240 assets/AppIcon.png --out site/images/app-icon.png`
Expected: `sips -g pixelWidth -g pixelHeight site/images/app-icon.png`가 240×240

- [ ] **Step 2: 이름을 흐린 앱 화면 사진 만들기**

`docs/images/main.png`에서 아래 상자(x0, y0, x1, y1)마다 잘라 `ImageFilter.GaussianBlur(9)`를 걸고 제자리에 붙여 `site/images/main-blurred.png`로 저장한다. 스크립트는 작업용 폴더에 두고 커밋하지 않는다.

```
(108, 332, 392, 378)  (108, 427, 456, 473)  (108, 522, 450, 568)
(108, 692, 618, 738)  (108, 787, 440, 833)
(108, 736, 250, 770)  (108, 831, 250, 865)
```

- [ ] **Step 3: 눈으로 확인**

`(90, 320, 700, 880)` 구역을 잘라 열어 본다.
Expected: 이름·회사 줄 5개와 "제품의 브라우저 연결", "제품의 로컬 연결 서비스" 앞 단어가 읽히지 않는다. 설명("보안 프로그램 통합 설치" 등), 체크 상자, "흔적 N개"는 그대로 읽힌다.

- [ ] **Step 4: Commit**

```bash
git add site/images
git commit -m "feat: 내려받기 페이지 그림(아이콘, 이름을 흐린 앱 화면)"
```

### Task 2: 페이지 다시 쓰기

**Files:**
- Modify: `site/index.html` (전체 교체)

**Interfaces:**
- Consumes: Task 1의 `images/app-icon.png`, `images/main-blurred.png`
- Produces: 요소 id `download`(버튼 `<a>`), `release-meta`(아래 줄 `<span>`), 구역 id `programs`

- [ ] **Step 1: 머리 부분**

`<title>구라청소기 — 맥용 보안 프로그램 제거기</title>`, `<meta name="description" content="은행·공공기관 사이트가 설치하게 한 보안 프로그램과 필수 프로그램을 맥에서 흔적까지 한 번에 지우는 무료 앱">`. `lang="ko"`, `viewport`는 지금 그대로.

- [ ] **Step 2: 본문을 시안 A 순서대로**

시안 A의 마크업을 일반 HTML로 옮긴다. 바꿀 것만 적는다.
- 인라인 스타일은 `<style>`의 클래스로 옮긴다. 값(크기, 간격, 둥글기, 그림자)은 시안 그대로.
- `/_blob/e8b5…` → `images/app-icon.png`, `/_blob/6fb2…` → `images/main-blurred.png`. 아이콘 `alt`: 첫 화면 것은 "구라청소기 앱 아이콘", 맨 위 줄 것은 `alt=""`. 사진 `alt`: "구라청소기 검사 화면: 설치된 보안 프로그램 5개를 찾아 모두 선택한 모습".
- `{{accent}}` → `var(--accent)`.
- 버튼: `<a class="button" id="download" href="https://github.com/HongnamKim/gura-cleaner/releases/latest">`, 안쪽 글자는 `<span id="download-label">내려받기</span>`. 아래 줄: `<span id="release-meta">macOS 13 이상 · Apple 실리콘 맥</span>`.
- 그림에 `width`·`height` 속성을 넣어(아이콘 120/28, 사진 1800×1016 + CSS `height:auto`) 불러오는 동안 화면이 밀리지 않게 한다.
- 제목 글자 크기: 60px, `max-width: 600px` 이하에서 36px. 구역 제목 36px → 28px.

- [ ] **Step 3: 색 변수와 다크 모드**

| 변수 | 밝은 화면 | 다크 모드 |
|---|---|---|
| `--bg` | `#fbfbfd` | `#111113` |
| `--fg` | `#1d1d1f` | `#f2f2f4` |
| `--muted` | `#6e6e73` | `#a1a1a6` |
| `--line` | `#e5e5ea` | `#2c2c30` |
| `--card` | `#ffffff` | `#1b1b1e` |
| `--accent` | `#0a66d8` | `#4d9bff` |
| `--accent-fg` | `#ffffff` | `#0b0b0c` |
| `--box` (지우지 않는 것) | `#1d1d1f` | `#000000` + `1px solid var(--line)` |

다크 모드의 아이콘 두 개에는 `filter: drop-shadow(0 0 1px rgba(255,255,255,0.35))`를 준다. 상자 안 체크 색 `#7ab8ff`, 상자 글자 `#f5f5f7`, 상자 설명 `#a1a1a6`은 두 모드 공통.

- [ ] **Step 4: 내려받기 스크립트**

지금 페이지의 스크립트를 유지하되 넣는 곳만 바꾼다.
- 성공(`.dmg` 자산 있음): `download.href` = 자산 주소, `download-label` = `"내려받기 " + tag_name`, `release-meta` = `(size / 1048576).toFixed(1) + " MB · macOS 13 이상 · Apple 실리콘 맥"`.
- 실패·`.dmg` 없음: 아무것도 바꾸지 않는다.

확인: 로컬에서 `python3 -m http.server -d site 8000`으로 띄우고 Chrome에서 연다.
Expected: 버튼이 "내려받기 v0.8.0", 아래 줄 "0.6 MB · macOS 13 이상 · Apple 실리콘 맥", 버튼 주소가 `…/GuraCleaner-0.8.0.dmg`.
Chrome 개발자 도구에서 `api.github.com` 요청을 막고(Network request blocking) 새로 고친다.
Expected: 버튼 "내려받기", 아래 줄 "macOS 13 이상 · Apple 실리콘 맥", 주소는 릴리스 페이지. 자바스크립트를 끈 상태도 같다.

- [ ] **Step 5: 화면 확인**

Chrome에서 너비 1280, 375, 그리고 다크 모드(개발자 도구 Rendering → `prefers-color-scheme: dark`)로 본다.
Expected: 1280은 시안 A와 같은 배치. 375는 가로 스크롤 없이 카드 4개·종류 칸이 쌓이고 제목이 넘치지 않는다. 다크 모드에서 아이콘과 검은 상자의 테두리가 보이고 글자가 읽힌다.

- [ ] **Step 6: 제품 이름이 없는지 확인**

제거 목록(`Catalog.swift`)의 제품 이름·회사 이름과 제품 이름의 첫 단어로 목록을 만들어 찾는다. 문서에 이름을 직접 적지 않는다.

Run:
```bash
L=$(mktemp) && { grep -oE '^ +(name|vendor): "[^"]+"' Sources/GuraCleanerCore/Catalog.swift | sed -E 's/^ +[a-z]+: "//; s/"$//' | tr '()' '\n\n' | sed -E 's/^ +| +$//g; s/^구 //'; grep -oE '^ +name: "[^" ]+' Sources/GuraCleanerCore/Catalog.swift | sed -E 's/^ +name: "//'; } | awk 'length>=2' | sort -u > $L && grep -n -i -F -f $L site/index.html
```
Expected: 출력 없음(종료 코드 1)

- [ ] **Step 7: Commit**

```bash
git add site/index.html
git commit -m "feat: 내려받기 페이지를 새 디자인으로 바꾼다"
```

### Task 3: 문서 상태

**Files:**
- Modify: `CLAUDE.md` (현재 상태 목록 끝)

- [ ] **Step 1: 현재 상태에 한 줄 추가**

"- 내려받기 페이지 새 디자인(feat/download-page, 2026-12-13): 제품 이름 없이 다시 만들었다. 설계 `docs/specs/2026-12-13-download-page-design.md`."

- [ ] **Step 2: Commit**

```bash
git add CLAUDE.md
git commit -m "docs: 현재 상태에 내려받기 페이지 새 디자인 추가"
```
