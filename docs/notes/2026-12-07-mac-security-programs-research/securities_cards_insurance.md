# 증권사·카드사·보험사·온라인 결제: 맥(macOS)에서 요구하는 보안 프로그램 (2026년 12월 기준 조사)

조사 방법과 한계 (먼저 읽을 것)
- 웹 검색과 공식 안내 페이지 가져오기(WebFetch)만 했다. 설치 파일은 받지도, 실행하지도 않았다. 맥 브라우저로 실제 사이트에 접속해 보지도 않았다.
- 국내 금융사 설치 페이지 상당수는 접속한 OS와 브라우저(User-Agent)에 따라 보여 주는 내용이 다르다. 가져오기 도구는 맥 UA가 아니므로 맥 전용 설치 파일 이름이 안 보인 페이지가 많다. 그래서 "페이지에 Mac 정보 없음"을 "맥에서는 요구 안 함"으로 읽으면 안 된다.
- 공식 페이지의 맥 지원표는 대부분 오래됐다(OS X 10.6~10.12, Safari 5~6). 표만 남아 있고 갱신이 안 된 것으로 보인다. 그래서 "오늘도 실제로 설치를 요구하는가"는 확인 못 한 곳이 많다.
- 여기서 "기존 목록"은 이미 카탈로그에 있는 ASTx(안랩), INISAFE CrossWeb EX(이니텍), IPinside(인터리젠), AnySign 계열(한컴위드)을 말한다.

## 1. 증권사: 웹 보안 프로그램과 맥 HTS

### Takeaway
증권사 웹 보안 프로그램은 ASTx·SignKorea 계열(SKCertService)·Veraport가 기본이고, 여기에 킹스정보통신(Kings Online Security, K-Defense, I-Defense)과 nProtect Online Security가 더해진다. 증권사 공식 페이지 어디에도 맥용 설치 파일은 보이지 않았다. 맥 HTS는 한국투자증권 '마카롱'(Mac App Store, 2024-03)뿐이고, 나무증권(NH) 맥 HTS는 사용자 후기로만 확인된다. 두 앱 모두 별도 보안 모듈을 설치한다는 근거는 찾지 못했다.

### Cited Findings

증권사별 표 (웹 = 홈페이지/WTS 기준)

