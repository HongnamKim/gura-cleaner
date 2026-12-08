# 구라청소기 — 맥용 보안 프로그램 제거기 설계

- 작성일: 2026-12-06
- 상태: 승인됨 (2026-12-06)
- 표기: **[결정]** = 프로젝트 소유자가 정한 것, **[제안]** = 설계 작성자 판단(승인 시 함께 수용됨, 바꿀 수 있음), **[빌더]** = 만드는 사람이 정할 것
- 이 문서에서 "이 맥"은 설계할 때 조사한 개발자의 맥을 말한다.

## 1. 의도와 이유

국내 은행·공공기관 사이트를 쓰면 맥에 보안 프로그램(AhnLab Safe Transaction, CrossWeb EX, IPinside 등)이 깔린다. 이 프로그램들은 앱만 휴지통에 버려서는 지워지지 않는다. 시스템 폴더에 백그라운드 서비스를 등록하고, 브라우저 플러그인과 루트 인증서까지 남긴다. 윈도우에는 이를 한 번에 지워 주는 "구라제거기"(BLUEnLIVE)가 있지만, 맥에는 지금 관리되는 도구가 없다. 가장 가까운 MacSAFER는 터미널용 파이썬 도구이고 2019년 이후 업데이트가 없다.

- **[결정]** 목적은 두 가지다. 하나는 개발자 본인의 불편 해소, 다른 하나는 국내 맥 커뮤니티 배포다.
- 성공 기준: 맥에 익숙하지 않은 커뮤니티 사용자도 설명 글만 보고 내려받아 실행하고, 설치된 보안 프로그램을 흔적 없이 지울 수 있다.

## 2. 목표 / 비목표 / 반목표

### 목표 (1차 버전)
- 설치된 국내 보안 프로그램을 자동으로 찾아 목록으로 보여 준다.
- **[결정]** 대상은 은행·금융기관·공공기관 사이트를 쓸 때 필수로 깔아야 하는 프로그램이다. 보안 프로그램(키보드 보안, 인증서, 단말 정보 수집 등)뿐 아니라 조회(스크래핑)·출력 도구처럼 사이트가 설치를 요구하는 프로그램도 넣는다. 한 번 쓰고 다시 쓸 일이 거의 없는데 오래 남아 자원을 차지하기 때문이다(2026-12-08 소유자 결정). 이 문서에서 "보안 프로그램"은 이 범위 전체를 말한다.
- 사용자가 고른 프로그램의 모든 흔적을 지운다: 앱, launchd 서비스(LaunchDaemon/LaunchAgent), 실행 중인 프로세스, 지원 파일, 시스템 공용 위치의 브라우저 플러그인(`/Library/Internet Plug-Ins`), 키체인의 루트 인증서와 신뢰 설정, 설치 기록.
- **[결정]** 파일이 아닌 시스템 설정도 되돌린다: macOS 방화벽 앱 예외, 네트워크 서비스의 프록시 예외 항목. 이 앱의 목적은 보안 프로그램을 깔지 않았던 것처럼 되돌리는 것이다(2026-12-08 소유자 결정, 근거 `docs/notes/2026-12-08-vm-measurement.md`).
- 관리자 비밀번호는 앱이 한 번만 묻는다. 단, 신뢰 설정이 걸린 인증서를 지울 때는 그보다 먼저 macOS가 인증서마다 자체 확인 창을 띄운다(7장 5번 실험 결과, 사용자 확인).
- 항목별 성공/실패 결과를 보여 주고, 지운 뒤 다시 검사해서 남은 게 없는지 확인한다.
- 애플 서명 없이 배포할 수 있다.

### 비목표 (1차에서 하지 않음)
- **[결정]** 다시 깔렸을 때 알림, 주기적인 검사. 이후 기능으로 남긴다.
- **[결정]** 애플 서명·공증. Apple Developer Program 등록 후에 한다.
- **[제안]** 영어 화면. 대상이 국내 사용자이기 때문이다.
- **[제안]** 실행한 사용자 외의 다른 사용자 계정 홈 폴더 정리. 시스템 공용 위치(`/Library`, `/Applications`)와 실행한 사용자 홈만 다룬다.
- **[제안]** 브라우저 프로필 안의 흔적: Firefox 자체 인증서 저장소(`cert9.db`)와 Chrome/Firefox 프로필 속 확장 프로그램. 프로필 폴더는 사람마다 이름이 달라서, 이걸 찾으려면 "정확한 경로만 지운다"는 원칙에 예외가 필요하다. Firefox 인증서 저장소를 고치려면 Mozilla `certutil`을 앱에 같이 넣어야 하는 부담도 있다. 이 맥에는 Firefox가 없다. 1차에서는 제외하고, README에 "Firefox에는 흔적이 남을 수 있음"을 적는다. Chrome과 Safari는 macOS 키체인을 쓰므로 키체인 정리로 충분하다.

