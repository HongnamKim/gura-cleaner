# 위험 실험 결과 (2026-12-06)

설계 문서 7장의 위험 중 더미로 확인할 수 있는 R3·R4·R5와 신뢰 설정 내보내기를 확인했다. 실험 스크립트는 `scripts/spike/risk-spike.sh`다. 실제 보안 프로그램과 공동인증서는 건드리지 않았다.

- 환경: macOS 27.2 (26B123), Apple Silicon, 터미널에서 실행
- 더미 서비스: `io.github.hongnamkim.guracleaner.spike` (`/bin/sleep 600`, `/Library/LaunchDaemons`)
- 더미 인증서: 자체 서명 루트 "GuraCleaner Spike CA" (O=GuraCleaner Spike, C=KR)

## R3: osascript 관리자 실행 — 정상

- `do shell script "/bin/sh " & quoted form of (item 1 of argv) with administrator privileges without altering line endings` 형식으로 비밀번호 창이 한 번 뜨고 스크립트가 root로 돈다.
- 출력 줄바꿈은 `\n`이다(`od -c`로 `\r` 없음 확인). `RESULT\t<n>\tok` / `RESULT\t<n>\tfail\t<msg>` 줄이 그대로 나온다.
- 취소하면 osascript는 exit 1, stderr는 `7:133: execution error: 사용자가 취소함. (-128)`이다. 메시지는 시스템 언어로 바뀌므로 **`(-128)`으로 판별한다.**
- osascript를 다시 부르면 비밀번호를 다시 묻는다(직전 인증을 재사용하지 않음).
- 서명 없는 앱·격리(quarantine) 상태에서의 동작은 Task 11에서 확인한다.

## R5: 시스템 키체인 인증서 삭제 — 삭제는 되지만 신뢰 설정은 root로 못 지움

- root 스크립트의 `security delete-certificate -Z <SHA1> /Library/Keychains/System.keychain`: **추가 확인 없이 성공.**
- root 스크립트의 `security remove-trusted-cert -d <pem>`: **실패.** `SecTrustSettingsRemoveTrustSettings: The authorization was denied since no user interaction was possible.` (`add-trusted-cert -d`도 같은 이유로 실패)
  - 권한 규칙 `com.apple.trust-settings.admin`은 "entitled(Apple 전용) 또는 authenticate-admin"이다. root라도 화면에 창을 띄울 수 없으면 통과하지 못한다.
  - `authenticate-admin`은 `timeout 0`이라 인증을 재사용하지 않는다. 신뢰가 걸린 인증서마다 창이 따로 뜬다.
- 사용자 세션에서 `security remove-trusted-cert -d <pem>`: macOS 자체 확인 창(관리자 비밀번호) 1회로 **성공.** 인증서가 어느 키체인에도 없어도(고아 항목) 지워진다.
  - 이미 없는 신뢰를 다시 지우면: `SecTrustSettingsRemoveTrustSettings: The specified item could not be found in the keychain.` exit 1, 창은 뜨지 않음.
  - 확인 창에서 취소하면: `…: The authorization was canceled by the user.` exit 1. `security` 도구의 메시지는 시스템 언어가 한국어여도 영어다.
- **인증서만 지우면 신뢰 항목이 남는다.** `trust-settings-export -d` 결과에는 SHA-1이 그대로 있고, `dump-trust-settings -d`와 키체인 접근에는 보이지 않는다. 같은 인증서가 다시 나타나면(재설치, 또는 서버가 인증서 체인에 끼워 보냄) 곧바로 신뢰된다.

**결정(사용자 확인):** 신뢰가 걸린 인증서가 있을 때만 macOS 확인 창을 인증서마다 먼저 띄워 신뢰를 지운다. 그다음 앱의 비밀번호 창(osascript)으로 나머지를 지운다. 첫 창에서 취소하면 아무것도 지우지 않는다. 신뢰 제거에 실패한 인증서는 지우지 않는다(숨은 신뢰 항목이 남지 않게).

## 신뢰 설정 내보내기 — 정상

- `security trust-settings-export -d <file>`(관리자 영역): 확인 창 없이 exit 0. plist의 `trustList` 키가 신뢰된 인증서의 SHA-1(대문자 16진수)이다.
- `security trust-settings-export <file>`(사용자 영역): 설정이 없어도 exit 0.
- 이 맥의 관리자 영역 신뢰 설정은 `ASTxLocalCA` 하나다. 이니텍·소프트포럼·한컴 인증서는 시스템 키체인에 있지만 신뢰 설정은 없다.

## launchctl bootout 메시지

- 이미 내려간 서비스(root, `system/<label>`): `Boot-out failed: 3: No such process`, exit 3.
- 없는 사용자 서비스(`gui/<uid>/<label>`): 같은 메시지. → 계획 Task 7 `bootout` 함수의 `*"No such process"*` 패턴과 일치한다. 추가할 패턴 없음.

## R4: 백그라운드 항목(BTM) 기록 — 남는다

- bootout과 plist 삭제 뒤에도 `sfltool dumpbtm`에 기록이 남는다: `Type: legacy daemon`, `Disposition: [enabled, allowed, notified]`, `URL: /Library/LaunchDaemons/io.github.hongnamkim.guracleaner.spike.plist`(이미 없는 파일), `Parent Identifier: Unknown Developer`.
- 개별 기록만 지우는 공식 방법은 없다. `sfltool resetbtm`은 다른 앱에도 영향을 주므로 쓰지 않는다(설계 7장).
- **남은 확인:** 재시동하면 정리되는지. 더미 기록을 일부러 남겨 두었으니 다음 재시동 뒤 `sfltool dumpbtm | grep guracleaner.spike`로 확인한다(Task 12).
