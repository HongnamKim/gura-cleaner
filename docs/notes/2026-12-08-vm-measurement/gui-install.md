# 묶음 1: 화면 설치기 실측 (2026-12-08 오전, gg-gui = gg-base 복제, 한 가상 맥에 차례로 설치)
설치 파일 6개 SHA-256 은 밤사이 측정본과 같음(downloads.txt). 사용자가 가상 맥 창에서 Install 과 비밀번호(admin)를 입력.

## 관리자 신뢰 — 6개 모두 생김 (SSH 설치에서는 모두 실패했던 단계)
| 제품 | 신뢰가 걸린 인증서 SHA-1 | 종류 |
|---|---|---|
| ASTx | C83990CB9A3CC21269A0BD07A07BE56639420B39 | ASTxLocalCA (trustRoot) |
| CrossWeb EX | 1195A004725FB0B2EBCF1BDCB3D488F98731622D, DD4D211AD065DC1734D36CED9119C34CA8726621 | Initech Root CA (trustRoot) + localhost leaf (결과 2 = trustAsRoot) |
| AnySign | D4E067B2944B7E098A5A7B4ABCADE95B4705435A | Hancom With Root Authority (고정, trustRoot) |
| Veraport | 4BF45227E8E92BF54AE7156E1A47EBB2118E2A53, 80A5CDD27D2FD6CC5CEDDD53CA167779C4A655B1 | VERAPORT-CA + 127.0.0.1 leaf (trustAsRoot) |
| Delfino | 3E55E280DF27F95B263B333F1153127E1F82F0E3, 9F2A27D58A86835B67C131405728816D8E5492B0 | DELFINO-CA + 127.0.0.1 leaf (trustAsRoot) |
| TouchEn nxKey | 81540FCC017E052762DEB3AF6CAF7F0913CE76E8 | iniLINE CrossEXService RootCA (trustRoot) |
- 신뢰 추가마다 authd 에 com.apple.trust-settings.admin 승인 기록. 설치 비밀번호와 별도로 신뢰 비밀번호 창이 뜸(제품당 1~2번).
- 사용자 신뢰(user)는 6개 모두 없음.
- 생성형 인증서 SHA-1 이 밤사이 측정본과 다름(예상대로 설치마다 생성). AnySign 만 같은 값.

## 밤사이 SSH 측정과 달라진 점
- ASTx astxcfg.dat 가 root 홈이 아니라 /Users/admin/Library/Application Support/AhnLab/ASTx 에 생김 → root 홈 사본은 SSH 설치 탓. 숨은 폴더 ahnlab/.{0D02314D-…} 는 화면 설치에서도 생김. 방화벽 예외(astxAgent.app, Allow incoming)도 같음.

## 새로 본 것: Veraport 가 다른 제품의 프록시 예외까지 한 덩어리로 합침
설치 전:  0 *.local / 1 169.254/16 / 2 lx.astxsvc.com / 3 localhost
설치 후:  0 "*.local 169.254/16 lx.astxsvc.com localhost" / 1 127.0.0.1:16105
→ Veraport 뒤에 깔린 맥에서는 lx.astxsvc.com 이 독립 항목이 아니게 되어, 정확한 값 하나를 빼는 방식(D1 제안)으로는 못 찾음. 기본 항목 *.local, 169.254/16 도 공백 합쳐진 한 문자열이 되어 사실상 작동하지 않음.