### 반목표 (기술적으로 돌아가도 이러면 실패)
- **공동인증서(`~/Library/Preferences/NPKI`) 같은 사용자 데이터를 지운다.** 이 폴더는 보안 프로그램과 같이 생기지만 사용자의 인증서다. 무슨 일이 있어도 건드리지 않는다.
- 내장 목록에 없는 파일을 지우거나, 와일드카드나 패턴으로 넓게 지운다.
- 사용자가 무엇이 지워질지 보기 전에 지운다.
- 원조 구라제거기의 공식 맥 버전으로 오해받는다. 이름, 아이콘, 소개 문구 모두 해당한다.
- 인터넷에서 받은 데이터로 지울 대상을 정한다.

## 3. 제약

- **서명 없음.** 첫 실행 때 Gatekeeper 경고가 뜬다. 최신 macOS는 우클릭 → 열기로도 넘어가지지 않아서, 사용자가 시스템 설정 → 개인정보 보호 및 보안에서 "그래도 열기"를 눌러야 한다. 배포 페이지에 그림 안내가 필요하다.
- **관리자 권한 필요.** `/Library/LaunchDaemons`, `/Applications`, 시스템 키체인은 root 권한으로만 수정할 수 있다. 서명이 없으면 SMAppService 같은 정식 권한 도우미를 쓸 수 없다.
- **원조 목록은 쓸 수 없음.** 구라제거기는 대상 목록을 공개하지 않는다. 변경 내역에서도 이름을 가리고, 라이선스나 재사용 조건도 없다. 게다가 윈도우 경로·레지스트리 기준이라 맥에는 쓸모가 없다. 맥 목록은 직접 조사해서 만든다.
- **[결정]** macOS 13(Ventura) 이상, Apple Silicon 전용(소유자 결정, 2026-12-08). 처음에는 구형 인텔 맥 사용자를 위해 유니버설 빌드를 제안했으나, 인텔 맥에서 확인할 방법이 없어 지원하지 않기로 했다. 0.5.0까지는 유니버설로 배포했고, 인텔 맥의 0.5.0 업데이터는 실행 파일에 지금 아키텍처가 없는 업데이트를 받지 않는다. macOS 13·15 확인은 `docs/notes/2026-12-08-old-macos-check.md`.

## 4. 검토한 방법

### 4.1 제거 목록 관리 — **[결정] A**
| 방법 | 장점 | 단점 |
|---|---|---|
| **A. 앱 안에 내장** (선택) | 사용자가 받은 앱이 지우는 대상이 절대 바뀌지 않아 안전하다. 서명 없는 앱이라 신뢰가 중요하다. | 새 프로그램에 대응하려면 앱 새 버전을 내야 한다. |
| B. 실행 시 GitHub에서 받아오기 | 앱 업데이트 없이 바로 대응한다. | 관리자 권한으로 지우는 앱이 원격 목록을 따르게 된다. 저장소가 털리면 사용자 맥의 임의 파일을 지울 수 있어서, 막으려면 목록 서명 검증이 필요하다. |

### 4.2 탐지 방식 — **[결정] 목록만 사용**
| 방법 | 장점 | 단점 |
|---|---|---|
| **목록만 사용** (선택) | 안전하고 단순하다. | 목록에 없는 새 프로그램은 보이지 않는다. 목록 관리자가 직접 찾아 추가해야 한다. |
| 의심 항목도 탐지해서 삭제 | 목록 업데이트 없이도 새 프로그램을 지운다. | 오탐으로 멀쩡한 걸 지울 수 있다. 예: 안랩 V3는 ASTx와 같은 개발자 ID다. 한컴오피스, 공동인증서 폴더도 위험하다. 찾은 항목이 맞더라도 그 프로그램의 나머지 파일과 인증서가 어디 있는지는 추측이다. |
| 혼합: 의심 항목은 표시와 제보만 | 새 프로그램을 사용자들이 대신 발견해 준다. | 회사 단서 목록, 제보 흐름, 예외 목록까지 만들어야 해서 1차 범위가 커진다. |

소유자는 의심 항목 탐지를 검토한 뒤, 1차는 단순하게 가기로 하고 목록만 쓰기로 했다.

