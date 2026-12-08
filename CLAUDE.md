# 구라청소기 — Claude 프로젝트 지침

이 파일은 매 세션 전문이 로드된다. 항상 적용되는 규칙만 둔다.

## 프로젝트

맥용 국내 금융·공공기관 보안 프로그램 제거기다. 대상은 은행·금융기관·공공기관 사이트가 필수로 설치하게 하는 프로그램 전체다(보안 프로그램이 아닌 조회·출력 도구 포함, 2026-12-08 결정). 윈도우용 구라제거기에 대한 오마주이며 원작자(BLUEnLIVE)와는 무관하다.

- 기술: Swift + SwiftUI 네이티브 앱(Swift Package 기반), macOS 13 이상, Apple 실리콘 전용(인텔 맥은 지원하지 않음, 2026-12-08 결정)
- 화면과 문서는 한국어로 쓴다.
- **설계 문서: `docs/specs/2026-12-06-gura-cleaner-design.md`** — 기능과 범위는 이 문서를 기준으로 판단한다. 문서와 다르게 가야 하면 먼저 사용자에게 묻는다.
- **삭제 범위 문서: `docs/removal-scope.md`** — 프로그램마다 지우는 것·남기는 것·안내만 하는 것. 제거 목록(`Catalog.swift`)을 고치는 작업마다 이 문서도 함께 고친다. 목록 값이 문서에 없으면 `CatalogTests`가 실패한다.

## 현재 상태

- 1차 버전 구현과 실제 맥 검증 완료(`docs/notes/2026-12-06-real-machine-verification.md`).
- 0.2.0: 인앱 업데이트·DMG 설치(`docs/notes/2026-12-06-update-verification.md`). 서명 키와 릴리스 절차는 `docs/notes/update-signing-key.md`.
- 2026-12-08 가상 맥 실측(`docs/notes/2026-12-08-vm-measurement.md`) 반영: CrossWeb EX·AnySign 목록 보강, 발급 인증서 서명 검증, 방화벽·프록시 예외 정리.
- 2026-12-08 실측한 5개 제품 목록 추가: Veraport G3, WizIN-Delfino G3, TouchEn nxKey(TouchEn EX·CrossEX Service는 별도 항목), nProtect Online Security V1, MaSafeViewer. 되돌릴 수 없는 설치 변경은 화면 안내만 한다. 가상 맥 검증 완료(실측 노트 12장).
- 0.3.0 릴리스(2026-12-08): 위 두 작업(방화벽·프록시 정리, 5개 제품)을 담았다.
- 목록 확장(feat/list-expansion-2): 홈택스·KB손보 설치 파일 실측으로 MagicLine4NX, RAON K, AhnLab Online Security 방화벽을 추가하고 IPinside를 보강했다(`docs/notes/2026-12-08-vm-measurement/hometax-batch.md`). 가상 맥 제거 검증 완료(검증 노트 묶음 10).
- 0.4.0 릴리스(2026-12-08): 위 목록 확장을 담았다.
- 목록 확장(feat/list-expansion-3): 하나은행 설치 파일 실측으로 KSCertRelay nx와 iSASService 추가, 둘 다 가상 맥 제거 검증 완료(`docs/notes/2026-12-08-vm-measurement/hana-batch.md`). 우리은행 ASTx로 설치 기록·에이전트 영역 보강(`woori-batch.md`).
- 0.5.0 릴리스(2026-12-08): 위 목록 확장과 범위 확대(필수 설치 프로그램 전체)를 담았다.
- 0.5.1 릴리스(2026-12-08): macOS 13의 방화벽 목록 형식 대응, Apple 실리콘 전용 빌드. macOS 13·15 가상 맥 검증(`docs/notes/2026-12-08-old-macos-check.md`).
- 목록 확장(feat/list-expansion-4): 유안타증권 설치 앱 화면 실측으로 SignKorea SKCertService 추가, 가상 맥 제거 검증 완료(`docs/notes/2026-12-08-vm-measurement/securities-batch.md`).
- 예전 판 비교(feat/list-expansion-4): 하나 기업·부산은행이 내려주는 예전 Veraport가 넣는 고정 루트 WIZVERA-CA-SHA2·127.0.0.1 인증서, 플러그인, 설치 기록 3개를 Veraport 항목에 추가, 가상 맥 제거 검증 완료(`docs/notes/2026-12-08-vm-measurement/old-versions.md`).
- 한국투자증권 Veraport 4.0.1.0(feat/list-expansion-4): 인증서 파일 폴더 `/Library/Application Support/wizvera/veraport` 추가, 가상 맥 제거 검증 완료(`securities-batch.md` 묶음 20).
- 0.6.0 릴리스(2026-12-08): 위 목록 확장(feat/list-expansion-4)을 담았다.
- 목록 확장(feat/list-expansion-5): 가상 맥 Safari WebDriver로 금융·공공 사이트를 훑어(`docs/notes/2026-12-08-vm-measurement/web-sweep.md`) KeySharp Biz(우리카드·국민연금 EDI)와 TouchEn nxFirewall(우체국예금)을 추가했다. TouchEn nxWeb 맥 파일은 서버에 없다(404).
- 0.7.0 릴리스(2026-12-09): 위 목록 확장(feat/list-expansion-5)을 담았다.
- 남은 일: 웹 방화벽이 명령줄 받기를 막아 못 본 파일(전자소송 AnySign4PC 1.1.5.3, 신한·광주 IniCertUtil, 현대해상 다이렉트)과 로그인 뒤 화면. 받으려면 소유자가 가상 맥 Safari로 직접 받는다.

## 안전 규칙 (예외 없음)

이 앱은 관리자 권한으로 파일을 지운다. 아래 규칙은 코드·테스트·실험 모두에 적용된다.

1. `~/Library/Preferences/NPKI`(공동인증서)는 어떤 경우에도 지우지 않는다. 코드의 금지 경로 목록으로도 막는다.
2. 내장 제거 목록의 정확한 경로만 지운다. 와일드카드, 패턴, 폴더 탐색으로 찾은 대상은 지우지 않는다.
3. 지울 대상은 앱에 내장된 데이터로만 정한다. 원격에서 받은 데이터로 정하지 않는다.
4. root로 실행하는 셸 스크립트에 들어가는 모든 값은 셸 인자 이스케이프를 거친다.
5. 인증서는 SHA-1 지문(고정 인증서) 또는 subject DN 전체 일치 + 자체 서명(맥마다 생성되는 인증서)으로만 매칭한다. 이렇게 찾은 CA가 발급한 인증서는 issuer DN이 그 CA와 같고, 같은 실행에서 찾은 그 CA의 공개키로 서명이 검증될 때만 함께 지운다. 이름만 보고 지우지 않는다.
6. 탐지·삭제 로직은 가짜 루트 폴더로 테스트한다. 개발 맥의 실제 시스템 파일을 지우는 실험은 사용자가 확인한 뒤에만 한다.

## 이름

- "구라제거기"는 BLUEnLIVE의 제품이다. 원조의 이름, 아이콘, 화면을 가져다 쓰지 않는다.
- README와 앱 정보 화면의 "원작자와 무관" 문구를 유지한다.
