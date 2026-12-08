# 국내 은행 개인 인터넷뱅킹이 맥(Safari·Chrome) 사용자에게 설치를 요구하는 보안 프로그램 (2026년 12월 기준 조사)

조사일: 2026-12-07. 방법: 웹 검색과 페이지 조회만 했다. 설치 파일은 받지도 실행하지도 않았다.
주의: 은행 안내 페이지의 지원 OS 표는 상당수가 낡았다(예: "OS X 10.6 ~ 10.13"). 그래서 표에 맥이 있다고 지금 맥에서 설치를 요구한다는 뜻은 아니다. 여러 은행 페이지는 JS로 그려지거나 403을 돌려줘서 일부 내용은 검색 결과 요약으로만 확인했다. 그런 항목에는 "(검색 요약)"이라고 표시했다.
카탈로그에 이미 있는 제품: AhnLab Safe Transaction(ASTx), INISAFE CrossWeb EX, IPinside, SoftForum/AnySign 계열(XecureWeb·AnySign4PC 포함으로 가정).

## 1. 은행별로 맥 사용자에게 안내하는 보안 프로그램과 필수/선택 구분

### Takeaway
- 거의 모든 은행이 위즈베라 Veraport를 통합설치기로 쓴다.
- 카탈로그에 없는 제품 가운데 맥 설치 근거가 확인된 것은 다음과 같다.
  - **위즈베라 Veraport**, **위즈베라 WizIN-Delfino G3**(KB·하나·IBK·새마을금고, `delfino-g3.pkg`)
  - **라온시큐어 TouchEn nxKey**(IBK에 맥용 `TouchEn nxKey.pkg` 안내가 있다. 다만 대다수 은행은 맥에서 가상키보드로 대체한다.)
  - **마크애니 ePageSAFER**(하나 기업, 우리), **쿠콘 i-SAS**(하나 기업)
  - **이니라인 CrossWarpEX**(블로그 근거), **잉카인터넷 nProtect Online Security**(맥에서는 카드 결제 근거만 있다)
- 2026년 4월 보도 기준으로 하나·신한·농협·수협·부산·경남·전북·광주·제주 9곳은 설치해야 인터넷뱅킹을 쓸 수 있다. 국민·iM·제일·산업·기업 5곳은 설치 없이 쓸 수 있고, 우리는 일부 서비스만 무설치로 된다.

### Cited Findings