### 4.3 관리자 권한 얻는 방법 — **[제안]** osascript
| 방법 | 판단 |
|---|---|
| **`osascript`의 `do shell script … with administrator privileges`** (선택) | 서명 없이 동작한다. macOS 기본 비밀번호 창이 한 번 뜬다. 생성한 셸 스크립트 하나를 root로 실행한다. |
| SMAppService 권한 도우미 | 서명(Developer ID)이 있어야 한다. 서명 후 전환을 고려한다. |
| AuthorizationExecuteWithPrivileges | 폐기된 API라서 쓰지 않는다. |

### 4.4 앱 기술 — **[제안]** Swift + SwiftUI
개발자의 기존 맥 앱과 같은 Swift Package 방식을 쓴다. Electron이나 Tauri는 이 용도에 비해 무겁고, 사용자 경험과도 맞지 않는다.

## 5. 정해진 설계

### 5.1 사용 흐름 — **[결정]** 원조처럼 "열어서 지우기"
1. 앱 실행 → 바로 자동 검사.
2. 찾은 프로그램 목록. 각 행에는 체크박스, 프로그램 이름, 만든 회사, 한 줄 설명(무슨 용도인지), 찾은 흔적 개수가 표시된다. 행을 펼치면 지울 경로·서비스·인증서 전체가 보인다.
3. 아무것도 없으면 "설치된 보안 프로그램이 없습니다"를 표시한다.
4. "선택한 프로그램 제거" → 지울 항목 요약 확인 → macOS 관리자 비밀번호 창.
5. 진행 상태 → 항목별 결과(성공 / 실패와 이유).
6. 끝나면 자동으로 다시 검사해서 남은 흔적을 표시한다.

```
┌──────────────────────────────────────────────┐
│ 구라청소기                        [다시 검사] │
│ 설치된 보안 프로그램 4개를 찾았습니다          │
├──────────────────────────────────────────────┤
│ [✓] AhnLab Safe Transaction   안랩    흔적 7 ▸│
│     키보드·화면 해킹 방지                      │
│ [✓] INISAFE CrossWeb EX       이니텍  흔적 5 ▸│
│ [✓] IPinside                  인터리젠 흔적 4 ▸│
│ [✓] SoftForum (AnySign)       소프트포럼 흔적 3▸│
├──────────────────────────────────────────────┤
│ 은행 업무 시 다시 설치될 수 있습니다           │
│                       [선택한 프로그램 제거]   │
└──────────────────────────────────────────────┘
```

- **[제안]** 찾은 프로그램은 기본으로 모두 체크한다. 대부분의 사용자는 전부 지우러 온다.
- **[제안]** 지운 파일은 휴지통에 넣지 않고 바로 삭제한다. root 소유 시스템 파일은 사용자 휴지통으로 옮기기 어렵고, 원조도 그렇게 동작한다. 확인 단계에서 "되돌릴 수 없음"을 명시한다.

### 5.2 제거 목록 데이터 — **[결정]** 앱에 내장
프로그램마다 다음 정보를 갖는다. 항목 구성은 **[제안]**이고, 형식(JSON 리소스 또는 Swift 코드)은 [빌더]가 정한다.
- 식별자, 표시 이름, 회사, 한 줄 설명
- 제거 대상
  - launchd 라벨과 plist 경로
  - 프로세스 이름 또는 실행 파일 경로
  - 파일/폴더 절대 경로. 사용자 홈은 `~`로 표기한다.
  - 인증서 매칭 정보(아래 5.2.1)
  - pkg 설치 기록 ID(있으면)
  - macOS 방화벽에 예외로 등록하는 앱의 정확한 경로(있으면)
  - 네트워크 서비스의 프록시 예외 목록에 넣는 정확한 값(있으면). 사용자가 직접 넣었을 수도 있는 값(`localhost`)은 "다른 흔적이 있을 때만"으로 표시한다.
- 화면 안내: 설치가 바꾼 것 중 파일을 지워서는 되돌릴 수 없는 것(기존 폴더의 소유자·권한 변경, 시스템 확장 등). **[결정]** 2026-12-08 소유자: 되돌리지 않고 검사 목록과 결과 화면에 안내만 한다.
- 탐지 규칙: 제거 대상 중 하나라도 실제로 있으면 "설치됨"으로 본다. 단, "다른 흔적이 있을 때만" 표시한 값과 앱이 볼 수 없는 위치의 경로(5.3)만으로는 설치됨으로 보지 않는다.

