# 옛 macOS에서 구라청소기 확인 (2026-12-08 저녁)

앱의 최소 버전은 macOS 13이지만, 그때까지 실제로 돌려 본 것은 macOS 27.2뿐이었다. Tart의 Cirrus Labs 이미지로 macOS 13과 15 가상 맥을 띄워 확인했다.

- 이미지: `macos-ventura-vanilla:13.6`(실제 13.7.4, 22H420), `macos-sequoia-vanilla:15.7.7`(24G720). Apple 실리콘(arm64)만 확인했다. 인텔 맥은 확인하지 못했다
- 방법: `tools/oldos-check.sh`. 앱이 읽는 시스템 명령 출력을 기록하고, 우리은행 ASTx(`astx.dmg`, 2022-01 서명)를 명령줄로 설치한 뒤, 사용자가 구라청소기로 지우고, 남은 것을 기록한다
- ASTx를 고른 이유: 방화벽 예외, 프록시 예외, 시스템·사용자 서비스, 고정 루트 인증서, 설치 기록이 한 번에 생긴다
- 공동인증서 폴더(`~/Library/Preferences/NPKI`)에 시험 파일을 넣어 두고 지운 뒤에도 남는지 봤다

## 찾은 문제: macOS 13의 방화벽 목록 형식

`socketfilterfw --listapps` 출력이 버전마다 다르다(`cat -vet`으로 본 것).

```
macOS 13.7.4                                   macOS 15.7.7, 27.2
ALF: total number of apps = 1 $                Total number of apps = 8 $
$                                              ...
1 :  /Applications/AhnLab/ASTx/astxAgent.app $ 8 : /Applications/AhnLab/ASTx/astxAgent.app $
 ^I ( Allow incoming connections ) $                        (Allow incoming connections)$
```

- macOS 13은 번호 뒤 콜론 다음에 공백이 두 칸이다. 0.5.0은 한 칸만 받아서 경로 앞에 공백이 붙은 채로 읽었고(`[ /Applications/…]`), 목록 값과 맞지 않아 **방화벽 예외를 찾지 못하고 남겼다**
- macOS 13은 예외가 하나도 없으면 아무것도 출력하지 않는다(27.2는 머리글을 낸다). 읽는 쪽에는 영향이 없다
- 수정: 콜론 뒤 공백을 한 칸 이상 받는다(`FirewallOutputParser`). 13 출력으로 실패하는 테스트를 먼저 썼다
- macOS 14는 확인하지 않았다. 수정한 코드는 두 형식을 모두 읽는다

### 알아 둘 한계(원래 있던 것)
- macOS 13의 `--listapps`는 경로가 없어진 앱을 목록에서 숨기지만 개수에는 센다. 0.5.0으로 지운 뒤 `com.apple.alf.plist`에는 ASTx 에이전트 항목(`com.ahnlab.safetransaction.Agent`)이 남아 있었는데 목록에는 보이지 않았다
- macOS 13의 `socketfilterfw --remove`는 앱 파일이 없으면 "The file path you specified does not exist"로 거절한다. 구라청소기는 방화벽 예외를 앱 폴더보다 먼저 지우므로 문제가 없지만, 사용자가 앱을 먼저 휴지통에 버렸다면 이 예외는 찾지도 빼지도 못한다

## 그 밖의 출력은 같았다
- `launchctl bootout`(없는 서비스): 13·15 모두 `Boot-out failed: 3: No such process`. 스크립트가 성공으로 보는 문구다
- `launchctl print`(없는 서비스): 13·15 모두 종료 코드 113
- 프록시 예외, 시스템 키체인, 설치 기록 출력은 앱이 쓰는 방식으로 그대로 읽혔다

## ASTx 설치에서 본 차이
- 설치 파일에 아키텍처 표시가 없어 Apple 실리콘에서는 로제타가 있어야 설치된다. 로제타가 없는 13 가상 맥에서는 "can't be installed on this computer"로 실패했다. 시험용 가상 맥에만 로제타를 설치했다(소유자 승인)
- macOS 13에서는 명령줄 설치에서도 ASTxRoot2의 관리자 신뢰 설정이 생겼다(15·27.2에서는 생기지 않음). 구라청소기가 신뢰 설정까지 지웠다

## 결과

| 실행 | 앱 | 결과 |
|---|---|---|
| macOS 13.7.4 (`gg-os13`) | 0.5.0 릴리스 | 방화벽 예외만 남음. 나머지(앱 폴더, 서비스 2개, 프록시 4곳, 인증서와 신뢰 설정, 설치 기록 4개, 프로세스 2개)는 지워짐 |
| macOS 15.7.7 (`gg-os15`) | 수정본 | 지운 뒤 상태가 설치 전과 같음. 다른 것은 공용 `/Applications/AhnLab` 폴더뿐(의도대로 남김) |
| macOS 13.7.4 (`gg-os13b`) | 수정본 | 지운 뒤 상태가 설치 전과 같음. 방화벽 목록도 비었다. 다른 것은 `/Applications/AhnLab`뿐 |

세 실행 모두 공동인증서 폴더의 시험 파일은 그대로였다. 원본 기록은 `~/gura-vm-research/runs/{gg-os13,gg-os15,gg-os13b}/`에 있다.
