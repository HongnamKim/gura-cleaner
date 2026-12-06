# 실제 맥 제거 검증 결과 (2026-12-06)

개발 맥에 설치된 보안 프로그램 4종(ASTx, CrossWeb EX, IPinside, SoftForum)을 구라청소기로 실제로 지웠다. 설계 문서 7장의 R1·R2·R4를 확인했다. 사용자가 동의한 뒤 진행했다(CLAUDE.md 안전 규칙 6).

- 환경: macOS 27.2, Apple Silicon
- 앱: `scripts/build-app.sh`로 만든 `build/구라청소기.app`(커밋 7d99b14, 유니버설, ad-hoc 서명)
- 실행: 4종을 모두 선택하고 제거했다. macOS 신뢰 설정 확인 창 1번(ASTxLocalCA), 앱 비밀번호 창 1번에 비밀번호를 입력했다.

## 지우기 전 계획 (읽기 전용으로 미리 확인)

실제 검사 결과로 만든 제거 계획을 실행하지 않고 글자로만 출력해 확인했다. 26단계였다.

- 서비스 중지 5: `system/com.astx.firewall.Daemon`, `gui/501/com.astx.firewall.Agent`, `system/com.ahnlab.astx.astxUpdate`, `gui/501/com.initech.INISAFECrossWebEXSvc`, `system/com.interezen.nwsdaemon`
- 프로세스 종료 2: astxd, astxAgent (실행 파일 경로를 `lsof`로 다시 확인한 뒤 종료)
- 경로 삭제 12: 내장 목록의 정확한 경로만 (`rm -rfx`)
- 신뢰 설정 제거 1: ASTxLocalCA (관리자 영역)
- 인증서 삭제 6 (시스템 키체인): ASTxLocalCA, Initech Root Authority - CrossWeb EX, Initech이 발급한 `localhost`, INTEREZEN CA, Softforum Application Root Authority, Hancom Secure Root Authority
- 공동인증서(NPKI)와 자체 서명 `localhost` 인증서 2개는 계획에 없었다.

## 결과

| 확인 | 지우기 전 | 지운 뒤 |
|---|---|---|
| 앱 결과 화면 | — | "모두 지웠습니다" |
| "확인" 뒤 다시 검사 | 4개 | "설치된 보안 프로그램이 없습니다" |
| NPKI 지문(파일 2개) | `e965f4ef…` | `e965f4ef…` (같음) |
| 경로 12개 | 있음 | 모두 없음 |
| 시스템 키체인 인증서 | 위 6개 포함 9종 라벨 | 6개 삭제. 자체 서명 `localhost` 2개(B9A6…, 0489…)는 남음 |
| 관리자 신뢰 목록 | ASTxLocalCA(86F6…2D93) 1개 | 비어 있음 |
| launchd 서비스 | ASTx·IPinside 항목 다수 | 없음 |
| 프로세스 | astxd, astxAgent | 없음 |
| BTM 기록 | ASTx·IPinside 기록 | 없음 |
| 설치 기록(pkgutil) | 없음 | 없음 |
| 남은 임시 스크립트 | — | 없음 |

## 위험 항목

- **R1 앱 관리 권한:** 발생하지 않았다. 권한 창이 뜨지 않았고 `/Applications` 아래 폴더도 "Operation not permitted" 없이 지워졌다. 권한 켜기 안내 화면은 만들지 않는다. 다른 macOS 버전이나 설정에서 생기면 그때 대응한다.
- **R2 ASTx 자기 보호(되살아남):** 발생하지 않았다. 지운 뒤 몇 분이 지나도 astx 프로세스가 다시 뜨지 않았다.
- **R4 BTM 기록:** 남지 않았다. ASTx·IPinside의 BTM 기록이 제거 직후 사라졌다. 위험 실험 때 일부러 남긴 더미 기록(17:32)도 재시동 없이 19:17에 이미 사라져 있었다. BTM이 plist가 없어진 오래된 기록을 스스로 정리하는 것으로 보인다. `sfltool resetbtm`은 계속 쓰지 않는다.

## 함께 확인한 것 (Task 10·11)

- 확인 창과 비밀번호 창에서 "취소"하면 아무것도 지우지 않고 목록으로 돌아왔다. 취소 뒤 신뢰 설정, 인증서, 파일이 그대로인 것을 확인했다.
- 격리 속성을 붙인 zip(다운로드한 파일 흉내)을 풀어 열면 Gatekeeper 경고가 뜬다. 시스템 설정 → 개인정보 보호 및 보안 → "그래도 열기"로 열렸고, 서명 없는 격리 앱에서도 비밀번호 창이 정상으로 떴다(R3).

## 소요 시간

제거 자체의 시간은 따로 재지 않았다. 앱을 띄운 19:49부터 사용자가 완료를 알릴 때까지 14분 이내였고, 대부분은 사용자의 확인과 비밀번호 입력 시간이다.

## 은행 업무

지운 프로그램은 은행 사이트에 접속하면 다시 설치하라고 나온다. 다시 설치하면 구라청소기로 다시 지울 수 있다.