#### 5.2.1 인증서 매칭 — **[제안]**
일부 루트 인증서는 설치할 때 맥마다 새로 만들어진다. 이 맥의 `ASTxLocalCA`는 2026-12-02, `INTEREZEN CA`는 2026-11-25에 발급됐다(5.5). 이런 인증서는 SHA-1 지문이 맥마다 달라서 지문을 앱에 미리 넣어 둘 수 없다. 그래서 매칭 규칙을 이렇게 정한다.
- **고정 인증서**(모든 맥에서 같은 것: Softforum, Hancom Secure, Hancom With, ASTxRoot2, iniLINE CrossEX RootCA2, Dreamsecurity ROOT CA, RAON K CA, IPinside 예전 인증서 둘)는 SHA-1 지문으로 매칭한다.
- **맥마다 생성되는 인증서**(ASTx, IPinside, CrossWeb EX, Veraport, Delfino, CrossEX Service, nProtect)는 **subject 전체(DN 모든 필드)가 정확히 일치하고, 자체 서명(subject = issuer)인 경우에만** 매칭한다. CN 이름 하나만 보고 지우지 않는다.
- 찾는 위치는 시스템 키체인과 로그인 키체인이다. 해당 인증서의 신뢰 설정도 관리자/사용자 영역 모두에서 지운다. 신뢰 설정은 root 스크립트로 지울 수 없어서(7장 5번) 앱이 Security API로 직접 지우고, 이때 macOS가 확인 창을 띄운다. 신뢰 제거에 실패하면 그 인증서는 지우지 않는다. 인증서만 지우면 신뢰 항목이 숨은 채 남아, 같은 인증서가 다시 나타날 때 곧바로 신뢰되기 때문이다. 같은 라벨의 개인 키는 1차 버전에서 지우지 않는다. 라벨만 보고 지우게 되어, 지문이나 DN 전체 일치로만 매칭한다는 위 규칙(프로젝트 안전 규칙 5)과 맞지 않기 때문이다. 이 맥에서는 발견되지 않았다.
- 이 CA가 발급한 하위 인증서(흔히 `localhost`, `127.0.0.1`)는 **issuer DN이 위 CA와 정확히 일치하고, 같은 실행에서 찾은 그 CA의 공개키로 서명이 검증될 때만** 지운다(**[결정]** 2026-12-08 소유자, 프로젝트 안전 규칙 5). 같은 DN의 다른 키로 만든 인증서는 지우지 않는다. 서명 검증은 신뢰 평가를 쓰지 않고 공개키로 직접 한다. 하위 인증서 자신에게 걸린 신뢰 설정만으로 평가가 통과할 수 있기 때문이다. 이름이 `localhost`라는 이유만으로는 지우지 않는다. 이 맥의 시스템 키체인에는 Initech CA가 발급한 `localhost` 인증서가 있고, issuer DN이 일치하므로 함께 지운다(5.5). 같은 키체인의 자체 서명 `localhost` 인증서는 위 CA들과 무관하므로 그대로 둔다.
- 다른 제거 대상과 마찬가지로, 매칭된 인증서는 지우기 전에 목록을 펼치면 이름과 발급일이 보인다.

### 5.3 안전장치 — **[제안]**
- 지우는 대상은 **내장 목록의 정확한 경로만**이다. 와일드카드는 쓰지 않는다.
- 금지 경로 목록을 코드에 넣어 두고, 목록 데이터에 실수가 있어도 지워지지 않게 한다. 대상: `~/Library/Preferences/NPKI`, `/`, `/Applications`, `/Library`, `/System`, 사용자 홈 자체, `/usr` 등.
- 실제 존재하는 항목만 화면에 보여 주고, 그것만 지운다. 예외: root 홈(`/private/var/root`, 권한 750)처럼 사용자 권한으로 실행하는 앱이 볼 수 없는 위치의 목록 경로는, 같은 프로그램의 다른 흔적이 있을 때만 "미리 확인할 수 없음, 있으면 지움"으로 보여 주고 지운다. 다시 검사로도 확인할 수 없으므로 결과는 그 삭제 단계의 성공 여부로 정한다.
- root로 실행하는 스크립트에는 경로를 셸 인자 이스케이프를 거쳐서만 넣는다.

### 5.4 제거 순서 — **[제안]**
먼저 선택한 모든 인증서의 신뢰 설정을 지운다(macOS 확인 창, 인증서마다). 첫 확인 창에서 취소하면 아무것도 지우지 않는다. 두 번째 이후 창에서 취소하면 그 전에 지운 신뢰 설정만 지워진 채 남고, 파일과 인증서는 지우지 않는다. 그다음 프로그램마다 다음 순서로 진행한다.
1. launchd 서비스 내리기: 시스템 서비스는 `launchctl bootout system/<label>`, 사용자 서비스는 `launchctl bootout gui/<uid>/<label>`.
2. 남은 프로세스 종료.
3. 방화벽 앱 예외 제거(`socketfilterfw --remove <정확한 앱 경로>`).
4. 파일·폴더 삭제(plist 포함).
5. 키체인의 인증서 삭제.
6. pkg 설치 기록 제거(`pkgutil --forget`).