| 기관 | 웹에서 요구하는 프로그램 (제품 / 개발사 / 용도) | 맥 관련 내용 | 맥 HTS | 출처 |
|---|---|---|---|---|
| 키움증권 | AhnLab Safe Transaction(암호화·위변조 방지, 필수), SignKorea Certification Toolkit(공동인증·전자서명, 필수) | 페이지에 Mac 언급 없음. 지원 브라우저는 IE8 이상, Edge, Chrome | 없음. 영웅문4는 Windows 전용이라 맥에서는 영웅문S(모바일)나 웹트레이딩을 쓰라는 안내(블로그) | [키움 보안프로그램 설치](https://www.kiwoom.com/h/customer/financeguide/VSecInstallDownView), [bullstory 블로그](https://bullstory.io/blog/키움증권-영웅문-완전-정복-영웅문4부터-영웅문s-글로벌까지-한-번에) |
| 미래에셋증권 | Veraport(위즈베라, 통합설치), nProtect Online Security(키보드보안·PC방화벽·FDS), AhnLab Safe Transaction(메모리 해킹 방지), SKCertService(공인인증), REDBC NX_PRNMAN(설명 없음) | Mac 정보는 Veraport에만 있음: OS X 10.6~10.10, Chrome 38+, Firefox 32+, Safari 5.1.7+, Opera 25+ (오래된 표). 다운로드 버튼은 Ubuntu·Fedora용만 보임 | 확인 못 함 | [미래에셋 Veraport 설치 페이지](https://securities.miraeasset.com/wizvera/veraport/install20/install.html?P_name=NOS&url=%2F) |
| 삼성증권 | 확인 못 함. 다운로드·보안 페이지를 가져오면 홈페이지 운영시간 공지만 나옴(2026-11-27부터 매일 20:00~다음날 07:30 운영 중단) | 검색 요약에 "리눅스, 맥 OS 사용불가" 문구가 있었으나 원문 확인 못 함 | 확인 못 함 | [삼성증권 다운로드센터](https://www.samsungpop.com/ux/kor/customer/guide/workproductguide/downloadCenterTab4.do), [삼성증권 다운로드](https://www.samsungpop.com/ux/kor/login/download.pop?tab=1) |
| NH투자증권(나무증권) | 웹 보안 프로그램 목록은 확인 못 함. 2026-11-24 출시한 '나무Max 웹트레이딩'은 "별도 프로그램 설치 없이 웹 브라우저에서 바로 이용"(설치형도 따로 있음) | 기사에 Mac 언급 없음 | 사용자 후기(2026-07-24, 클리앙): 나무증권 맥용 HTS가 최근 나옴. 보안 프로그램 설치 없이 아이폰 앱 QR로 로그인. 배포 방식(App Store/pkg)은 확인 못 함. 공식 보도자료도 확인 못 함 | [MTN 2026-11-24](https://news.mtn.co.kr/article/2026112411015060047), [클리앙 2026-07-24](https://www.clien.net/service/board/cm_mac/19234020) |
| 한국투자증권 | SignKorea Certificate(공동인증서보안, 사인코리아), K-Defense(키보드보안, 킹스정보통신), I-Defense(PC방화벽, 킹스정보통신) | 공동인증 페이지에만 "MAC OS X"(Firefox 3.5+, Safari 4.0+, Chrome 10+, 오래된 표)가 있음. K-Defense와 I-Defense는 Windows 10 이상만 표기 | 있음. '마카롱(Macaron)', 2024-03-28 출시, "증권업계 최초 맥 전용 HTS". Mac App Store 배포. 자체 인증서로 로그인. 기사에 키보드보안·방화벽 언급 없음 | [인증 TF04ef000002](https://securities.koreainvestment.com/main/customer/systemdown/_static/TF04ef000002.jsp), [키보드 TF04ef000004](https://securities.koreainvestment.com/main/customer/systemdown/_static/TF04ef000004.jsp), [방화벽 TF04ef000003](https://securities.koreainvestment.com/main/customer/systemdown/_static/TF04ef000003.jsp), [스마트투데이 2024-03-28](https://www.smarttoday.co.kr/ko-kr/articles/46671) |
| KB증권 | 홈페이지 팝업: VeraPort(위즈베라), SignKorea(sk_ct2010New.exe), 킹스 키보드보안 E2E(ik8_1.exe), Penta Security IssacWebSE E2E 암호화, nProtect Netizen5, AhnLab 메모리보호(InstAosmgr.exe), nProtect 로그 보안. 모두 Windows exe(Windows 7·IE9 기준, 오래됨). M-able 와이드(WTS): VeraPort, Kings Online Security(키보드보안), AhnLab Safe Transaction, Sign Korea(모두 '권장') | 두 페이지 모두 Mac 언급 없음. M-able 와이드는 Windows 10 이상·Chrome/Edge만 표기. 클리앙 댓글(2026-07-31): KB WTS는 웹이라 Safari·Chrome에서 동작 | 확인 못 함 (클리앙 댓글: 맥 옵션이 기대보다 약함) | [KB증권 팝업](https://www.kbsec.com/popup/UTIL_04_0010.html), [M-able 와이드](https://mablewide.kbsec.com/go.able?linkcd=m17050000), [클리앙](https://www.clien.net/service/board/cm_mac/19234020) |
| 신한투자증권 | VeraPort(위즈베라), SKCertService(싸인코리아, 공동인증), AhnLab Safe Transaction(방화벽·키보드·백신·메모리), ePageSAFER(위변조 방지, 증명서 발급), nProtect Online Security(단말정보수집, 이상거래 탐지) | 페이지에 Mac 정보 없음 | 확인 못 함 | [신한투자 설치 페이지](https://www.shinhansec.com/wizvera/veraport/install20/install_web.html?P_name=NOS) |
| 대신증권 | HTS CYBOS 5 보안 모듈이 AOS(AhnLab Online Security)에서 ASTx로 바뀜. 공지 2023-06-27, 적용 2023-06-30. 공지에 "AOS 서비스 종료"라고 적힘. 웹 쪽은 검색 요약에 키보드보안·백신·단말정보수집을 nProtect Online Security 하나로 통합했다는 공지가 언급됐으나 원문 확인 못 함 | Mac 언급 없음 | 확인 못 함 | [대신 공지 2023-06-27](https://money2.daishin.com/E5/MBoard/PType_Basic/Mobile_Notice/DM_Basic_Read.aspx?seq=2725&m=3817&boardseq=114) |
| 토스증권 | PC 버전(WTS)은 설치 없이 웹으로 쓰고 QR로 로그인한다는 보도·블로그가 다수. 한 블로그는 "처음 접속 시 보안 프로그램 설치 안내가 뜨면 1회 설치"라고 적어 서로 엇갈림 | 블로그: Windows·Mac 모두 지원, 사파리 가능, 크롬 권장 | 없음(웹) | [SBS Biz](https://biz.sbs.co.kr/amp/article/20000182295), [dnublog 2026-04-15](https://dnublog.co.kr/2026/04/15/%ED%86%A0%EC%8A%A4%EC%A6%9D%EA%B6%8C-pc-%EB%B2%84%EC%A0%84-%EC%9D%B4%EC%9A%A9-%EB%B0%A9%EB%B2%95-%EC%84%A4%EC%B9%98-%EC%97%86%EC%9D%B4-%EB%B0%94%EB%A1%9C-%EC%A0%91%EC%86%8D%ED%95%98%EB%8A%94-wts/) |
| 하나증권, 메리츠증권, LS증권(구 이베스트) | 확인 못 함. 검색에 공식 설치 페이지가 나오지 않음 | 확인 못 함 | 확인 못 함 | — |

그 밖의 근거
- 한국투자증권 마카롱은 Mac App Store에서 "마카롱"으로 검색해 설치한다(사용자 후기). — [damoang 후기(검색 요약 인용, 원문은 403)](https://damoang.net/tutorial/717)
- 2026년 3월자 블로그는 "국내 모든 증권사 HTS는 Windows 전용"이라고 썼다. 마카롱 출시와 어긋나므로 정확하지 않다. — [bullstory](https://bullstory.io/blog/키움증권-영웅문-완전-정복-영웅문4부터-영웅문s-글로벌까지-한-번에) / 반대 근거 [스마트투데이](https://www.smarttoday.co.kr/ko-kr/articles/46671)
- 맥에서 영웅문을 쓰려면 VMware나 Parallels로 ARM 윈도우를 돌린다는 후기가 있다. — [다모앙](https://damoang.net/macmoang/7620)
- 키움 ASTx FAQ PDF가 따로 있다(내용은 안 봄). — [키움 ASTx FAQ](https://download.kiwoom.com/web/AhnLab_Safe_Transaction_FAQ.pdf)

### Inferences
- 증권사 웹에서 기존 목록 밖의 제품은 다음이다.
  - SignKorea 계열: SKCertService, SignKorea Certification Toolkit, SignKorea Certificate
  - 킹스정보통신: Kings Online Security, K-Defense, I-Defense
  - INCA: nProtect Online Security, nProtect Netizen
  - Veraport와 ePageSAFER
  - Penta Security: IssacWebSE
- 증권사 페이지는 맥용 설치 파일을 하나도 보여 주지 않았다. 증권사는 카드사·보험사보다 맥 지원을 아예 하지 않는(Windows 전용) 경향이 강해 보인다. 다만 UA 때문에 안 보였을 가능성은 남는다.
- 맥 HTS 두 개(마카롱, 나무 맥 HTS)는 각각 App Store 배포와 QR 로그인이다. 보안 모듈을 같이 깔 가능성은 낮아 보이지만 확인하지 못했다. 앱 자체(/Applications의 앱)는 일반 앱이므로 보안 프로그램 제거 목록 대상이 아닐 가능성이 크다.
- 키움에 대해 검색 요약은 "키움·KB가 Kings Online Security를 쓴다"고 했다. 하지만 키움 공식 페이지에는 ASTx와 SignKorea만 있다. 키움의 Kings 사용은 확인되지 않은 것으로 둔다.

### Gaps
- 하나증권, 메리츠증권, LS증권, 삼성증권의 현재 웹 보안 프로그램 목록과 맥 지원 여부: 공식 페이지를 찾지 못했거나 가져오지 못했다.
- 신한투자, 미래에셋, KB, 한국투자가 맥 브라우저 접속자에게 실제로 무엇을 설치하라고 하는지: 맥 UA로 접속해야 알 수 있다.
- SignKorea 계열(SKCertService)과 Kings Online Security에 맥판이 있는지: 맥 설치 파일이나 경로 근거를 찾지 못했다.
- 나무증권 맥 HTS의 공식 출시일과 배포 방식, 마카롱이 보안 구성 요소를 쓰는지.

## 2. 카드사: 홈페이지, 카드 신청, 결제, 본인인증

### Takeaway
카드사에서 가장 흔한 맥 보안 프로그램은 INCA인터넷의 nProtect Online Security(NOS)다. 이 조사에서 공식 페이지 기준으로 확인한 곳은 삼성·신한·현대·롯데·BC(KeyCrypt 표기)·NH농협 6곳이다. 우리카드 확인 근거는 아래 우리카드 줄을 참고한다. 신한카드는 맥용 nProtectOnlineSecurityV1.dmg를 직접 내걸고 있고, 롯데카드는 NOS의 맥 지원을 "OS X 11 이상"으로 표기해 비교적 최근에 갱신했다.
인증서 쪽은 위즈베라 Delfino G3(현대·하나·NH농협), 드림시큐리티 MagicLineNX(삼성), 라온시큐어 KeySharpBiz(우리), AnySign(롯데)로 카드사마다 갈린다. 통합설치기는 거의 다 위즈베라 Veraport다.

### Cited Findings

카드사별 표

| 카드사 | 요구 프로그램 (제품 / 개발사 / 용도) | 맥 관련 내용 | 출처 |
|---|---|---|---|
| 삼성카드 | nProtect Online Security((주)잉카인터넷; 개인방화벽·키보드보안·피싱/파밍 방지·가상키패드), MagicLineNX(㈜드림시큐리티; 공인인증·전자서명), IPinside((주)인터리젠; 우회·변조 접속 탐지) | 세 제품 모두 "Mac OS X 10.9 이상(Safari)". MagicLineNX는 '브라우저 방식(설치 없음)'과 '프로그램 설치 방식' 둘 다 Mac OS X 10.9 이상 | [삼성카드 보안프로그램 안내](https://www.samsungcard.com/personal/certification/security-program/UHPPCC0321M0.jsp) |
| 신한카드 | 통합보안 프로그램 = nProtect Online Security(NOS). 키보드보안, 가상키보드, 개인 PC방화벽. 기술지원은 잉카인터넷 | Mac OS X 10.8~10.11, Chrome 30+, Safari 6+, Firefox 21+, Opera 18+. 맥 설치 파일 **nProtectOnlineSecurityV1.dmg** 제공. "Mac과 리눅스 OS에서는 가상키보드를 이용하여 입력하실 수 있습니다" | [신한카드 통합보안 프로그램](https://www.shinhancard.com/cconts/html/customer/CRP54000/CRP54410/2204199_101661.html) |
| 신한카드 (안심클릭 결제) | 키보드보안으로 nProtect Online Security. ActiveX를 걷어내면서 실행파일 방식으로 바뀜 | Mac에서는 내려받은 설치 파일을 클릭해 실행 | [신한카드 안심클릭 설치 안내](https://vbv.shinhancard.com/d_secure/exeInstall01.html) |
| 신한카드 (이벤트 페이지) | 검색 요약: "실행파일(exe) 방식 설치형 보안프로그램은 MAC OS에서 사용 불가" | 원문은 가져오지 않음(검색 요약만) | [신한카드 이벤트 보안 안내](https://www.shinhancard.com/evt/MOBEVENTN/MOBEVT024R10.shc?rvN=2026022402HMPG&rtrn_url=%2Fpconts%2Fhtml%2Fbenefit%2Fevent%2F1237819_2239.html) |
| 현대카드 | Delfino G3(㈜위즈베라; 공인인증서), nProtect Online Security(키보드보안·가상키패드·PC방화벽·단말정보수집), Veraport(㈜위즈베라; 통합설치) | 2015-11-10 Non-ActiveX 공지: Delfino G3·Veraport는 Mac OS X 10.6 이상, NOS는 Mac OS X 10.8~10.10. 현재 설치 페이지에는 Mac 정보 없음. 기업용 MY COMPANY도 같은 3종 | [현대카드 2015 공지](https://www.hyundaicard.com/cms_content/cp_notice/156308_notice_1.html), [현대카드 설치 페이지](https://www.hyundaicard.com/solution/wizvera/veraport/install20/install_pc.jsp), [MY COMPANY](https://mycompany.hyundaicard.com/solution/plugin/install.jsp?P_name=NOS) |
| KB국민카드 | 홈페이지 보안 프로그램 목록은 확인 못 함 | ISP 온라인결제는 "Windows PC에서만 신청하고 사용할 수 있습니다. 맥에서는 되지 않습니다". 맥 사용자는 KB Pay를 쓰라고 안내(법인카드 관리 서비스 가이드, 2026-08-25 갱신) | [gowid 가이드](https://docs.channel.io/gowid-guide/ko/articles/KB%EA%B5%AD%EB%AF%BC-%EC%98%A8%EB%9D%BC%EC%9D%B8-%EA%B2%B0%EC%A0%9C-%EB%B0%8F-%EA%B0%84%ED%8E%B8-%EA%B2%B0%EC%A0%9C-%EB%93%B1%EB%A1%9D-47b5abc9) |
| 롯데카드 | 통합설치(이름 미표기; 누르면 AnySign 자동 설치), nProtect Online Security V1.0((주)잉카인터넷; 키보드보안·가상키패드·개인방화벽·웹 백신), AnySign((주)한컴위드; 공동인증·전자서명) | NOS: **"OS X 11 ~"**, Chrome·Firefox·Safari 최신. AnySign: "OS X 10.13 ~". 다른 서브도메인 datus.lottecard(nppfs, NOS)는 OS X 10.9~ | [롯데카드 설치 페이지](https://www.lottecard.co.kr/pluginfree/pluginfreeInstall.jsp), [datus 롯데카드(검색 요약)](https://datus.lottecard.co.kr/nprotect/nppfs.install.jsp) |
| 하나카드 | Veraport(통합설치), WizIN-Delfino G3(인증서 로그인·전자서명), ASTx(키보드보안·방화벽, AhnLab), IPInside(로그 보안·이상 접속 탐지) | Veraport·Delfino는 Mac OS X 10.6~10.11, ASTx는 10.7~10.11, IPInside는 10.7.5~10.10(오래된 표). 페이지 글자가 깨져 일부는 추정. 검색 요약에 "최근 브라우저 정책 변경으로 설치돼 있어도 실행되지 않을 수 있다"는 권한 허용 안내가 있음 | [하나카드 설치 페이지](https://www.hanacard.co.kr/jsp/pcd/sa/OSA70000100P.jsp) |
| 우리카드 | Veraport(통합설치관리; 개별 설치하면 생략 가능), nProtect Online Security(개인PC방화벽; 필수), IPinsideLWS(실시간 이상거래 탐지; 필수), KeySharpBiz(공동인증; 필수) | Mac 정보 없음(Ubuntu·Fedora 다운로드만 보임). 설치 뒤에도 "미설치"로 뜨면 Chrome·Edge의 "로컬 네트워크 액세스"를 허용하라고 안내 | [우리카드 프로그램설치](https://pc.wooricard.com/dcpc/yh2/mmb/mmb05/H1MMB205S00.do) |
| BC카드 | nProtect KeyCrypt(키보드보안·백신·방화벽·메모리 보호·피싱/파밍 방지; 잉카인터넷 고객센터 1566-0808). 메뉴에 공인인증프로그램, EV SSL | OS X 10.8~10.11, Safari(오래된 표). Mac 전용 설치 파일 표기 없음 | [BC카드 NOS 안내](https://www.bccard.com/app/card/ContentsLinkActn.do?pgm_id=ind0773) |
| NH농협카드 | VeraPort(선택), WizIN-Delfino G3(공동인증; 필수), nProtect Online Security(키보드보안; 필수), AhnLab Safe Transaction(개인PC방화벽; 필수) | 공식 페이지에는 Mac 정보 없음. 블로그(2026-04-15): 맥에서 농협카드 결제 화면의 nProtect 키보드보안 설치가 반복되는 문제와 해결법(키체인 "INCA Internet" 인증서 신뢰) → 맥에서도 NOS를 요구한다는 정황 | [NH농협카드 설치 페이지](https://card.nonghyup.com/servlet/IpCoB014S.act), [extrememanual 2026-04-15](https://extrememanual.net/59812) |
| 씨티카드(참고) | 맥은 설치 없이 마우스로 누르는 가상키패드 | "Mac OS의 경우 별도의 다운로드/설치 없이 마우스로 입력하는 가상키패드를 이용합니다" | [씨티 카드 보안](https://www.citibank.co.kr/kor/card/prd/sig/CrdOsvcSecu9700.act) |

맥 설치 흔적(블로그 근거, 카탈로그 경로 검증의 출발점)
- extrememanual(2026-04-15, macOS Tahoe 26·Sequoia 15 환경)이 적은 설치 경로:
  - TouchEn nxKey(라온시큐어): `/Applications/raonk/`
  - IPinside: `/Applications/IPinside.app`
  - Veraport: `/Applications/Veraport/`
  - CrossWarpEX(이니라인): `/Applications/CrossWarpEX/`
  - 로그인 항목: AhnLab, INCA Internet, Wizvera 관련 항목
  - 키체인 루트 인증서: "INCA Internet Co., Ltd. G3", "Hancom Secure Root Authority"
  - Chrome 확장: "TouchEn PC보안"
  - [extrememanual](https://extrememanual.net/59812)

### Inferences
- 카탈로그에 넣을 1순위는 **nProtect Online Security(INCA인터넷)의 맥판**이다.
  - 9개 카드사 가운데 7곳 이상에서 보인다: 삼성, 신한, 현대, 롯데, 우리, NH농협, BC(KeyCrypt 표기).
  - 보험사(삼성화재, 현대해상)와 증권사(미래에셋, 신한투자)에서도 보인다.
  - 맥용 dmg가 존재하고, 키체인에 INCA 루트 인증서를 넣는다는 정황이 있다.
- 2순위는 **위즈베라 Veraport와 Delfino G3**, 3순위는 **드림시큐리티 MagicLineNX(삼성카드)**와 **라온 KeySharpBiz(우리카드, 메리츠화재)**다.
- "Hancom Secure Root Authority" 키체인 인증서는 기존 AnySign 계열 항목과 겹칠 가능성이 있다. "INCA Internet Co., Ltd. G3"는 새 인증서 항목 후보다. 안전 규칙 5에 따라 SHA-1 지문이나 전체 DN과 자체 서명 여부를 확인해야 한다.
- 우리·하나카드가 안내하는 "로컬 네트워크 액세스 허용"은 Chrome의 로컬 네트워크 접근 제한 정책을 말한다. 이 프로그램들이 localhost에서 데몬(에이전트)으로 상주한다는 뜻이다. 따라서 LaunchAgents/LaunchDaemons 항목이 있을 가능성이 크다(추론).

### Gaps
- KB국민카드 홈페이지 보안 프로그램 목록: 공식 페이지를 찾지 못했다.
- 카드사 각각이 맥 브라우저에 실제로 내려 주는 pkg/dmg 이름: 신한카드(nProtectOnlineSecurityV1.dmg)만 확인했다.
- MagicLineNX 맥판의 설치 파일과 경로: 검색에 Windows 경로(`C:\Program Files (x86)\DreamSecurity\MagicLine4NX`)만 나왔다. — [advanceduninstaller](https://www.advanceduninstaller.com/MagicLine4NX-666151d1fb42b38aee1a4d9c1e964fea-application.htm)
- KeySharpBiz와 TouchEn NXFirewall 맥판이 있는지 확인 못 함.
- 현대카드 일반 개인 홈페이지에서 오늘도 NOS를 요구하는지: 2015년 공지와 날짜 없는 설치 페이지만 봤다.

## 3. 보험사

### Takeaway
보험사도 카드사와 비슷하게 nProtect Online Security(삼성화재, 현대해상)와 Veraport·Delfino를 쓴다. 다만 보험사마다 쓰는 제품이 더 다양하다.
- 라온시큐어 일체: 메리츠화재(TouchEn nxKey, TouchEn NXFirewall, KeySharpBiz)
- 안랩 ASTx 맥판(astx.dmg)과 옛 AOS 방화벽 맥판(aosfirewall.dmg): KB손보
- 기존 목록 제품(ASTx, CrossWeb EX)과 TouchEn nxKey: 교보생명
- 마크애니 MDM Viewer 맥판 표기: DB손보

맥 설치 파일 이름까지 공식 페이지에서 확인한 곳은 현대해상, KB손보 두 곳이다.

### Cited Findings

보험사별 표

| 보험사 | 요구 프로그램 (제품 / 개발사 / 용도) | 맥 관련 내용 | 출처 |
|---|---|---|---|
| 삼성생명 | 검색 요약: 모바일 페이지 표에 키보드보안·개인방화벽·확장 E2E(AhnLab 3종)와 이상거래 탐지(FDS) 프로그램 | OS·브라우저 조건 없음. 가져오기는 빈 페이지 → 원문 확인 못 함 | [삼성생명 모바일(검색 요약)](https://m.samsunglife.com/main/MDP-MAMAI000000M) |
| 한화생명 | 확인 못 함. 보안 페이지 가져오기가 두 번 다 "Parse Error"로 실패 | 검색 요약: 통합설치 프로그램 Mac OS 10.6~10.12 | [한화생명 보안프로그램 안내](https://www.hanwhalife.com/main/loginCenter/individual/securityService/LO_IMSSSPI_P10000.do), [설치안내](https://www.hanwhalife.com/main/loginCenter/individual/securityService/LO_IMSSSPN_P10000.do) |
| 교보생명 | Veraport(통합설치), AhnLab Safe Transaction(개인PC방화벽; ㈜안랩; **필수**), INISAFE CrossWeb EX V3(공동인증; 이니텍; 권장), TouchEn nxKey(키보드보안; 라온시큐어; 권장) | OSX 10.6~10.12, Safari·Chrome 47·Firefox 42(오래된 표). 맥 전용 설치 파일 표기 없음 | [교보생명 설치안내](https://www.kyobo.com/dgt/web/dtm/sc/securityProgram/install/info) |
| 삼성화재 (홈페이지) | NOS Launcher(통합설치), AnySign4PC(공동인증·전자서명), nProtect Online Security(키보드보안·개인PC방화벽) | OS·브라우저 표가 비어 있음. Mac 정보 없음 | [삼성화재 보안프로그램 설치](https://www.samsungfire.com/util/P_U04_00_00_001.html) |
| 삼성화재 다이렉트 | VeraIN(베라인; veraportpack.exe)으로 UNET Trustnet, BankPayEFT, nProtect Netizen, K-Defense RC, RD Smartupdate, Adobe Flash Player, MSXML4를 설치. Flash·NPAPI 시절의 오래된 페이지 | 검색 요약: "맥 OS는 지원이 되지 않으므로 윈도우 OS의 브라우저를 사용해 주세요". 가져온 원문에서는 이 문구를 찾지 못함 | [삼성화재 다이렉트 VeraIN](https://direct.samsungfire.com/CR_MyAnycarWeb/install/verain.html?viInstall=) |
| 현대해상 (다이렉트) | nProtect Online Security V1.0(키보드보안·방화벽; 잉카 1566-0771), WizIn-Delfino(VeraPort)(공동인증; 위즈베라) | NOS: Mac OS 10.8 이상, Safari 6.0 이상. 제거는 Finder > 응용프로그램 > nProtect > nProtect Online Security V1 > NOS > **nosuninst.app**. Delfino: Mac OS 10.6 이상, 설치 파일 **delfino.pkg**, 제거는 응용프로그램 > VeraPort > Uninstaller | [현대해상 보안프로그램](https://direct.hi.co.kr/service.do?m=6e00d72826) |
| DB손해보험 | 위변조 방지: ePageSAFER(Windows), **Markany MDM Viewer**(Fedora/Ubuntu/Mac) | MDM Viewer "Mac 10.10 이상", Chrome 19+·Firefox 18+·Opera 15+·Safari 6+. 다만 다운로드 칸은 모든 플랫폼이 "미지원" | [DB손보 위변조 방지 설치 확인](https://www.idbins.com/crs/markany/html/MaInstallPage.html) |
| KB손해보험 | AhnLab Safe Transaction(통합보안; Mac 설치 파일 **astx.dmg**, Windows astx_setup.exe, Linux .deb/.rpm). 다른 페이지: 보안·개인방화벽·키보드보안 설치. Mac 다운로드는 **aosfirewall.dmg**(`http://ahnlabdownload.nefficient.co.kr/aos/sup/aosfirewall.dmg`, 안랩 AOS 방화벽 맥판으로 보임). Veraport 설치 페이지(miaccess.kbinsure.co.kr)도 따로 있음 | ASTx는 OS X 10.7~10.11. 맥과 리눅스에서는 일부 기능만 되고, 키보드보안은 가상키패드로 대신함. 검색 요약: "맥 및 리눅스에서는 개인방화벽 및 단말정보 수집 기능만 작동", 수동설치 모듈 **xw_unified_install_mac_unversal.pkg**(원문 위치 미확인) | [KB손보 통합보안 안내](https://www.kbinsure.co.kr/CU107030007.ec), [KB손보 Mac 설치](http://www.kbinsure.co.kr/CU107030003.ec), [KB손보 Veraport](https://miaccess.kbinsure.co.kr/wizvera/veraport/install20/setup.html) |
| 메리츠화재 | VeraPort(㈜위즈베라; 필수), KeySharpBiz(㈜라온시큐어; 공동인증; 필수), TouchEnNxKey(라온시큐어; 키보드; 필수), TouchEn NXFirewall(라온시큐어; 방화벽·백신; 필수), KeySharp nxWireless Cert(인증서 스마트폰 복사; 선택) | Mac 언급 없음(Windows 7 제어판 기준 제거 안내만 있음). 여행자보험 페이지 제목이 "TouchEn nx 제품 설치" | [메리츠화재 install.do](https://www.meritzfire.com/install.do), [메리츠 여행자보험](https://trvins.meritzfire.com/copr/wt?bizNo=MjE0ODE4OTk1Nw%3D%3D&travelPlace=WFg%3D&usrInpYn=WQ%3D%3D) |
| 미래에셋생명(참고) | 보안프로그램 설치 안내 URL에 `pName=raon` → 라온 제품으로 추정 | 원문 미확인 | [미래에셋생명](https://life.miraeasset.com/html/logcerti/MNT-CT-100.html?pName=raon) |

사용자 후기
- 한 사용자가 보험 해지를 하려고 맥북으로 보험사 홈페이지에 들어갔다. 사이트가 macOS용 nProtect와 AnySign을 요구했고, 그중 하나는 설치 자체가 안 됐다고 한다. 보험사 이름과 날짜는 확인 못 함(원문 403, 검색 요약만 봄). — [zod.kr](https://zod.kr/all/8684988)

### Inferences
- 보험사 쪽에서 기존 목록 밖의 맥 제품 후보:
  - nProtect Online Security 맥판. 경로 근거: `/Applications/nProtect/nProtect Online Security V1/NOS/nosuninst.app`(현대해상 안내)
  - Delfino 맥판(delfino.pkg). 제거 도구가 VeraPort 폴더 안에 있다고 안내됨
  - AhnLab AOS 방화벽 맥판(aosfirewall.dmg): 옛 제품이지만 오래 쓴 맥에 남아 있을 수 있음
  - TouchEn nxKey 맥판
  - Markany MDM Viewer 맥판
- AhnLab Online Security(AOS)는 기존 ASTx 항목과 다른 제품이다. 대신증권 공지에 따르면 2023년에 서비스가 끝났다. 그래도 옛 맥에는 남아 있을 수 있어 별도 항목을 검토할 가치가 있다.
- xw_unified_install_mac_unversal.pkg의 "xw"는 XecureWeb(소프트포럼, 현 한컴위드)으로 보인다. 기존 SoftForum/AnySign 계열 항목에 들어가는지 확인이 필요하다(추정).

### Gaps
- 삼성생명, 한화생명, DB손보(위변조 방지 외), 메리츠화재가 맥 사용자에게 무엇을 설치하라고 하는지: 공식 페이지에서 Mac 정보를 찾지 못했다.
- 위 표의 맥 OS 버전 범위는 대부분 2015~2017년 수준이다. 현재 macOS(Tahoe 26)에서 실제로 설치를 요구하는지는 확인 못 함.
- KB손보 aosfirewall.dmg가 지금도 링크된 현행 경로인지, 오래된 페이지의 잔재인지 판단하지 못했다.

## 4. 온라인 결제(ISP/페이북, 안심클릭, 앱카드, PG사)

### Takeaway
PC 온라인 결제에서 맥에 프로그램을 까는 경우는 주로 카드사 안심클릭과 결제 인증 화면의 키보드보안(nProtect Online Security)이다. 신한카드 안심클릭과 NH농협카드 결제 화면이 그 예다. ISP는 KB국민카드 안내 기준으로 Windows 전용이라 맥에서는 아예 안 된다. KG이니시스·NICE·KCP 같은 PG사가 맥용 플러그인을 설치한다는 근거는 찾지 못했다.

### Cited Findings
- 신한카드 안심클릭(vbv.shinhancard.com) 키보드보안은 nProtect Online Security다. ActiveX 개선 정책에 따라 실행파일 설치 방식으로 바뀌었고, 맥에서는 내려받은 설치 파일을 클릭해 실행한다. 페이지 이미지 파일명에 2015-03-25와 2023-07-24가 보인다. — [신한카드 안심클릭](https://vbv.shinhancard.com/d_secure/exeInstall01.html)
- 맥에서 농협카드 결제 화면의 nProtect 키보드보안 설치가 반복된다. 해결법은 키체인의 INCA Internet 인증서를 "항상 신뢰"로 바꾸는 것이다(블로그, 2026-04-15). — [extrememanual](https://extrememanual.net/59812)
- KB국민카드 ISP 온라인결제: "Windows PC에서만 신청하고 사용할 수 있습니다. 맥에서는 되지 않습니다". ISP는 PC마다 등록하며 인증 정보는 저장매체에 담긴다(2026-08-25 갱신). — [gowid 가이드](https://docs.channel.io/gowid-guide/ko/articles/KB%EA%B5%AD%EB%AF%BC-%EC%98%A8%EB%9D%BC%EC%9D%B8-%EA%B2%B0%EC%A0%9C-%EB%B0%8F-%EA%B0%84%ED%8E%B8-%EA%B2%B0%EC%A0%9C-%EB%93%B1%EB%A1%9D-47b5abc9)
- ISP 모듈 수동 설치는 KVP 홈페이지(vpay.co.kr)에서 하라는 FAQ가 있다(IE 기준, 날짜 미상). — [강남구 FAQ(검색 요약)](https://www.gangnam.go.kr/office/longlearn/board/longlearn_faq/list.do)
- 페이북/ISP 앱은 iOS App Store에 있다(모바일 앱). — [App Store 페이북/ISP](https://apps.apple.com/kr/app/isp-%ED%8E%98%EC%9D%B4%EB%B6%81/id369125087)
- 2014년 인터넷 결제에서 ActiveX를 퇴출하는 제도 개편이 있었다(기사 제목만 확인). — [디지털데일리 2014-09-23](https://www.ddaily.co.kr/page/view/2014092317010640218)

### Inferences
- 맥 결제 경로에서 설치될 수 있는 것은 카드사 결제 인증 창의 NOS(INCA)가 사실상 전부로 보인다. ISP(BC/KB 계열)의 PC 모듈은 Windows 전용이다. 따라서 맥 카탈로그에 "ISP 플러그인"을 넣을 근거는 약하다.
- PG사(KG이니시스, NICE, KCP)의 맥 플러그인은 근거가 없다. 현재 PG 결제창은 웹 기반에 앱카드·간편결제 QR 위주로 보인다(추정, 공식 확인 못 함).

### Gaps
- 삼성·현대·롯데·하나·우리카드의 안심클릭과 앱카드 PC 결제 화면이 맥에서 프로그램 설치를 요구하는지: 확인 못 함.
- 과거 맥용 ISP 플러그인이 실제로 있었는지, 남아 있는 파일이 있는지: 확인 못 함.
- KG이니시스, NICE페이, NHN KCP의 맥 관련 공식 안내: 찾지 못함.

## 5. 통합설치기와 전체 흐름(설치형 보안 SW 축소 정책)

### Takeaway
통합설치기는 위즈베라 Veraport가 압도적이다. 확인된 곳만 해도 미래에셋, KB증권, 신한투자, 현대·하나·우리·NH농협카드, 교보생명, 메리츠화재, KB손보, 현대해상이다. 예외는 삼성화재의 "NOS Launcher"와 롯데카드의 이름 없는 통합설치(AnySign 자동 설치)다.
정부는 범부처 정보보호 종합대책(2025-10)에서 금융사가 소비자에게 설치를 강요하는 보안 SW를 2026년부터 단계적으로 제한하겠다고 했다. 보도에 따르면 연말까지 전면 전환하라는 지침이 나왔다. 그러나 2026년 10월 국정감사 자료 기준으로 은행 19곳 중 9곳은 아직 설치 없는 인터넷뱅킹이 없다. 그러니 2026년 12월에도 이 프로그램들은 맥에 계속 깔리고 있다고 봐야 한다.

### Cited Findings
- Veraport(위즈베라) 사용처:
  - 미래에셋 — [미래에셋](https://securities.miraeasset.com/wizvera/veraport/install20/install.html?P_name=NOS&url=%2F)
  - KB증권 — [KB증권](https://mablewide.kbsec.com/go.able?linkcd=m17050000)
  - 신한투자 — [신한투자](https://www.shinhansec.com/wizvera/veraport/install20/install_web.html?P_name=NOS)
  - 현대카드 — [현대카드](https://www.hyundaicard.com/solution/wizvera/veraport/install20/install_pc.jsp)
  - 하나카드 — [하나카드](https://www.hanacard.co.kr/jsp/pcd/sa/OSA70000100P.jsp)
  - 우리카드 — [우리카드](https://pc.wooricard.com/dcpc/yh2/mmb/mmb05/H1MMB205S00.do)
  - NH농협카드 — [NH농협카드](https://card.nonghyup.com/servlet/IpCoB014S.act)
  - 교보생명 — [교보생명](https://www.kyobo.com/dgt/web/dtm/sc/securityProgram/install/info)
  - 메리츠화재 — [메리츠화재](https://www.meritzfire.com/install.do)
  - KB손보 — [KB손보](https://miaccess.kbinsure.co.kr/wizvera/veraport/install20/setup.html)
  - 현대해상(WizIn-Delfino(VeraPort)로 표기) — [현대해상](https://direct.hi.co.kr/service.do?m=6e00d72826)
- 맥 Veraport 수동 설치 파일 이름은 veraport-2.pkg다(우리은행 안내, 검색 요약). — [우리은행 VeraPort](https://spot.wooribank.com/pot/Dream?withyou=CQSCT0062)
- 블로그에 따르면 맥 설치 경로는 `/Applications/Veraport/`다. — [extrememanual](https://extrememanual.net/59812)
- 삼성화재는 NOS Launcher 하나로 AnySign4PC와 nProtect Online Security를 함께 설치한다. — [삼성화재](https://www.samsungfire.com/util/P_U04_00_00_001.html)
- 롯데카드는 통합설치를 누르면 AnySign이 자동 설치된다. — [롯데카드](https://www.lottecard.co.kr/pluginfree/pluginfreeInstall.jsp)
- 삼성화재 다이렉트의 옛 통합설치기는 VeraIN(veraportpack.exe)이다. — [삼성화재 다이렉트](https://direct.samsungfire.com/CR_MyAnycarWeb/install/verain.html?viInstall=)
- Delfino 개발사는 출처마다 다르다.
  - 현대카드 공지: ㈜위즈베라 — [현대카드 2015 공지](https://www.hyundaicard.com/cms_content/cp_notice/156308_notice_1.html)
  - 블로그(검색 요약): "한국정보인증이 개발" — [extrememanual Delfino](https://extrememanual.net/55037)
  - 공식 쪽(위즈베라)을 우선한다.
- 보안뉴스(2026-03-29): 범부처 정보보호 종합대책에 따라 설치형·레거시 보안 SW를 "올해부터 단계적으로 제한"한다. 보도된 지침은 "4월까지 대체 계획안을 제출하고 연말까지 전면 전환"이다. 대상은 키보드보안, 방화벽, 백신이다. 은행과 증권사가 PC 거래 비중이 커서 가장 큰 타격을 받는다고 썼고, 맥 언급은 없다. — [보안뉴스](http://www.boannews.com/news/articleView.html?idxno=142897)
- 딜사이트(2026-10-22, 국정감사):
  - 은행 19곳 중 17곳이 보안 프로그램 설치를 권장하고, 9곳(47.4%)은 설치 없는 인터넷뱅킹을 제공하지 않는다.
  - AnySign 관련 KISA 신고 10건(2025-03~2026-08)이 있었다.
  - KAIST·고려대·성균관대 연구에서 7개 보안 프로그램의 취약점 19개가 나왔다.
  - 증권·카드·보험 언급은 없다.
  - [딜사이트](https://dealsite.co.kr/articles/171164)
- 소프트캠프는 2026-05-22 원격 브라우저 격리(RBI) 기반 'SHIELD Web'을 출시했다. 고객 PC에 프로그램을 설치하지 않는 대안이다. — [머니투데이](https://www.mt.co.kr/tech/2026/05/22/2026052215104186453), [보안뉴스](https://m.boannews.com/html/detail.html?idx=143778)
- 금융위 2026-07-02 보도자료(프런티어 AI 보안위협 면책·가이드라인)에는 이용자 PC 보안 프로그램 내용이 없다. — [금융위](https://www.fsc.go.kr/po010107/87240)
- AhnLab ASEC 권고: AnySign4PC 1.1.4.3 이하와 TouchEn nxKey 1.0.0.89 이하에 취약점이 있고, 패치 버전은 1.1.4.4와 1.0.0.90이다. — [ASEC](https://asec.ahnlab.com/en/87004/)

### Inferences
- 기존 카탈로그 밖에서 맥 근거가 있는 제품을 우선순위로 정리했다.
  1. **nProtect Online Security**(INCA). 맥 dmg와 경로 근거가 있고, 카드·보험·증권에 걸쳐 가장 흔하다.
  2. **Veraport**(위즈베라). veraport-2.pkg, `/Applications/Veraport/`.
  3. **Delfino G3 / WizIN-Delfino**(위즈베라). delfino.pkg.
  4. **TouchEn nxKey**(라온시큐어). `/Applications/raonk/`, Chrome 확장 "TouchEn PC보안". 사용처는 교보생명, 메리츠화재.
  5. **MagicLineNX**(드림시큐리티, 삼성카드). 맥 지원은 표기돼 있으나 경로 근거 없음.
  6. **CrossWarpEX**(이니라인). 은행 위주이며 `/Applications/CrossWarpEX/`.
  7. **AhnLab Online Security(AOS) 맥 방화벽**. 옛 제품, aosfirewall.dmg.
  8. **KeySharpBiz와 TouchEn NXFirewall**(라온). 맥판이 있는지 확인 못 함.
  9. **Markany MDM Viewer**. 맥 10.10 이상 표기, 다운로드는 "미지원".
- Windows 전용으로 보여 맥 카탈로그 우선순위가 낮은 것:
  - 킹스정보통신: K-Defense, I-Defense, Kings Online Security
  - INCA: nProtect Netizen
  - Penta Security: IssacWebSE
  - ePageSAFER
  - SignKorea 계열 Windows exe
- 정책 흐름으로 보면 2027년 이후 새로 깔리는 일은 줄 것이다. 그래도 이미 설치된 맥에 남은 찌꺼기를 지우는 수요는 오래 간다(추론).

### Gaps
- 공식 자료에서 위 맥 제품들의 설치 경로, LaunchDaemon·LaunchAgent 이름, 번들 ID, 키체인 인증서 지문은 하나도 확인하지 못했다. 경로는 블로그(extrememanual)와 현대해상 제거 안내뿐이다. 카탈로그 경로는 별도로 검증해야 한다.
- 범부처 정보보호 종합대책 원문과, 증권·카드·보험이 그에 따라 실제로 설치형 SW를 걷어냈는지는 확인 못 함. 관련 보도는 은행 중심이다.
- 맥 브라우저로 각 사이트에 직접 접속해 무엇을 설치하라고 하는지 확인하는 작업은 이번 조사 범위(웹 조사만) 밖이라 하지 않았다. 결론을 굳히려면 이 확인이 필요하다.