#### 업계 전반 (2026)
- 한겨레(2026-04-14)는 은행별 현황을 이렇게 보도했다.
  - "국민·아이엠(iM)·제일·산업·기업은행 등 5곳은 별도의 프로그램을 설치하지 않아도 이용이 가능하다."
  - "우리은행은 일부 서비스만 가능하고"
  - "하나·신한·농협·수협·부산·경남·전북·광주·제주은행 등은 보안 프로그램을 설치해야 이용할 수 있다."
  - 자료 출처와 조사 시점, 조사 대상 수는 기사에 없다. — [한겨레 via Daum](https://v.daum.net/v/20260414154127678?f=p)
- 2026-10-22 국정감사 보도(손명수 의원 자료)에 따르면 "국내 시중·지방·특수·인터넷은행 19곳 가운데 17곳이 보안프로그램 설치를 권장"한다. 그중 "9곳은 … '무설치 뱅킹'을 지원하지 않았다." 은행 이름은 기사에 없다. — [딜사이트 2026-10-22](https://dealsite.co.kr/articles/171164)
- 동아일보 단독(2026-10-23)은 "은행 9곳, 안깔면 인터넷뱅킹 못해"라는 제목으로 같은 자료를 다뤘다. 본문은 인코딩이 깨져 읽지 못했다. 검색 요약에는 "한 은행은 많게는 6개까지 보안프로그램을 설치해야" 한다는 내용이 있다. — [네이트/동아일보](https://m.news.nate.com/view/20261023n00389) (검색 요약)
- 같은 국감 보도에 따르면 KISA에 2025년 3월부터 2026년 8월까지 AnySign에서 정보 노출과 임의 코드 실행 등 취약점 10건이 신고됐다. — [딜사이트](https://dealsite.co.kr/articles/171164) (검색 요약)
- 2023-01 커뮤니티 정리표(국민·신한·하나·우리·기업·농협·산업·제일·씨티)에 나온 제품: AhnLab Safe Transaction, WizIn-Delfino G3, INISAFE CrossWeb EX, INISAFE MoaSign S, TouchEn nxKey, IPinside LWS, AnySign, ASTx, NOS, nProtect Online, APS Engine. 표가 깨져 은행별 대응은 복원하지 못했고, OS도 명시돼 있지 않다(윈도 기준으로 보임). — [에펨코리아 2023-01-25](https://www.fmkorea.com/5432332438)

#### KB국민은행 (개인)
- 무설치 지원:
  - "2015.9.1부터 … 보안프로그램 설치없이도 인터넷뱅킹 거래를 지원하였고, 현재 멀티OS/모든 브라우저 환경에서도 동일하게 지원합니다."
  - 예외는 "단, 보안카드 또는 이용PC지정서비스(로그수집기)사용자는 설치가 필요합니다."
  - OTP 사용자에게는 "Ahnlab Safe Transaction 프로그램을 자율적으로 선택 설치"하게 한다.
  - 출처: [KB 보안센터 C040629](https://obank.kbstar.com/quics?page=C040629)
- 제품 구성(같은 페이지):
  - AhnLab Safe Transaction(안랩)
  - WizIN-Delfino G3(설치형)와 G4(무설치형)(위즈베라)
  - 자동설치기 Veraport
  - 예전 제품인 SoftCamp Secure KeyStroke, nProtect-Netizen, nProtect-SecuLog는 ASTx로 바뀌었다.
  - 출처: [KB C040629](https://obank.kbstar.com/quics?page=C040629)
- 맥 관련:
  - 키보드보안은 "맥(Mac)/리눅스 계열은 지원되지 않아 마우스입력기(가상키보드) 사용 필요"하다.
  - 로그수집기(이용PC지정)는 "윈도우OS에서 맥/리눅스 계열까지 확대되었고, 모든 OS/브라우저를 지원합니다."
  - 출처: [KB C040629](https://obank.kbstar.com/quics?page=C040629)
- ASTx의 맥 지원 범위:
  - "맥(Mac) 및 리눅스(Linux)에서는 개인방화벽 및 단말정보 수집 기능만 작동"한다. "피싱/파밍 차단, 백신 등이 미지원"이다.
  - 같은 페이지의 지원표에는 Mac OS X 10.7~10.11만 있다(낡은 표). — [KB C040641](https://obank.kbstar.com/quics?page=C040641)
- 통합설치관리자(NonActiveX) 페이지:
  - WizIN-Delfino G3/G2(위즈베라)는 "운영체제 : 윈도우, 맥, 리눅스"이다.
  - ASTx는 "윈도우(맥/리눅스 : 개인방화벽, 단말환경수집만 지원)"이다.
  - 출처: [KB C040531](https://obank.kbstar.com/quics?page=C040531)
- 오래된 개인 후기(날짜 미확인)에 따르면 맥에서 KB 통합설치 프로그램을 실행하면 다음이 설치되고, 키보드 보안은 맥에서 미지원이었다. — [blackturtle2.net](https://blackturtle2.net/711452) (검색 요약, 오래된 글)
  - KB 통합설치 프로그램
  - 공인인증서 보안 프로그램
  - 개인 PC 방화벽
  - 로그 수집기

#### 신한은행 (개인)
- 한겨레(2026-04)는 "설치해야 이용" 은행으로 분류했다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 개인 인터넷뱅킹(bank.shinhan.com)의 설치 목록 페이지는 JS로 그려져 직접 확인하지 못했다.
- 신한은행이 운영하는 국민주택채권포털의 보안프로그램 설치 페이지에 나온 목록은 다음과 같다. — [ebond.shinhan.com](https://ebond.shinhan.com/sw/programSetGuide.html)
  - INISAFE CrossWeb(이니텍, 필수)
  - AhnLab Safe Transaction(안철수연구소, 필수, 윈도·macOS 설치 파일 제공)
  - TouchEnKey(라온시큐어, 필수): "Windows 외의 OS는 가상키보드만 지원"
- 신한의 맥 설치 안내서("보안프로그램설치안내 (Mac OS/Chrome)")에는 "astx.dmg를 더블클릭하면 ASTx.pkg 파일을 찾을 수 있습니다"라는 문장이 있다. — [MacSettingGuide.pdf](https://ebond.shinhan.com/images/file/MacSettingGuide.pdf) (검색 요약. PDF 본문은 추출하지 못했다.)
- 2026-11 개인 블로그에 따르면 맥에서 신한 공동인증서 오류가 반복돼 금융인증서로 바꿔 썼다. 설치 프로그램 목록은 없다. — [sigrid-life.com 2026-11-09](https://sigrid-life.com/macbook-internet-banking-certificate/)

#### 하나은행 (개인)
- 한겨레(2026-04)는 "설치해야 이용" 은행으로 분류했다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 개인 보안프로그램 설치 페이지 목록은 다음과 같다. 맥에 대한 언급은 없고, 윈도 기본에 Ubuntu/Fedora용 다운로드만 있다. — [kebhana.com installSecurityModule](https://www.kebhana.com/common/installSecurityModule.jsp)
  - 필수: TouchEn nxKey with E2E 브라우저 확장, Interezen IPinsideLWS(PC정보수집)
  - 선택: TouchEnNxKey with E2E(키보드보안), WizIN-Delfino G3(공인인증서 보안), Veraport(통합설치)
- 기업뱅킹 페이지의 지원표는 아래 "개인 vs 기업" 항목에 정리했다. 맥 표기가 있는 제품은 IPinsideLWS(필수, OS X 10.7.4 이상), Delfino G3(OS X 10.6~10.13), ePageSAFER(Mac 10.10 이상), COOCON i-SAS(OS X 10.6 이상), Veraport(OS X 10.6~10.13)이다. — [biz.kebhana.com](https://biz.kebhana.com/common/rebuild/installSecurityModule.jsp)
- 하나 안내에는 "로컬 네트워크 액세스 차단되면 PC정보수집 프로그램 설치 여부를 확인할 수 없습니다"라는 주의가 있다. — [하나은행 페이지들](https://www.kebhana.com/common/installSecurityModule.jsp) (검색 요약)

#### 우리은행 (개인)
- 한겨레(2026-04)에 따르면 "일부 서비스만" 무설치로 된다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 프로그램설치 통합 안내의 목록은 다음과 같다. 이 페이지에는 맥 언급이 없다. — [우리 CQSCT0089](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0089)
  - 필수: Veraport(통합설치관리), XecureWeb(공동인증서 보안), TouchEnkey(키보드 보안), "Aosmqr"와 "Netizen"(개인PC방화벽), IPinsideLWS(보안로그)
  - 추가: FWGrid(그리드), Report Designer(레포팅), ePageSAFER(위변조방지), SGXaccx(통합자산관리). 웹표준기술이 적용되지 않은 환경용이다.
- 개인PC방화벽 맥OS 삭제 안내에는 "현재 맥OS에서 지원가능한 개인방화벽 프로그램이 없습니다."라고 나온다. — [우리 CQSCT0078](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0078)
- 맥OS 전용 안내 페이지가 있는 프로그램:
  - VeraPort 삭제: Finder → 응용프로그램 → VeraPort → `Uninstaller.app` 실행 → 관리자 암호 입력 — [CQSCT0065](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0065)
  - 공동인증서 보안 설치: 수동설치 파일 다운로드 후 관리자 암호로 설치. 맥OS 삭제 안내도 따로 있다(CQSCT0072). — [CQSCT0069](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0069)
  - 보안로그(IPinside) 설치: `IPinsideAgent.pkg`를 설치한다. PC-Agent와 Plugin으로 나뉘고, Plugin 설치 위치는 "시스템 권한이 필요한 위치"다. — [CQSCT0085](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0085)
  - 위변조방지 프로그램 설치: 다운로드 후 관리자 암호로 설치한다. 맥OS 삭제 안내는 없다. — [CQSCT0099](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0099)
- 맥 문제해결 블로그(2026-04-15)는 우리은행을 "한컴시큐어 계열"로 소개한다. 키체인의 `Hancom Secure Root Authority` 인증서를 "항상 신뢰"로 바꾸라고 안내한다. — [익스트림 매뉴얼](https://extrememanual.net/59812)

#### NH농협은행 (개인)
- 한겨레(2026-04)는 "설치해야 이용" 은행으로 분류했다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- "농협인터넷뱅킹의 안전한 이용을 위한 필수 보안프로그램" 목록은 다음과 같다. — [농협 help_guide2](https://banking.nonghyup.com/help_guide2.html?idx=1&idx2=5)
  - Veraport(통합설치)
  - INISAFE CrossWeb EX(이니텍)
  - AhnLab Safe Transaction(개인PC방화벽)
  - TouchEn nxKey(라온시큐어)
  - INISAFE Sandbox(웹페이지 변조 방지)
- 같은 페이지에 따르면 맥과 리눅스, 가상화 환경에서는 "계좌번호, 계좌비밀번호, 이체금액 등 … 물리키보드 입력이 불가하여 마우스입력기(가상키보드)를 이용해야 합니다." — [농협 help_guide2](https://banking.nonghyup.com/help_guide2.html?idx=1&idx2=5)
- 농협 FAQ에 나온 포트: ASTx 55920, Veraport 16105, 이니텍 모듈 4441(윈도10 Edge 전용). — [농협 FAQ](https://banking.nonghyup.com/faq.html)
- 여성신문(2026-01-24)에 따르면 농협은행은 맥OS 최소 지원 요건을 "10.15 이상"으로 안내한다. 지역 농·축협(상호금융)은 "맥OS 환경에서 이용이 가능하다"고 밝혔다. — [여성신문](https://www.womennews.co.kr/news/articleView.html?idxno=272620)
- 검색 요약에 따르면 농협 안내가 맥 Safari의 설치 반복 문제를 인정하고 "문제 해소 시까지 Chrome 브라우저를 이용"하라고 권하며, 맥용 모듈로 "ASTx-mac"을 언급한다. 원문 페이지는 직접 확인하지 못했다. — [rotcha.kr 블로그](https://rotcha.kr/entry/%EB%A7%A5%EB%B6%81-%EB%86%8D%ED%98%91%EB%B1%85%ED%82%B9-%EB%B3%B4%EC%95%88%ED%94%84%EB%A1%9C%EA%B7%B8%EB%9E%A8-%EC%84%A4%EC%B9%98-%EC%98%A4%EB%A5%98-%ED%95%B4%EA%B2%B0%ED%95%98%EA%B8%B0) (검색 요약)
- 농협카드 결제의 키보드보안은 nProtect Online Security(잉카인터넷)다. 맥 해결 글은 키체인의 `INCA Internet Co., Ltd. G3` 인증서를 신뢰하라고 안내한다. — [농협카드](https://card.nonghyup.com/servlet/IpCoB014S.act) (검색 요약); [익스트림 매뉴얼](https://extrememanual.net/59812)

#### IBK기업은행 (개인)
- 한겨레(2026-04)는 무설치 가능 5곳에 넣었다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 개인 프로그램통합설치 페이지 — [IBK install_vp](https://mybank.ibk.co.kr/uib/jsp/common/install_vp.jsp?P_name=IPinsideLWS&url=https%3A%2F%2Fmybank.ibk.co.kr%2Fuib%2Fjsp%2Fguest%2Fmain%2Fp_certi_oneID_login.jsp%3FchkMenuId%3DY)
  - 필수 4종:
    - Veraport: 개별 설치하면 필요 없다.
    - WizIN-Delfino G3: "뱅크사인, 브라우저인증서로 이용하는 경우에는 필수 프로그램이 아닙니다"
    - Interezen IPinsideLWS: "단말기지정서비스 가입 없이 브라우저인증서와 OTP발생기로 이용하는 경우에는 필수 프로그램이 아닙니다"
    - nProtect Online(개인방화벽): 예외 문구가 없다.
  - 선택: Key# nxWireless(인증서 이동), Printmade(웹프린팅), TouchEn nxKey with E2E(키보드보안), APS Engine(피싱/파밍 방지)
  - 키보드보안: "MacOS 11.2.4 이상은 지원하지 않습니다. 마우스 입력기(가상키보드)를 이용해주시기 바랍니다." 이미 설치했으면 Finder → 응용프로그램에서 지우라고 안내한다.
- 키보드보안 설치안내(MAC): "TouchEn nxKey.pkg을 더블 클릭하여 실행"한다. — [IBK CGUD204004](https://mybank.ibk.co.kr/uib/jsp/guest/gud/CGUD204004_i_01.jsp)

#### SC제일은행 (개인)
- 한겨레(2026-04)는 무설치 가능 5곳에 넣었다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 오픈뱅킹 보안프로그램 설치 페이지 — [open.standardchartered.co.kr](https://open.standardchartered.co.kr/service/programInstall)
  - 4종: 통합설치 프로그램, 공동인증서 보안, PC방화벽/키보드보안, IP추적 프로그램. 제품명과 제조사는 표시되지 않았다.
  - 헤더 이미지 대체문구는 "윈도우, 매킨토시, 리눅스 … 사파리, 크롬 … 지원"이다.
  - IP추적 프로그램은 "별도의 보안 소프트웨어를 설치할 필요 없이 특정 웹페이지에 접속하는 것으로" 동작한다고 설명한다.
- PC보안프로그램 페이지는 통합설치기로 VeraPort V3를 안내한다. 지원 환경 표기는 Windows XP~10(검색 요약)이고, 다른 요약에는 Mac OS X 10.6~10.10이 나온다. 둘 다 낡은 표다. — [SC PcsecurityProgram8](https://www.standardchartered.co.kr/np/kr/cms/cm/cc/PcsecurityProgram8.jsp) (검색 요약)

#### 한국씨티은행 (개인)
- 소비자금융 철수:
  - 2021년 10월에 단계적 폐지를 결정했고, 2022년 2월에 신규 계약을 중단했다.
  - 인터넷·모바일뱅킹과 고객센터는 기존 고객용으로 유지한다. 자체 ATM은 전면 중단됐고, 개인 영업점은 거점 6곳만 남았다.
  - 개인신용대출 만기연장은 2026년 말까지 가능하다.
  - 출처: [딜사이트 2026-12-02](https://dealsite.co.kr/articles/173691) (검색 요약), [딜사이트](https://dealsite.co.kr/articles/168739) (검색 요약)
- 보안센터 페이지는 403으로 직접 확인하지 못했다. 검색 요약에 따르면 VeraPort를 "씨티에서 제공하는 보안프로그램을 한번에 다운받기 위한 프로그램"으로 안내하고, 카드 보안 페이지는 맥 사용자에게 화면 키패드를 쓰라고 안내한다. — [citibank.co.kr CusSecnCnts0100](https://www.citibank.co.kr/kr/CusSecnCnts0100.act) (검색 요약)
- 한국씨티은행이 구버전 TouchEn nxKey를 배포한 사례가 있다. 2023년경 분석이다. — [KoreaSecurityApps Veraport 문서](https://github.com/alanleedev/KoreaSecurityApps/blob/main/05_wizvera_veraport.md) (검색 요약)

#### 카카오뱅크·토스뱅크·케이뱅크
- 케이뱅크는 2023-03-28에 개인 PC 온라인뱅킹을 종료했다. "웹을 통한 기업 뱅킹 서비스는 지속"된다. 이로써 인터넷전문은행 3사 중 개인 PC뱅킹을 운영하는 곳은 없다. 카카오·토스의 PC 지원은 상품안내, 고객센터, 대출서류 제출 같은 일부 업무에 그친다. — [CEO스코어데일리 2023-03-07](https://ceoscoredaily.com/page/view/2023030715354665620) (검색 요약), [메트로서울](https://www.metroseoul.co.kr/article/20230227500489) (검색 요약)

#### BNK부산은행
- 한겨레(2026-04)는 "설치해야 이용" 은행으로 분류했다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 통합설치안내 페이지:
  - VeraPort(㈜위즈베라)를 쓰고, "인터넷뱅킹 서비스를 위해서는 부산은행에서 제공하는 보안프로그램을 설치하셔야 합니다."라고 안내한다.
  - 맥 지원 표기는 "OS X 10.6 ~ 10.8"(매우 낡음)이고, 맥용 .pkg를 1개 제공한다.
  - 하위 분류는 공동인증서보안, 개인PC방화벽, 키보드보안인데 제품명은 페이지에 없다.
  - 출처: [부산은행 BHPCSC354003004](https://www.busanbank.co.kr/ib20/mnu/BHPCSC354003004)

#### BNK경남은행
- 한겨레(2026-04)는 "설치해야 이용" 은행으로 분류했다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 보안프로그램 안내 페이지:
  - VeraPort(위즈베라)를 쓰고, macOS를 "OS X 10.6 ~ 13"으로 표기하며 "Mac VeraPort 다운로드" 링크를 둔다.
  - 하위 모듈 탭은 인증서보안, 웹암호화, 개인방화벽, 키보드보안, 보안로그인데 제품명은 없다.
  - 출처: [경남은행 BHPSRC030100000](https://www.knbank.co.kr/ib20/mnu/BHPSRC030100000)

#### iM뱅크(대구)
- "현재 Mac OS는 보안프로그램 설치가 불필요하므로, 무설치뱅킹 로그인 후 거래 부탁드립니다." — [iM뱅크 보안프로그램설치](https://banking.imbank.co.kr/com_ebz_setup.act) (검색 요약. 직접 조회하면 빈 페이지가 나왔다.)
- 한겨레(2026-04)는 무설치 가능 5곳에 넣었다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)

#### 광주은행
- 한겨레(2026-04)는 "설치해야 이용" 은행으로 분류했다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 여성신문(2026-01-24)에 따르면 고객센터는 "맥 운용체계에서는 보안 프로그램 설치 및 구동 과정에 제약이 있어 은행거래가 불가능하다"고 답했다. 은행 측은 "맥OS에 대한 인터넷뱅킹 서비스 개선은 논의돼 왔으나" 시점은 미정이라고 했다. — [여성신문](https://www.womennews.co.kr/news/articleView.html?idxno=272620)
- 통합설치 페이지 목록은 다음과 같다. OS 언급은 없다. — [광주은행 CMMUTIL010111](https://www.kjbank.com/ib20/mnu/CMMUTIL010111?P_name=IPinsideLWS)
  - 필수: VeraPort, INISAFE CrossWeb EX, AhnLab Safe Transaction, IPinside(단말기정보수집)
  - 필수 표시 없음: Key# nxWireless, TrustCertificate(문서위변조방지)

#### 전북은행
- 한겨레(2026-04)는 "설치해야 이용" 은행으로 분류했다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 보안 프로그램 페이지 목록은 다음과 같다. 모든 OS 표기가 윈도뿐이고 맥 언급은 없다. — [전북은행 SOLUTION_NOX](https://ibs.jbbank.co.kr/SOLUTION_NOX.act)
  - 필수: AnySign4PC(한컴시큐어), TouchEn nxKey(라온시큐어), nProtect Online Security(잉카인터넷), IPinside(인터리젠)
  - 선택: SmartAIB4PC(기웅정보통신, 스크래핑)
  - 별도: WebSAFER(마크애니)

#### 제주은행
- 한겨레(2026-04)는 "설치해야 이용" 은행으로 분류했다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 보안프로그램 설치 페이지에는 공동인증서 보안, 키보드 보안, 단말지정PC서비스가 있다. 직접 조회는 DNS 오류로 실패했다. — [제주은행 MNU00279](https://open.e-jejubank.com/ib20/mnu/MNU00279) (검색 요약)

#### 수협은행
- 한겨레(2026-04)는 "설치해야 이용" 은행으로 분류했다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)
- 보안프로그램 설치안내 — [수협 PBM01668](https://suhyup-bank.com/ib20/mnu/PBM01668)
  - 통합설치기는 Veraport G3이고, 구성은 키보드보안, PC정보수집, 웹방화벽, 위변조방지, 파밍방지 5종이다.
  - 맥 표기는 Mac OS X 10.6~10.11(낡은 표)이다. "Veraport-g3.pkg를 클릭하여 프로그램 설치를 시작"한다.
  - 삭제는 Finder → 응용프로그램 → Veraport 폴더 → Uninstaller로 한다.
- 검색 결과 URL의 파라미터 `P_name=INISAFEWebEX`(개인), `P_name=IPinside`(기업)로 보아 INISAFE Web EX와 IPinside를 쓰는 것으로 보인다. — [수협 PBM00712](https://www.suhyup-bank.com/ib20/mnu/PBM00712?P_name=INISAFEWebEX), [수협 기업 CBM01667](https://biz.suhyup-bank.com/ib20/mnu/CBM01667?P_name=IPinside) (URL만 확인)

#### 새마을금고
- "보안프로그램설치안내" 페이지 — [mgcheck.kfcc.co.kr](https://mgcheck.kfcc.co.kr/cmn/guid/cmnSecuInst.do)
  - 인증서 보안 Wizvera-Delfino(위즈베라)와 개인PC 보안 AhnLab-ASTx(안랩), 2종이고 둘 다 필수로 안내한다.
  - 맥: "다운로드한 delfino-g3.pkg를 클릭하여 설치"하고, ASTx는 "MAC용 다운로드"를 제공한다.
  - ASTx 삭제: "Finder -> 응용 프로그램 -> AhnLab -> ASTx 폴더를 선택한 후" Uninstaller를 실행한다.
  - mgcheck 서브도메인이 개인 인터넷뱅킹과 같은 설치 세트를 쓰는지는 확인하지 못했다.
- 기업뱅킹 안내:
  - 개인PC보안 문의처는 안랩이다.
  - "Chrome 141 / Edge 141 이후" 권한을 허용하지 않으면 보안프로그램이 미설치로 인식된다.
  - 출처: [biz.kfcc.co.kr](https://biz.kfcc.co.kr/ib20/mnu/CIB000000000233) (검색 요약)

#### 신협
- 블로그들에 따르면 통합설치 하나로 키보드보안과 개인PC방화벽이 함께 설치된다. 제품명은 없다. — [it.krnows.com 등](https://it.krnows.com/1604) (검색 요약)
- 기업뱅킹 보안프로그램 안내 URL에 `P_name=ASTx`가 있다. 페이지 본문은 비어서 읽지 못했다. — [bizbank.cu.co.kr](https://bizbank.cu.co.kr/sct/EI_SCT040101_01?P_name=ASTx)

#### 우체국
- 보안프로그램 조치안내에 나온 제품은 다음과 같다. 맥 언급은 없다. — [epostbank LNCTSP01AS](https://www.epostbank.go.kr/LNCTSP01AS.do), [LNCTSP0300](https://epostbank.go.kr/LNCTSP0300.do)
  - TouchEnNxKey(라온시큐어 문의처, 버전 1.0.0.75)
  - TouchEn PC보안 확장(Edge·Chrome)
  - nProtect Online Security V1.0(PFS, 개인방화벽)
- 로그인하면 "보안프로그램 통합설치 화면으로 연동"된다. — [epostbank](https://www.epostbank.go.kr/LNCTSP01AS.do) (검색 요약)

#### KDB산업은행
- 한겨레(2026-04)는 무설치 가능 5곳("산업")에 넣었다. — [한겨레](https://v.daum.net/v/20260414154127678?f=p)

#### 맥 설치 흔적 (블로그와 도구 근거)
- 맥 해결 글(2026-04-15, macOS Sequoia·Tahoe에서 시험)이 정리한 제품과 위치: — [익스트림 매뉴얼](https://extrememanual.net/59812)
  - TouchEn nxKey(라온시큐어): `localhost:16100`, `/Applications/raonk/`
  - IPinside LWS Agent(인터리젠): `localhost:21300`, `/Applications/IPinside.app`
  - Veraport(위즈베라): `localhost:16106`, `/Applications/Veraport/`
  - CrossWarpEX(이니라인): `/Applications/CrossWarpEX/`
  - "백그라운드에서 허용" 항목: TouchEn, IPinside, Veraport, AhnLab, INCA Internet, Wizvera
  - Chrome 확장 "TouchEn PC보안"
- 맥 보안프로그램 켜기·끄기 도구가 다루는 제품은 다음과 같다. ASTx의 서비스 레이블은 `com.astx.firewall.Agent`와 `com.astx.firewall.Daemon`이다. — [GitHub vedihi326/banksec](https://github.com/vedihi326/banksec)
  - AhnLab Safe Transaction, TouchEn nxKey, IPinside, nProtect Online Security, Delfino, AnySign, CrossEX/INISAFE CrossWeb EX, MarkAny ePageSAFER
  - 업체 키워드에 라온시큐어, 위즈베라, 인터리젠, 이니텍, 소프트포럼, 마크애니, 드림시큐리티가 들어 있다.
- 맥에 설치된 Delfino 앱의 정체와 삭제 방법을 다룬 글이 있다. 직접 조회하지는 않았다. — [익스트림 매뉴얼 55037](https://extrememanual.net/55037)

### Inferences
- **카탈로그 후보(맥 근거 강함)**:
  1. 위즈베라 **Veraport**: KB·하나·우리·농협·IBK·SC·씨티·부산·경남·광주·수협·신한(기업)이 통합설치기로 쓴다. 맥 경로는 `/Applications/Veraport`이고 안에 `Uninstaller.app`이 있다.
  2. 위즈베라 **WizIN-Delfino G3**: KB·하나·IBK·새마을금고가 쓴다. `delfino-g3.pkg`로 설치한다.
  3. 라온시큐어 **TouchEn nxKey**와 TouchEn PC보안 브라우저 확장: IBK에 맥 .pkg 안내가 있고, 블로그 근거로 `/Applications/raonk/`에 설치된다.
- **카탈로그 후보(맥 근거 중간)**:
  - 마크애니 **ePageSAFER**: 하나 기업 Mac 10.10+, 우리 위변조방지 맥 설치안내, banksec 예시에 나온다.
  - 쿠콘 **i-SAS**: 하나 기업 Mac OS X 10.6+.
  - 이니라인 **CrossWarpEX**: 블로그 경로만 있다.
  - 잉카인터넷 **nProtect Online Security**: 맥에서는 농협카드 결제 근거와 키체인 인증서만 있다. IBK·전북·우체국 은행 사이트의 맥 지원은 확인하지 못했다.
- 윈도 전용으로 보이는 제품(카탈로그 불필요 추정):
  - SoftCamp 웹표준 보안패키지, KSCertRelayNX, OZ Report: 하나 기업 표에 "Mac 미지원"으로 나온다.
  - 전북의 SmartAIB4PC, WebSAFER: 윈도만 표기됐다.
- 맥에서 확인되지 않은 선택 프로그램: Key# nxWireless, Printmade, APS Engine, W-Gear, FSWSS, TrustCertificate, INISAFE Sandbox, FWGrid, Report Designer, SGXaccx, SmartAIB4PC.
- 우리은행 방화벽 "Aosmqr"은 AhnLab Online Security(AOS) 관리자, "Netizen"은 잉카인터넷 nProtect Netizen으로 추정된다(KB 페이지가 nProtect-Netizen을 예전 방화벽으로 언급한다). 다만 우리은행은 맥에서 방화벽이 없다고 명시했다.
- 은행 수 집계: 2026-10 국감 자료의 "17곳 권장, 9곳 무설치 미지원"은 한겨레 4월 목록의 "설치 필요 9곳"과 수가 같다. 같은 9곳일 가능성이 높지만 확인되지 않았다. "권장 안 함 2곳"은 개인 PC뱅킹이 없는 카카오뱅크·토스뱅크일 가능성이 있다(추정).

### Gaps
- 아래 은행의 **현재 맥 설치 목록** 원문을 확인하지 못했다.
  - 신한 개인(bank.shinhan.com이 JS로 그려진다)
  - 하나 개인(페이지에 맥 언급이 없다)
  - SC(제품명이 없다)
  - 씨티(403)
  - 제주(DNS 오류)
  - 우체국, 신협, 산업은행, NH상호금융
  - 부산·경남은 분류만 있고 제품명이 없다.
- 2026-10 국감에서 "보안프로그램 6개를 설치해야 하는 은행"이 어디인지 확인하지 못했다(동아일보 본문 인코딩이 깨졌다).
- 은행 페이지의 맥 지원표가 대부분 OS X 10.6~10.13 시절에 머물러 있다. 그래서 macOS 14~26에서 실제로 설치를 요구하는지는 2026년 블로그 등 간접 근거로만 판단할 수 있다.
- 신한 맥 설치 안내 PDF의 본문은 추출하지 못했다. 검색 요약에 나온 `astx.dmg`/`ASTx.pkg` 문장만 확인했다.

## 2. 통합설치기는 무엇이고, 맥에서 무엇을 묶어 설치하나

### Takeaway
확인한 모든 은행이 위즈베라 Veraport(V3/G3/"install20")를 통합설치기로 쓴다. 이니텍 자체 통합설치기는 맥에서 쓰인 근거를 찾지 못했다. Veraport는 은행마다 정한 목록을 받아 설치하는 관리자다. 그래서 무엇을 묶어 설치하는지는 은행마다 다르고, 맥에서는 대체로 인증서 보안(Delfino·CrossWeb EX·XecureWeb/AnySign 계열), ASTx(방화벽·단말정보만), IPinside 정도가 남는다.

### Cited Findings
- KB: Veraport는 "자동설치" 역할로 예전과 같다. 맥에서 실제로 동작하는 것은 ASTx(개인방화벽, 단말정보수집)와 Delfino G3다. — [KB C040629](https://obank.kbstar.com/quics?page=C040629), [KB C040531](https://obank.kbstar.com/quics?page=C040531)
- 하나 기업: Veraport(위즈베라)는 "Optional"이고 Mac OS X 10.6~10.13, Chrome 38+, Safari 5.1.10+, Firefox 32+를 지원한다. — [biz.kebhana.com](https://biz.kebhana.com/common/rebuild/installSecurityModule.jsp)
- 우리: Veraport는 "인터넷뱅킹 관련 설치 프로그램을 통합 관리"한다. 맥OS 삭제는 `VeraPort/Uninstaller.app`으로 한다. — [우리 CQSCT0089](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0089), [CQSCT0065](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0065)
- 농협: Veraport가 INISAFE CrossWeb EX, ASTx, TouchEnNxKey를 함께 설치한다(설치 목록 페이지). — [농협 ipec0304c](https://banking.nonghyup.com/content/html/ip/ec/ipec0304c.html), [농협 help_guide2](https://banking.nonghyup.com/help_guide2.html?idx=1&idx2=5)
- 수협: Veraport G3가 키보드보안, PC정보수집, 웹방화벽, 위변조방지, 파밍방지 5종을 관리한다. 맥 설치 파일은 `Veraport-g3.pkg`다. — [수협 PBM01668](https://suhyup-bank.com/ib20/mnu/PBM01668)
- 부산·경남: VeraPort(㈜위즈베라)를 "보안모듈관리프로그램"으로 쓰고 맥 다운로드를 제공한다. — [부산](https://www.busanbank.co.kr/ib20/mnu/BHPCSC354003004), [경남](https://www.knbank.co.kr/ib20/mnu/BHPSRC030100000)
- SC: VeraPort V3를 쓴다. — [SC PcsecurityProgram8](https://www.standardchartered.co.kr/np/kr/cms/cm/cc/PcsecurityProgram8.jsp) (검색 요약)
- IBK: Veraport는 필수지만 "개별 설치 시" 필요 없다. — [IBK install_vp](https://mybank.ibk.co.kr/uib/jsp/common/install_vp.jsp?P_name=IPinsideLWS&url=https%3A%2F%2Fmybank.ibk.co.kr%2Fuib%2Fjsp%2Fguest%2Fmain%2Fp_certi_oneID_login.jsp%3FchkMenuId%3DY)
- 신한 기업: 설치 페이지 경로가 `/sw/wizvera/veraport/install20/`이다. "[통합프로그램 설치]를 클릭하시면 자동으로 설치가 진행됩니다." — [신한 bizbank](https://bizbank.shinhan.com/sw/wizvera/veraport/install20/install.html)
- 광주: VeraPort가 필수 통합설치 프로그램이다. — [광주 CMMUTIL010111](https://www.kjbank.com/ib20/mnu/CMMUTIL010111?P_name=IPinsideLWS)
- Veraport의 구조적 문제(자동 업데이트 부족, 오래된 모듈 배포)를 분석한 글이 있다(2023-03). — [palant.info](https://palant.info/2023/03/06/veraport-inside-koreas-dysfunctional-application-management/)
- 맥에서 Veraport는 `localhost:16106`(HTTPS)으로 통신하고 `/Applications/Veraport/`에 설치된다. 농협 FAQ는 Veraport 포트를 16105로 적었다. — [익스트림 매뉴얼](https://extrememanual.net/59812), [농협 FAQ](https://banking.nonghyup.com/faq.html)

### Inferences
- Veraport는 설치를 매개할 뿐이다. 따라서 카탈로그에는 Veraport 자체(앱, 에이전트, 인증서)와 그것이 은행별로 받아 오는 모듈을 따로 등록해야 한다. 맥에서 Veraport를 거쳐 들어올 수 있는 제품은 다음과 같다.
  - 근거 있음: Delfino G3, ASTx, IPinside, CrossWeb EX, TouchEn nxKey, ePageSAFER, i-SAS
  - 근거 약함: 우리 공동인증서 보안(XecureWeb 또는 AnySign 계열로 추정)
- 이니텍 "통합설치"가 맥용으로 따로 존재한다는 근거는 이번 조사에서 나오지 않았다.

### Gaps
- Veraport의 맥 구성요소(LaunchAgent 이름, 번들 ID, 인증서)는 공식 자료로 확인하지 못했다. 블로그에서 경로와 포트만 확인했다.
- 은행별 Veraport 설치 목록(맥에서 실제로 내려오는 패키지)은 페이지가 JS로 그려져 대부분 확인하지 못했다.

## 3. 맥에서 무설치 방식(금융인증서·브라우저 인증서·간편인증)으로 옮겼나, 남는 프로그램은 무엇인가

### Takeaway
국민·iM·제일·산업·기업은 무설치 이용이 가능하다고 보도됐다(2026-04). iM은 맥에서 설치가 아예 필요 없다고 명시한다. 다만 KB와 IBK도 조건이 붙는다. 보안카드, 이용PC지정(단말기지정), 공동인증서(설치형 Delfino)를 쓰면 ASTx·IPinside·Delfino 같은 설치가 다시 필요하다. 설치가 필요한 9개 은행은 맥에서도 대체로 Veraport, 인증서 보안, ASTx 또는 IPinside를 요구한다. 광주은행은 맥 거래 자체가 안 된다고 답했다. 키보드보안은 맥에서 거의 모든 은행이 가상키보드로 대체한다.

### Cited Findings
- 정부 방침:
  - 2025년 말 범정부 정보보호 종합대책에 "설치 강요형 보안 소프트웨어 단계적 제한"이 들어갔다.
  - 금감원은 2026년 4월 업권별 의견 수렴을 시작했다. 구체적인 폐지 일정은 없다.
  - 출처: [한겨레 2026-04-14](https://v.daum.net/v/20260414154127678?f=p)
- 2026-10 국감 기준 19개 은행 중 9곳(47.4%)이 무설치 뱅킹을 지원하지 않는다. 금감원장은 개인정보위·과기정통부와 개선을 논의하겠다고 했다. — [딜사이트 2026-10-22](https://dealsite.co.kr/articles/171164) (검색 요약 포함)
- 법적 배경: 2015-03-18 전자금융감독규정 개정으로 공인인증서 의무 사용과 보안프로그램 설치 의무가 폐지됐다. 2020-12-10 전자서명법 시행으로 공인인증서 제도가 폐지됐다. — [Panke 2026-07-17](https://pankeit.com/en/blog/2026-07-17/why-your-bank-makes-you-install)
- KB:
  - 브라우저 인증서는 "브라우저내 저장소 영역에 인증서가 저장되는 방식"이고 "KB국민은행 인터넷뱅킹에서만 사용 가능"하다.
  - 무설치형 Delfino G4가 있다.
  - 보안카드·이용PC지정 사용자는 설치가 필요하다.
  - 출처: [KB C040629](https://obank.kbstar.com/quics?page=C040629)
- IBK: Delfino는 "뱅크사인, 브라우저인증서" 사용 시 필수가 아니다. IPinside는 "단말기지정서비스 가입 없이 브라우저인증서와 OTP발생기" 사용 시 필수가 아니다. — [IBK install_vp](https://mybank.ibk.co.kr/uib/jsp/common/install_vp.jsp?P_name=IPinsideLWS&url=https%3A%2F%2Fmybank.ibk.co.kr%2Fuib%2Fjsp%2Fguest%2Fmain%2Fp_certi_oneID_login.jsp%3FchkMenuId%3DY)
- iM뱅크: "현재 Mac OS는 보안프로그램 설치가 불필요"하다. — [iM뱅크](https://banking.imbank.co.kr/com_ebz_setup.act) (검색 요약)
- 광주은행(2026-01): 맥에서 "은행거래가 불가능"하다. — [여성신문](https://www.womennews.co.kr/news/articleView.html?idxno=272620)
- 맥 키보드보안을 가상키보드로 대체하는 은행:
  - KB — [KB C040629](https://obank.kbstar.com/quics?page=C040629)
  - 농협 — [농협 help_guide2](https://banking.nonghyup.com/help_guide2.html?idx=1&idx2=5)
  - 신한(채권포털) — [신한 ebond](https://ebond.shinhan.com/sw/programSetGuide.html)
  - IBK(macOS 11.2.4 이상) — [IBK](https://mybank.ibk.co.kr/uib/jsp/common/install_vp.jsp?P_name=IPinsideLWS&url=https%3A%2F%2Fmybank.ibk.co.kr%2Fuib%2Fjsp%2Fguest%2Fmain%2Fp_certi_oneID_login.jsp%3FchkMenuId%3DY)
  - 하나 기업(TouchEn Mac 미지원) — [하나 기업](https://biz.kebhana.com/common/rebuild/installSecurityModule.jsp)
  - 씨티 카드 — [씨티](https://www.citibank.co.kr/kr/CusSecnCnts0100.act) (검색 요약)
- 우리은행은 맥에서 개인방화벽을 지원하지 않는다. — [우리 CQSCT0078](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0078)
- 2026-11 개인 블로그: 맥에서 공동인증서 오류가 반복돼 금융인증서로 바꿨다. — [sigrid-life.com](https://sigrid-life.com/macbook-internet-banking-certificate/)
- SC의 "IP추적 프로그램"은 설치 없이 특정 웹페이지 접속으로 동작한다고 설명한다. — [SC 오픈뱅킹](https://open.standardchartered.co.kr/service/programInstall)

### Inferences
- "무설치 가능 은행"에서도 맥 사용자가 공동인증서, 보안카드, 단말지정을 쓰면 ASTx·IPinside·Delfino G3·Veraport가 깔릴 수 있다. 따라서 무설치 은행의 고객이라도 이 제품들이 남아 있을 수 있다.
- 맥에서 가장 흔히 남는 조합은 다음과 같다.
  - Veraport + 인증서 보안(Delfino G3 / CrossWeb EX / Hancom 계열) + ASTx(방화벽·단말정보) 또는 IPinside
  - 키보드보안(TouchEn nxKey)은 예전에 설치했거나 IBK처럼 맥 .pkg를 주던 은행의 잔존물로 남을 가능성이 크다.

### Gaps
- 신한·하나·농협이 맥에서 금융인증서나 브라우저 인증서를 쓸 때 설치를 면제하는지 공식 문구를 찾지 못했다.
- 2026-10 국감에서 "무설치 미지원 9곳"의 명단을 확인하지 못했다.

## 4. 개인 사이트와 기업뱅킹 사이트의 맥 차이

### Takeaway
기업뱅킹은 개인보다 프로그램이 많다. 대용량 엑셀, 인쇄, 스크래핑, 그리드, 문서 위변조 방지, 타행 자료 수집 같은 것이 더해진다. 그중 맥 표기가 있는 것은 마크애니 ePageSAFER와 쿠콘 i-SAS 정도다. 케이뱅크는 개인 PC뱅킹을 종료했지만 기업 웹뱅킹은 유지한다.

### Cited Findings
- 하나은행 기업 — [biz.kebhana.com](https://biz.kebhana.com/common/rebuild/installSecurityModule.jsp)
  - 필수: IPinsideLWS(Mac OS X 10.7.4+, Chrome/Safari/Firefox)
  - 권장:
    - TouchEnNxKey with E2E: Mac 미지원
    - WizIN-Delfino G3: OS X 10.6~10.13
  - 선택:
    - SoftCamp 웹표준 보안패키지: Windows만
    - ePageSAFER(마크애니): Mac 10.10+
    - KSCertRelayNX(라온): Windows만
    - COOCON i-SAS(쿠콘): Mac OS X 10.6+, JRE 1.8.161+ 필요
    - Veraport: OS X 10.6~10.13
  - 기타: OZ Report(포시에스): Windows만
- 신한은행 기업 — [신한 bizbank](https://bizbank.shinhan.com/sw/wizvera/veraport/install20/install.html)
  - 필수: AhnLab Safe Transaction
  - 선택: VeraPort, INISAFE CrossWebEx(공동인증서 이용자는 필수), TouchEnKey, W-Gear(인스웨이브, 대용량 엑셀), Printmade(나고소프트), FSWSS(스크래핑)
  - 맥 문구: "맥 OS에서 보안프로그램 설치가 반복되는 경우, 설정 > 일반 > 로그인 항목 및 확장 프로그램에서 은행 보안프로그램을 백그라운드에서 허용으로 변경"
- IBK 기업: 필수는 Veraport, Delfino G3, IPinsideLWS, nProtect Online이다. 맥 지원은 확인하지 못했다. — [IBK 기업 install_vp](https://kiup.ibk.co.kr/uib/jsp/common/install_vp.jsp?P_name=IPinsideLWS&url=https%3A%2F%2Fkiup.ibk.co.kr%2Fuib%2Fjsp%2Fguest%2Fmain%2Fe_main.jsp%3FchkMenuId%3DY) (검색 요약)
- 우리은행: 추가 설치 프로그램(웹표준 미적용 환경)으로 FWGrid, Report Designer, ePageSAFER, SGXaccx가 있다. 위변조방지 프로그램은 맥OS 설치안내가 있다. — [우리 CQSCT0089](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0089), [CQSCT0099](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0099)
- 새마을금고 기업: 개인PC보안(안랩)을 쓰고, Chrome/Edge 141 이후 권한 허용이 필요하다. — [biz.kfcc.co.kr](https://biz.kfcc.co.kr/ib20/mnu/CIB000000000233) (검색 요약)
- 케이뱅크: 개인 PC뱅킹은 2023-03-28 종료됐고 기업 웹뱅킹은 계속된다. — [CEO스코어데일리](https://ceoscoredaily.com/page/view/2023030715354665620) (검색 요약)

### Inferences
- 기업뱅킹 사용자 맥에는 개인 사용자보다 마크애니 ePageSAFER와 쿠콘 i-SAS가 있을 가능성이 높다. i-SAS는 JRE를 요구하므로 Java 런타임도 함께 깔렸을 수 있다.
- 신한 기업의 ASTx 필수, IBK의 nProtect Online 필수처럼 방화벽 계열이 기업 쪽에서 더 강하게 요구된다.

### Gaps
- 기업뱅킹 추가 프로그램(W-Gear, Printmade, FSWSS, FWGrid, SGXaccx, Report Designer, nxWireless, APS Engine)의 맥 버전 존재 여부를 확인하지 못했다.
- KB·농협·우리·SC·지방은행 기업뱅킹의 맥 목록은 조사하지 못했다.