모든 프로그램이 끝난 뒤 프록시 예외를 네트워크 서비스마다 한 번 다시 쓴다(`networksetup -setproxybypassdomains`). ASTx 데몬은 실행될 때 목록을 다시 쓰므로 서비스를 내린 뒤에 해야 한다. 새 목록은 찾은 때의 목록에서 공백으로 합쳐진 항목을 나누고(Veraport가 설치할 때 기존 항목을 한 문자열로 합친다), 고른 프로그램들의 내장 값만 뺀 것이다(**[결정]** 2026-12-08 소유자). 여러 프로그램이 같은 서비스에 값을 넣었어도 한 번만 쓴다.

전부 끝나면 다시 검사해서 결과를 만든다. 한 항목이 실패해도 나머지는 계속 진행한다.

#### 5.4.1 결과 상태 — **[제안]**
root 셸 스크립트로 완전히 지울 수 없는 흔적이 있을 수 있다. 예를 들어 시스템 확장(System Extension)이나 커널 확장은 `rm`으로 꺼지지 않는다. 그래서 항목별 결과는 네 가지다.
- **삭제됨**
- **실패**: 이유를 함께 보여 준다.
- **재시동 후 정리됨**: 재시동을 권하는 안내를 띄운다. 재시동을 강제하지는 않는다.
- **직접 조치 필요**: 시스템 설정의 어디서 무엇을 끄는지 단계별로 안내한다.

이 맥의 4개 프로그램에서는 시스템 확장도 커널 확장도 발견되지 않았다. 가상 맥 실측(2026-12-08)에서 TouchEn nxKey의 커널 확장 `/Library/Extensions/TKVHD.kext`는 적재되지 않은 상태라 파일로 지운다. nProtect의 시스템 확장은 활성화되지 않았고, "직접 조치 필요"는 지금 목록의 화면 안내(5.2)로 대신한다. ASTx의 백그라운드 항목 `com.astx.firewall.*`는 일반 launchd 서비스(LaunchDaemon/Agent)의 기록이다. 따라서 1차 지원 대상은 "삭제됨/실패"만으로 처리될 가능성이 높다. 위의 나머지 두 상태는 목록을 확장하다 그런 프로그램을 만났을 때를 위한 것이다.

### 5.5 처음 지원할 프로그램 — 이 맥에서 실제로 확인한 흔적

| 프로그램 | 확인된 흔적 |
|---|---|
| AhnLab Safe Transaction (ASTx) | `/Applications/AhnLab/ASTx`, `/Library/LaunchDaemons/com.ahnlab.astxd.plist`, `/Library/LaunchAgents/com.ahnlab.astxagent.plist`, `/Library/Application Support/AhnLab/ASTx`, `~/Library/Application Support/AhnLab/ASTx`(상위 `AhnLab` 폴더는 다른 안랩 제품과 함께 쓰므로 지우지 않는다. 아래 ASTx 폴더 상세 참고), 실행 중 프로세스 `astxAgent`와 `astxd`(아래 launchd 상세 참고), 인증서 `ASTxLocalCA`(시스템 전체 신뢰로 설정됨), 백그라운드 항목 `com.astx.firewall.*` |
| INISAFE CrossWeb EX (이니텍) | `/Applications/CrossWebEX`(빈 폴더로 남아 있음), `/Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist`(대상 앱이 지워져 깨진 심볼릭 링크로 남아 있음), `/Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin`, `/Library/Internet Plug-Ins/npinilinecrosswebex.plugin`, 인증서 `Initech Root Authority - CrossWeb EX`와 이 CA가 발급한 `localhost` 인증서 |
| IPinside (인터리젠) | `/Applications/IPinside.app`(데몬 실행 파일 `Contents/MacOS/NWSDaemon` 포함), `/Library/LaunchDaemons/com.interezen.nwsdaemon.plist`, 인증서 `INTEREZEN CA` |
| SoftForum / AnySign 계열 | `/Applications/SoftForum`(빈 폴더로 남아 있음), 인증서 `Softforum Application Root Authority`, `Hancom Secure Root Authority`(한컴이 소프트포럼을 인수했음 — 연결 여부 확인 필요) |

launchd 상세(구현 계획 작성 시 추가 확인, 2026-12-06):
- `com.ahnlab.astxd.plist`의 Label은 `com.astx.firewall.Daemon`(system), `com.ahnlab.astxagent.plist`의 Label은 `com.astx.firewall.Agent`(사용자 세션)다. 파일 이름과 Label이 다르다.
- 프로세스 목록의 `/tmp/astxd`는 실제 파일이 아니라 `/Applications/AhnLab/ASTx/astxd`가 실행 인자로 붙인 이름이다.
- ASTx는 plist가 `/Applications/AhnLab/ASTx/tmp/` 안에 있는 system 서비스 `com.ahnlab.astx.astxUpdate`도 등록한다.

ASTx 폴더 상세(공식 설치 파일 확인, 2026-12-07):
- 1차 버전은 이 맥에서 본 상위 폴더 `/Applications/AhnLab`, `/Library/Application Support/ahnlab`, `~/Library/Application Support/AhnLab`를 통째로 지웠다. 이 폴더들은 다른 안랩 제품과 함께 쓴다. 0.2.0까지의 이 동작은 V3 같은 다른 안랩 제품의 파일까지 지울 수 있었다.
- 확인한 파일: `http://safetx.ahnlab.com/master/mac/astx.dmg` 안의 `ASTx.pkg`(Developer ID Installer: AhnLab, INC. (G99MLRF664), 공증됨, 2026-11-26 서명). 설치하지 않고 `pkgutil --expand`로 풀어 읽기만 했다.
- `/Applications` 아래 설치 파일 293개는 모두 `AhnLab/ASTx` 안에 있다. 설치 스크립트가 만드는 `tmp`와 `localcert`도 그 안이다.
- `Application Support` 폴더는 설치 뒤 ASTx 프로그램이 만든다. astxd·astxAgent·astxStatus에 적힌 경로는 `/Library/Application Support/AhnLab/ASTx`(로그, 피싱 방지 설정)와 사용자 홈의 `Library/Application Support/AhnLab/ASTx`뿐이다.
- 같은 설치본의 안랩 공용 보고 도구(AhnReportLauncher, ahnrpt)에는 `/Library/Application Support/ahnlab` 아래 `v3mac`, `v3es`, `v3is`, `v365`, `epp`, `edr`, `EPrM`, `apcagent` 등 다른 제품 폴더와 숨은 폴더 `.{0D02314D-EC55-4D53-95FD-41183118B518}`(공용 `common.air`)가 적혀 있다. 숨은 폴더도 공용으로 보고 지우지 않는다.
- ASTx를 지운 뒤에는 비었을 수 있는 상위 폴더 `AhnLab`이 남는다. 다른 제품 것일 수 있어 그대로 둔다.
- 설치 기록 ID: 하위 패키지 3개 `com.ahnlab.astxagent.pkg`(LaunchAgent), `com.ahnlab.astxd.pkg`(LaunchDaemon), `com.ahnlab.astx.AhnLab.pkg`(앱 폴더). 이 맥에는 기록이 없었지만, 공식 설치 파일로 설치하면 남는다. 정확한 ID로만 찾고 지운다(`pkgutil --forget`).

인증서 상세(5.2.1 매칭 규칙의 근거):

| 인증서 | 발급일 | 종류 |
|---|---|---|
| `ASTxLocalCA` (O=AhnLab ASTx) | 2026-12-02 | 맥마다 생성. 시스템 전체 신뢰로 설정됨 |
| `ASTxRoot2` | — | 예전 ASTx의 공용 루트. 고정. SHA-1 `E6:E5:C1:EB:1E:19:E4:F8:9A:0C:37:DD:CD:A5:0C:8B:6E:DD:DD:8F`. 이 맥에는 없었다. 지금 ASTx 실행 파일(astxd, astxAgent, astxUninstall)이 이 지문으로 지우는 것을 공식 설치 파일에서 확인했다(2026-12-07) |
| `INTEREZEN CA` | 2026-11-25 | 맥마다 생성으로 추정 |
| `Initech Root Authority - CrossWeb EX` | 2024-12-02 | 설치마다 생성(설치 파일의 `CertGen`이 만든다. 2026-12-08 가상 맥 두 대에서 지문이 서로 달랐다). 이 맥의 SHA-1은 `D7:E9:EC:DC:DD:80:92:E4:40:09:BB:94:63:9B:AC:AF:59:BB:2F:45`. DN 전체(`CN=Initech Root Authority - CrossWeb EX, OU=PKI_DEV, O=INITECH, C=kr`) + 자체 서명으로 찾는다 |
| `localhost` (O=INITECH, OU=PKI_DEV) | 2024-12-02 | 위 Initech CA가 발급한 하위 인증서. SHA-1 `39:3E:15:05:9B:4C:27:14:F2:E8:57:3F:1D:9A:47:C4:5B:E8:7F:14`. issuer DN 일치로 함께 지운다 |
| `Softforum Application Root Authority` | 2015-05-07 | 고정. SHA-1 `62:49:E1:6C:CB:A1:F2:07:70:CF:86:EF:C5:94:50:12:40:57:45:58` |
| `Hancom Secure Root Authority` | 2016-04-19 | 고정. SHA-1 `05:7B:95:35:B8:C2:D1:65:D6:50:51:D0:12:28:CA:CA:4E:35:BC:36` |
| `Hancom With Root Authority` | — | 지금 AnySign4PC(1.1.5.3)가 넣는 루트. 고정(가상 맥 설치 두 번 모두 같은 지문). SHA-1 `D4:E0:67:B2:94:4B:7E:09:8A:5A:7B:4A:BC:AD:E9:5B:47:05:43:5A` |

같은 시스템 키체인에 있는 자체 서명 `localhost` 인증서(CN=localhost만 있음)는 위 CA들과 무관하므로 그대로 둔다.

"맥마다 생성"은 발급일이 설치일과 겹친다는 데서 나온 추정이다. 다른 맥 한 대에서 지문을 비교해 확정한다 [빌더].

코드 서명 개발자 ID(참고): 안랩 `G99MLRF664`(ASTx), 인터리젠 `BQNTQCRV77`(IPinside), 이니텍 `BN4D26VM76`(CrossWeb EX 플러그인).

가상 맥 실측으로 보강한 흔적(2026-12-08, `docs/notes/2026-12-08-vm-measurement.md`):
- CrossWeb EX: `/Library/Application Support/iniLINE/CrossWebEX`, `/Library/Application Support/iniLINE/CrossEX/crosswebex`(상위 `CrossEX`는 TouchEn nxKey와 함께 쓰므로 지우지 않는다), `/Library/Frameworks/CrossWebEXFramework.framework`, Chrome·Firefox 네이티브 메시징 등록 파일, root 홈의 `Library/Preferences/initech.INISAFECrossWebEXSvc.plist`, 설치 기록 `kr.co.initech.pkg.CrossWebEX`. launchd Label과 프로세스 경로도 확인했다.
- AnySign: LaunchDaemon `com.softforum.anysign`, 프로세스 `/Applications/SoftForum/AnySign4PC.app/Contents/MacOS/AnySign.ex`, 인증서 `Hancom With Root Authority`, root 홈의 `.AnySign4PC`와 `.npki_pkcs11.cnf`, 설치 기록 `com.softforum.anysign4pc`, 프록시 예외 `localhost`(다른 흔적이 있을 때만). root 홈의 `.softforum/certstorage`에는 인증서와 개인키가 있어 지우지 않는다.
- ASTx: 방화벽 앱 예외 `/Applications/AhnLab/ASTx/astxAgent.app`, 프록시 예외 `lx.astxsvc.com`. 제작사 제거 앱도 둘 다 지운다.
- IPinside: 프록시 예외 `127.0.0.1:21300`(이 맥에 남아 있던 값. 설치 파일은 아직 측정하지 못했다).

가상 맥 실측으로 추가한 프로그램(2026-12-08): Veraport G3, WizIN-Delfino G3(위즈베라), TouchEn nxKey(라온시큐어), nProtect Online Security V1(잉카인터넷), MaSafeViewer(마크애니). TouchEn nxKey 설치 파일이 함께 까는 TouchEn EX와 CrossEX Service는 다른 TouchEn nx 제품도 쓰고 제작사 제거 앱도 따로 있어 별도 항목으로 나눴다. 같은 날 홈택스 설치 안내 페이지의 설치 파일로 MagicLine4NX(드림시큐리티)와 RAON K(라온위즈)를 추가하고, IPinside를 설치 파일 기준으로 보강했다(설치 기록, 프록시 예외 `127.0.0.1:21400`, 예전 데몬과 예전 인증서). 예전 증권·보험 사이트의 AhnLab Online Security 방화벽(2017년판)도 지금 macOS에 설치되고 데몬이 돌아서 넣었다. 홈택스의 NTS 모듈 둘(2017년판)은 지금 macOS에 설치되지 않아 넣지 않았다. 하나은행 설치 페이지의 설치 파일로 KSCertRelay nx(라온시큐어)를 추가했다. 함께 설치되는 CrossEX Service와 TouchEn EX는 기존 항목으로 잡힌다. 범위를 넓힌 결정(2장)에 따라 기업뱅킹 조회 도구 iSASService(쿠콘)도 넣었다. 설치 때 넣는 로그인 항목은 화면 안내로 둔다. 우리은행 ASTx 설치 파일(2022판)로 ASTx의 설치 기록 하나와, 명령줄 설치 때 시스템 영역에 올라가는 에이전트를 보강했다. 프로그램별로 지우는 것과 남기는 것은 `docs/removal-scope.md`에 둔다. 목록을 고치면 이 문서도 고친다(테스트로 확인).

이 맥의 pkg 설치 기록에는 위 프로그램이 하나도 없다. 그래서 설치 기록만으로는 탐지할 수 없고, 경로 기반으로 탐지해야 한다.

**[빌더]** 목록 확장: TouchEn nxWeb 등(XecureWeb 맥판은 배포가 끝나 AnySign4PC로 바뀌었다) 주요 은행·공공기관이 맥에서 요구하는 프로그램을 조사해 추가한다. 출처는 은행·정부24·홈택스의 "Mac 보안 프로그램 설치" 안내 페이지와 실제 설치 결과다. 실제로 설치해 보고 흔적을 기록하는 방식을 권장한다.

### 5.6 배포
- **[결정]** GitHub 공개 저장소(`HongnamKim/gura-cleaner`)로 처음부터 공개한다.
- **[제안]** GitHub Releases에 zip(또는 dmg) 업로드, 커뮤니티 글에서 링크.
- **[제안]** 소스 공개(MIT 라이선스). 서명 없이 root 권한으로 파일을 지우는 앱이라, 코드와 제거 목록을 누구나 볼 수 있어야 믿고 쓸 수 있다. 목록 추가 요청도 GitHub 이슈로 받는다.
- **[제안]** 한국어 README: 지원 프로그램 목록, "그래도 열기" 그림 안내, 은행 업무 시 다시 설치된다는 안내, 원작자와 무관하다는 문구(5.7).

### 5.7 이름 — **[결정]** 구라청소기
- 한글 이름 **구라청소기**, 부제 "맥용 보안 프로그램 제거기". 영문은 `gura-cleaner`(저장소), `GuraCleaner`(앱 내부 식별자).
- 윈도우용 구라제거기에 대한 오마주다. "제거기" 대신 "청소기"를 써서 다른 제품임을 드러낸다.
- 원작자(BLUEnLIVE)의 맥 버전으로 오해받지 않도록:
  - README 맨 위와 앱 정보 화면에 "구라제거기에 대한 오마주이며 원작자와 무관합니다"를 적는다.
  - 아이콘과 화면 디자인은 원조와 다르게 만든다.
  - 배포 전에 원작자에게 알리는 메일을 보낼지는 소유자가 정한다.
- 앱 이름과 번들 ID는 한 곳에서만 바꾸면 되게 만든다.

## 6. 빌더에게 맡기는 것
- 프로젝트 구조(SwiftPM 기반 .app 빌드 방식), 화면 세부 디자인, 아이콘.
- 제거 목록 확장 조사(5.5).
- 테스트 방식. 예: 실제 파일 시스템 대신 가짜 루트 폴더로 탐지·삭제 로직 검증.
- 결과 로그 저장 여부와 위치.

## 7. 먼저 확인해야 할 위험 (구현 초기에 짧게 실험)
1. **macOS 앱 관리 권한(App Management).** Ventura 이후 다른 회사의 앱 번들을 지우거나 수정하면 막힐 수 있다. root로 실행해도 마찬가지인지 실험하고, 막히면 사용자에게 권한을 켜 달라고 안내하는 화면이 필요하다.
2. **ASTx 자기 보호.** 프로세스를 죽였을 때 다시 살아나거나 삭제를 막는지 확인한다.
3. **서명 없는 앱에서 osascript 관리자 비밀번호 창이 정상 동작하는지.** quarantine 상태 포함.
4. **백그라운드 항목(BTM) 기록.** plist를 지운 뒤 시스템 설정 → 로그인 항목에 흔적이 남는지 확인한다. 전체 초기화(`sfltool resetbtm`)는 다른 앱에도 영향을 주므로 쓰지 않는다.
5. **시스템 키체인 인증서 삭제가 root 스크립트에서 추가 확인 없이 되는지.** → 결과(2026-12-06): 인증서 삭제는 되지만 관리자 영역 신뢰 설정 제거는 root로 안 된다. macOS 확인 창이 필요하다. 3번은 터미널에서 정상, 4번은 기록이 남는다(재시동 후 재확인). 자세한 내용은 `docs/notes/2026-12-06-risk-spike.md`.

## 8. 이후 기능 (1차 이후)
- 다시 설치되면 알림, 주기적 검사(메뉴 막대 상주).
- 애플 서명·공증, 정식 권한 도우미로 전환.
- 새 버전 알림.
