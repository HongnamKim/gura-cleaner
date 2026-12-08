# 다섯 묶음이 구라청소기의 다음 목록을 차지한다

국내 금융·공공 사이트가 맥 사용자에게 설치를 요구하는 보안 프로그램 가운데, 구라청소기의 현재 목록(A∗∗x, IN∗S∗∗E C∗o∗s∗eb EX, IPin∗∗∗e, So∗t∗∗∗um/An∗S∗∗n) 밖에서 가장 넓게 퍼진 것은 다섯 묶음이다. **위∗∗라 V∗∗ap∗rt(통합설치기)와 Wi∗∗N-Del∗∗∗o G3(공동인증서 보안)**, **잉∗인터넷 nP∗o∗e∗t Online Security(개인방화벽·키보드보안)**, **라∗시∗어 To∗∗∗En n∗K∗y와 그것이 함께 설치하는 이∗∗인 Cro∗∗∗X Service**, **드림시∗∗티 Mag∗∗∗i∗e4NX와 홈∗스 N∗S 모듈**이다. V∗∗ap∗rt는 조사한 은행 12곳과 카드·보험·증권사, 홈∗스·건∗보험 EDI의 설치 관문이다. nP∗o∗e∗t는 카드사 7곳과 삼∗화재·현∗해상·IB∗가 쓰고, 그중 신∗·롯∗·삼∗카드와 현∗해상이 맥 설치 파일이나 맥 지원을 표기한다. To∗∗∗En n∗K∗y는 IB∗·인터넷등∗소·건∗보험에서, Mag∗∗∗i∗e4NX는 홈∗스·나∗∗터·삼∗카드에서 맥 설치 파일이나 맥 지원 표기가 확인된다. 이 프로그램들은 당분간 계속 깔린다. 2026년 10월 국정감사 자료에서 은행 19곳 중 9곳이 무설치 뱅킹을 제공하지 않았고, 국정원이 2026년 11월 낸 설치형 보안SW 최소화 가이드에도 공통 완료일이 없다. 설치 흔적의 근거는 층이 뚜렷이 갈린다. 제작사·기관 문서(a)는 설치 파일 이름, 앱 폴더, 제작사 제거 앱까지만 밝힌다. launchd 레이블, pkg 영수증, 인증서 DN은 두 제3자 기록(GuraKilla의 VM 설치 관찰, Hoax Eliminator의 설치 파일 분석)(b)이 사실상 전부를 채운다. 공개된 SHA-1은 손에 꼽고, 그마저 상당수가 윈도우에서 모은 값이다. 그래서 다섯 묶음은 맥 실측으로 정확한 값을 확정한 뒤 넣어야 한다. 순서는 근거가 단단하고 위험이 낮은 V∗∗ap∗rt·Del∗∗∗o가 먼저이고, 시스템 확장과 비공개 영수증 32개를 가진 nP∗o∗e∗t가 마지막이다. 기존 4종에도 An∗S∗∗n 데몬, C∗o∗s∗eb EX 브라우저 연결 파일, pkg 영수증 같은 빠진 흔적이 있다. 확장하는 과정에서 CA가 발급한 127.0.0.1 leaf 인증서, PC마다 생성될 수 있는 C∗o∗s∗eb EX 루트, 공용 구성요소, 커널·시스템 확장, 사용자가 직접 준 신뢰 설정이 안전 규칙과 부딪힌다. 이 결정들은 4장에 소유자 몫으로 정리했다.

조사 기준일은 2026-12-07이다. 조사자들은 웹 자료와 공개 저장소만 읽었고, 설치 파일을 받거나 실행하지 않았다. 근거 등급은 **(a)** 제작사 문서·제작사 제거 프로그램 안내·배포 기관(은행·공공기관) 공식 안내, **(b)** 사용자 보고·제3자 도구·제3자 인증서 목록, **(c)** 추정(지우는 근거로 쓰지 않음)이다. "(검색 요약)"은 원문을 열지 못하고 검색 결과 요약으로만 확인한 항목이다.

## 1. V∗∗ap∗rt가 관문이고, 맥에는 인증서·방화벽·단말정보 세 겹이 남는다

맥에서 실제로 남는 조합은 기관 목록보다 짧다. 은행은 맥에서 키보드보안을 거의 요구하지 않는다. K∗국∗, N∗농∗, IB∗(macOS 11.2.4 이상), 신∗ 채∗∗털, 하∗ 기업뱅킹, 씨∗카드가 모두 맥에서는 키보드보안을 지원하지 않거나 가상키보드로 대체한다고 안내한다([K∗ C040629](https://obank.k∗∗tar.com/quics?page=C040629), [농∗](https://banking.no∗g∗y∗p.com/help_guide2.html?idx=1&idx2=5), [IB∗](https://mybank.ib∗.co.kr/uib/jsp/common/install_vp.jsp?P_name=IPin∗∗∗eLWS&url=https%3A%2F%2Fmybank.ib∗.co.kr%2Fuib%2Fjsp%2Fguest%2Fmain%2Fp_certi_oneID_login.jsp%3FchkMenuId%3DY), [신∗ ebond](https://ebond.s∗∗nh∗n.com/sw/programSetGuide.html), [하∗ 기업](https://biz.keb∗∗∗a.com/common/rebuild/installSecurityModule.jsp), [씨∗카드](https://www.c∗∗i∗ank.co.kr/kor/card/prd/sig/CrdOsvcSecu9700.act)). A∗∗x도 맥에서는 **"개인방화벽 및 단말정보 수집 기능만 작동"**한다([K∗ C040641](https://obank.k∗∗tar.com/quics?page=C040641)). 그 결과 맥에 남는 것은 **통합설치기(V∗∗ap∗rt), 인증서 보안(Del∗∗∗o G3·C∗o∗s∗eb EX·An∗S∗∗n/Xec∗∗eWeb·Mag∗∗∗i∗e4NX 중 하나), 단말정보·방화벽(A∗∗x·IPin∗∗∗e·nP∗o∗e∗t 중 하나 이상)**의 세 겹이다. 공공기관은 여기에 문서 위변조 방지(M∗∗kA∗y M∗Sa∗eViewer), 화면 캡처 방지(To∗∗∗En n∗∗eb), 대용량 전송(R∗∗N K)을 더한다.

이 그림에는 한계가 있다. 은행 안내 페이지의 맥 지원표는 대부분 OS X 10.6~10.13 시절에 멈춰 있다(부∗ 10.6~10.8, 수∗ 10.6~10.11, 하∗ 기업 10.6~10.13). 여러 금융사 페이지는 JS로 그려지거나 접속 OS에 따라 내용이 달라, 조사 도구로는 맥 화면을 재현하지 못했다. 그래서 "페이지에 맥 정보 없음"을 "맥에서는 요구하지 않음"으로 읽으면 안 된다. 가장 확실한 근거는 **현재 공식 JS나 안내문에 맥 설치 파일 이름이 직접 적힌 곳**이다. 홈∗스, 인터넷등∗소, 건∗보험 징∗∗털·EDI, 나∗∗터, 신∗카드, 현∗해상, K∗손보, 새마∗금고, IB∗가 여기에 해당한다.

아래 표는 제품 기준으로 정리한 것이다. 제작사·용도와 함께 그 제품을 쓰는 주요 기관을 적었고, 괄호 안은 맥 설치 파일이나 맥 지원 표기다. 괄호가 없는 기관은 그 제품을 쓰지만 맥 근거는 확인되지 않은 곳이다. 맥 근거의 세부는 이어지는 기관별 표에 있다.

| 제품 | 제작사 | 용도 | 쓰는 주요 기관(괄호는 맥 관련 표기) | 구라청소기 |
|---|---|---|---|---|
| V∗∗ap∗rt (V3/G3) | 위∗∗라 | 보안 프로그램 통합설치·관리 | 은행: K∗·하∗·우∗·농∗·IB∗·S∗·부∗·경∗·수∗·신∗(기업) 등. 카드: 현∗·하∗·우∗·N∗. 보험: 교∗·메∗츠·K∗손보·현∗해상. 증권: 미∗∗셋·K∗·신∗∗자. 공공: 홈∗스·건∗보험 EDI·4∗보험 | 없음 |
| Wi∗∗N-Del∗∗∗o G3 (G4는 무설치) | 위∗∗라 | 공동인증서 로그인·전자서명 | K∗(Mac OS X 10.6~15.6)·하∗·IB∗·새마∗금고(`del∗∗∗o-g3.pkg`)·현∗카드·하∗카드·N∗농∗카드·현∗해상(`del∗∗∗o.pkg`) | 없음 |
| To∗∗∗En n∗K∗y (+Cro∗∗∗X Service, "To∗∗∗En PC보안" 확장) | 라∗시∗어 (+이∗∗인) | 키보드 보안 | IB∗(맥 pkg 안내)·인터넷등∗소·건∗보험 징∗∗털·EDI. OS 미표기: 교∗·메∗츠·하∗·우∗국. 홈∗스는 현재 표에서 주석 처리 | 없음 |
| nP∗o∗e∗t Online Security V1 | 잉∗인터넷 | 개인방화벽·키보드보안·단말정보 | 삼∗·신∗(맥 dmg)·현∗·롯∗(OS X 11~)·우∗·B∗(Ke∗∗∗ypt 표기)·N∗농∗카드, 삼∗화재·현∗해상, IB∗, 미∗∗셋·신∗∗자, 인터넷등∗소(웹 모듈) | 없음 |
| Mag∗∗∗i∗e4NX / N∗S M∗g∗c∗ML Security / N∗S FileCrypt | 드림시∗∗티 | 공동인증서 전자서명, 홈∗스 전자서명·신고파일 암호화 | 홈∗스·나∗∗터·삼∗카드(Mag∗∗∗i∗eNX, Mac OS X 10.9 이상) | 없음 |
| Ah∗L∗b Safe Transaction | 안∗ | 맥에서는 개인방화벽·단말정보 | K∗·신∗·농∗·새마∗금고·하∗카드·N∗카드·교∗·K∗손보(`a∗∗x.dmg`)·건∗보험 징∗∗털 | 있음 |
| IN∗S∗∗E C∗o∗s∗eb EX | 이니∗ | 공동인증서 보안 | 농∗·광∗·교∗·신∗(기업). 부∗·수∗·S∗는 Hoax Eliminator 조사 | 있음 |
| IPin∗∗∗e LWS Agent | 인∗∗젠 | 단말정보 수집·부정접속 탐지 | 하∗·우∗(`IPin∗∗∗eAgent.pkg`)·IB∗·삼∗카드·우∗카드·홈∗스(`N∗S_IPin∗∗∗eAgent.pkg`) | 있음 |
| An∗S∗∗n4PC / Xec∗∗eWeb | 한∗위드(구 소프∗∗럼) | 공동인증서 보안 | 건∗보험 징∗∗털·EDI(`an∗s∗∗n4pc_mac_universal.pkg`)·롯∗카드(OS X 10.13~)·삼∗화재·우∗. Xec∗∗eWeb은 K∗손보 맥 제거 안내 | An∗S∗∗n 일부만 |
| M∗Sa∗eViewer (ePa∗e∗A∗∗R·ePa∗e∗a∗∗rRT 맥판, MD∗ Viewer) | 마∗∗니 | 문서 위변조 방지 출력 | 건∗보험 EDI(`M∗Sa∗eViewer.pkg`)·하∗ 기업(Mac 10.10 이상)·우∗(맥 설치 안내)·D∗손보(표기만). 홈∗스는 맥에서 행을 숨김 | 없음 |
| R∗∗N K (K∗p∗∗ad) | 라∗∗즈(인증서 DN의 O 값) | 대용량 파일 전송 | 홈∗스(`r∗∗nk-2018.pkg`)·나∗∗터 | 없음 |
| To∗∗∗En n∗∗eb | 라∗시∗어 | 화면 캡처 방지 | 건∗보험 EDI(`T∗∗eb_Installer.pkg`) | 없음 |
| K∗yS∗a∗p Biz / nx∗∗∗ele∗s(KSC∗∗∗∗elay) / To∗∗∗En nx∗ir∗∗∗ll | 라∗시∗어 | 공동인증, 인증서 폰 복사, 방화벽 | 우∗카드·메∗츠(OS 미표기). IB∗ 인증서 복사 맥판은 블로그 보고 | 없음 |
| SK∗∗rtService (S∗g∗∗∗rea) | 코스∗ | 증권 공동인증 | 유안∗(맥 `SK∗∗rtServiceSetup.dmg` 안내). 키∗·미∗∗셋·한∗∗자·K∗·신∗∗자는 OS 미표기 | 없음 |
| i-∗∗S | 쿠∗ | 타행 자료 수집(기업) | 하∗ 기업(Mac OS X 10.6 이상, JRE 필요) | 없음 |

맥판 근거가 없는 제품도 정리했다. 킹∗정보통신 K-∗e∗en∗e·I-D∗∗e∗se·Ki∗∗s Online Security, S∗∗tC∗mp Sec∗re K∗∗S∗r∗∗e(공식 사양이 맥북을 지원 환경에서 뺌 ([S∗∗tC∗mp](https://scsk.s∗∗tc∗mp.co.kr/main/productSpec.do))), P∗n∗a I∗∗acWebSE, 정∗∗4의 e∗C∗r∗∗orCl∗∗nt·e∗P∗FReader, 홈∗스 R∗x∗∗rt, ISP 결제 모듈이 여기에 해당한다. 이 제품들은 공식 페이지에 윈도우 설치 파일만 있으므로 맥 목록 대상이 아니다([K-∗e∗en∗e](https://w4.ki∗∗s.co.kr/k/kr/index.html), [정∗∗4](https://www.go∗.∗r/nlogin/v∗∗ap∗rt), [홈∗스](https://www.h∗m∗∗ax.go.kr/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html)).

### 은행: 9곳은 설치 없이 못 쓰고, 맥 지원표는 10년 전에 멈췄다

2026년 4월 한겨레 집계는 이렇다. **국∗·i∗·제∗·산∗·기∗ 5곳은 설치 없이, 우∗는 일부 서비스만, 하∗·신∗·농∗·수∗·부∗·경∗·전∗·광∗·제∗ 9곳은 설치해야** 인터넷뱅킹을 쓸 수 있다([한겨레](https://v.daum.net/v/20260414154127678?f=p)). 10월 국감 자료도 **19곳 중 17곳이 설치를 권장하고 9곳이 무설치 뱅킹을 지원하지 않는다**고 했다([딜사이트](https://dealsite.co.kr/articles/171164)). 다만 두 집계의 9곳이 같은 은행인지는 확인되지 않았다. "무설치 가능"에도 조건이 붙는다. K∗는 보안카드·이용PC지정 사용자에게 설치를 요구한다. IB∗는 Del∗∗∗o와 IPin∗∗∗e를 브라우저 인증서·OTP 사용자에게만 면제한다([K∗ C040629](https://obank.k∗∗tar.com/quics?page=C040629), [IB∗](https://mybank.ib∗.co.kr/uib/jsp/common/install_vp.jsp?P_name=IPin∗∗∗eLWS&url=https%3A%2F%2Fmybank.ib∗.co.kr%2Fuib%2Fjsp%2Fguest%2Fmain%2Fp_certi_oneID_login.jsp%3FchkMenuId%3DY)). 그래서 무설치 은행 고객의 맥에도 A∗∗x·IPin∗∗∗e·Del∗∗∗o가 남을 수 있다. 신∗ 기업뱅킹은 맥에서 설치가 반복되면 "로그인 항목 및 확장 프로그램"에서 은행 보안프로그램을 "백그라운드에서 허용"으로 바꾸라고 안내한다([신∗ bizbank](https://bizbank.s∗∗nh∗n.com/sw/w∗z∗∗ra/v∗∗ap∗rt/install20/install.html)). 이 안내는 이 프로그램들이 launchd 상주 서비스라는 점을 기관 스스로 확인해 준다.

| 은행 | 맥 사용자에게 요구·안내하는 것 | 근거 |
|---|---|---|
| K∗국∗ | V∗∗ap∗rt(자동설치), Del∗∗∗o G3, A∗∗x(맥은 방화벽·단말정보만). 키보드보안은 맥 미지원이라 가상키보드. 무설치 Del∗∗∗o G4·브라우저 인증서 있음 | (a) [C040629](https://obank.k∗∗tar.com/quics?page=C040629), [C040531](https://obank.k∗∗tar.com/quics?page=C040531), [C034282](https://obank.k∗∗tar.com/quics?page=C034282) |
| 신∗ | 개인 목록은 JS로 그려져 미확인. 채∗∗털: C∗o∗s∗eb·A∗∗x(맥 설치 파일)·To∗∗∗EnKey(맥은 가상키보드). 기업: A∗∗x 필수, V∗∗ap∗rt·C∗o∗s∗eb EX 선택. 맥 안내서에 `a∗∗x.dmg`·`A∗∗x.pkg`(검색 요약) | (a) [ebond](https://ebond.s∗∗nh∗n.com/sw/programSetGuide.html), [MacSettingGuide](https://ebond.s∗∗nh∗n.com/images/file/MacSettingGuide.pdf), [bizbank](https://bizbank.s∗∗nh∗n.com/sw/w∗z∗∗ra/v∗∗ap∗rt/install20/install.html) |
| 하∗ | 개인: To∗∗∗En n∗K∗y(E2E 확장)·IPin∗∗∗eLWS 필수, Del∗∗∗o G3·V∗∗ap∗rt 선택. 맥 언급은 없다. 기업: IPin∗∗∗eLWS(Mac 10.7.4 이상)·Del∗∗∗o G3·ePa∗e∗A∗∗R(Mac 10.10 이상)·i-∗∗S·V∗∗ap∗rt. To∗∗∗En은 맥 미지원 | (a) [개인](https://www.keb∗∗∗a.com/common/installSecurityModule.jsp), [기업](https://biz.keb∗∗∗a.com/common/rebuild/installSecurityModule.jsp) |
| 우∗ | 맥 전용 안내가 있다: V∗∗ap∗rt 삭제(`Uninstaller.app`), 공동인증서 보안 설치, IPin∗∗∗e(`IPin∗∗∗eAgent.pkg`), 위변조방지 설치. "맥OS에서 지원가능한 개인방화벽 프로그램이 없습니다". GuraKilla는 맥 안내를 An∗S∗∗n4PC·IPin∗∗∗e 3.0.0.3으로 기록 | (a) [CQSCT0065](https://spot.w∗or∗b∗∗k.com/pot/Dream?withyou=CQSCT0065), [0069](https://spot.w∗or∗b∗∗k.com/pot/Dream?withyou=CQSCT0069), [0078](https://spot.w∗or∗b∗∗k.com/pot/Dream?withyou=CQSCT0078), [0085](https://spot.w∗or∗b∗∗k.com/pot/Dream?withyou=CQSCT0085), [0099](https://spot.w∗or∗b∗∗k.com/pot/Dream?withyou=CQSCT0099); (b) [G](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md) |
| N∗농∗ | 필수: V∗∗ap∗rt, C∗o∗s∗eb EX, A∗∗x, To∗∗∗En n∗K∗y, IN∗S∗∗E Sandbox. 맥은 가상키보드. 맥OS 10.15 이상 | (a) [농∗](https://banking.no∗g∗y∗p.com/help_guide2.html?idx=1&idx2=5), [여성신문](https://www.womennews.co.kr/news/articleView.html?idxno=272620) |
| IB∗기업 | 필수: V∗∗ap∗rt·Del∗∗∗o G3·IPin∗∗∗eLWS·nP∗o∗e∗t Online. To∗∗∗En n∗K∗y 맥 pkg 안내가 있지만 macOS 11.2.4 이상은 미지원 | (a) [install_vp](https://mybank.ib∗.co.kr/uib/jsp/common/install_vp.jsp?P_name=IPin∗∗∗eLWS&url=https%3A%2F%2Fmybank.ib∗.co.kr%2Fuib%2Fjsp%2Fguest%2Fmain%2Fp_certi_oneID_login.jsp%3FchkMenuId%3DY), [CGUD204004](https://mybank.ib∗.co.kr/uib/jsp/guest/gud/CGUD204004_i_01.jsp) |
| S∗제∗ | 4종(제품명 없음), "매킨토시 지원" 표기 | (a) [S∗](https://open.s∗a∗∗∗∗dc∗ar∗ered.co.kr/service/programInstall) |
| i∗ | "현재 Mac OS는 보안프로그램 설치가 불필요"(검색 요약) | (a) [i∗](https://banking.i∗ba∗k.co.kr/com_ebz_setup.act) |
| 부∗ | V∗∗ap∗rt 맥 pkg(`v∗∗ap∗rt-2.pkg`), 삭제는 `Uninstaller.app`. 공동인증서·방화벽·키보드보안은 제품명 없음 | (a) [부∗](https://www.b∗s∗nb∗∗k.co.kr/ib20/mnu/BHPCSC354003004), [PDF](https://www.b∗s∗nb∗∗k.co.kr/vupload/csc/w∗z∗∗ra_V∗∗aP∗rt_%ED%94%84%EB%A1%9C%EA%B7%B8%EB%9E%A8%EC%95%88%EB%82%B4.pdf) |
| 경∗ | Mac V∗∗aP∗rt 다운로드(OS X 10.6~13) | (a) [경∗](https://www.kn∗∗nk.co.kr/ib20/mnu/BHPSRC030100000) |
| 광∗ | 고객센터 답변(2026-01): 맥에서 "은행거래가 불가능". 목록은 V∗∗ap∗rt·C∗o∗s∗eb EX·A∗∗x·IPin∗∗∗e(OS 미표기) | (a) [여성신문](https://www.womennews.co.kr/news/articleView.html?idxno=272620), [광∗](https://www.kj∗∗nk.com/ib20/mnu/CMMUTIL010111?P_name=IPin∗∗∗eLWS) |
| 전∗ | An∗S∗∗n4PC·To∗∗∗En n∗K∗y·nP∗o∗e∗t·IPin∗∗∗e, 모두 윈도만 표기 | (a) [전∗](https://ibs.jb∗∗nk.co.kr/SOLUTION_NOX.act) |
| 수∗ | V∗∗ap∗rt G3(`V∗∗ap∗rt-g3.pkg`, `Uninstaller`), 5종 구성. IN∗S∗∗E Web EX·IPin∗∗∗e는 URL로만 확인 | (a) [수∗](https://su∗y∗p-bank.com/ib20/mnu/PBM01668) |
| 새마∗금고 | Del∗∗∗o(`del∗∗∗o-g3.pkg`)와 A∗∗x(MAC용) 둘 다 필수. A∗∗x 삭제는 `응용 프로그램 > Ah∗L∗b > A∗∗x`의 Uninstaller | (a) [mgcheck](https://mgcheck.k∗∗c.co.kr/cmn/guid/cmnSecuInst.do) |
| 우∗국·신∗·씨∗·제∗·산∗ | 우∗국: To∗∗∗En n∗K∗y·nP∗o∗e∗t(맥 언급 없음). 신∗: URL에 `P_name=A∗∗x`. 씨∗: V∗∗ap∗rt(검색 요약), 소비자금융 철수 중. 제∗·산∗: 미확인 | (a) [우∗국](https://www.ep∗st∗∗∗k.go.kr/LNCTSP01AS.do), [신∗](https://bizbank.c∗.co.kr/sct/EI_SCT040101_01?P_name=A∗∗x), [씨∗](https://www.c∗∗i∗ank.co.kr/kr/CusSecnCnts0100.act) |
| 카∗오·토∗·케∗ | 개인 PC뱅킹 없음(케∗뱅크는 2023-03 종료, 기업 웹뱅킹은 유지) | (b) [CEO스코어데일리](https://ceoscoredaily.com/page/view/2023030715354665620)(검색 요약) |

### 증권·카드·보험: 카드는 nP∗o∗e∗t, 증권은 맥 파일이 보이지 않는다

**카드사는 nP∗o∗e∗t Online Security 일색이다.** 삼∗·신∗·현∗·롯∗·우∗·N∗농∗카드와 B∗카드(Ke∗∗∗ypt 표기)가 이 제품을 쓴다. 이 가운데 신∗카드는 맥용 **`nP∗o∗e∗tOnlineSecurityV1.dmg`**를 직접 내건다. 롯∗카드는 지원 OS를 **"OS X 11 ~"**로 적어, 카드사 가운데 맥 지원 표기를 비교적 최근에 갱신했다([신∗카드](https://www.s∗∗nh∗ncard.com/cconts/html/customer/CRP54000/CRP54410/2204199_101661.html), [롯∗카드](https://www.l∗t∗ecard.co.kr/pluginfree/pluginfreeInstall.jsp)). 결제 쪽에서 맥에 깔리는 것도 사실상 카드사 결제 인증 창의 nP∗o∗e∗t뿐이다. 신∗카드 안심클릭은 맥에서 설치 파일을 받아 실행하게 하고([신∗ 안심클릭](https://vbv.s∗∗nh∗ncard.com/d_secure/exeInstall01.html)), 2026년 블로그는 농∗카드 결제 화면에서 nP∗o∗e∗t 설치가 반복되는 문제를 다룬다([익스트림 매뉴얼](https://extrememanual.net/59812)). 반대로 K∗국∗카드 ISP는 "Windows PC에서만" 된다([gowid 가이드](https://docs.channel.io/gowid-guide/ko/articles/K∗%EA%B5%AD%EB%AF%BC-%EC%98%A8%EB%9D%BC%EC%9D%B8-%EA%B2%B0%EC%A0%9C-%EB%B0%8F-%EA%B0%84%ED%8E%B8-%EA%B2%B0%EC%A0%9C-%EB%93%B1%EB%A1%9D-47b5abc9)). PG사가 맥 플러그인을 설치한다는 근거는 찾지 못했다.

**증권사 공식 페이지에는 맥 설치 파일이 하나도 보이지 않았다.** 예외는 유안∗증권이 안내하는 S∗g∗∗∗rea `SK∗∗rtServiceSetup.dmg`다([유안∗](https://www.m∗∗∗set.com/m∗∗∗set/common/layerPop/CS_0400000_P2L1.jsp)). 증권사의 웹 보안 구성은 A∗∗x·S∗g∗∗∗rea 계열·V∗∗ap∗rt가 기본이다. 여기에 킹∗정보통신(K-∗e∗en∗e, I-D∗∗e∗se, Ki∗∗s Online Security)과 nP∗o∗e∗t가 더해진다([키∗](https://www.k∗w∗om.com/h/customer/financeguide/VSecInstallDownView), [미∗∗셋](https://securities.m∗r∗ea∗∗et.com/w∗z∗∗ra/v∗∗ap∗rt/install20/install.html?P_name=N∗S&url=%2F), [한∗∗자](https://securities.koreai∗∗∗∗∗me∗t.com/main/customer/systemdown/_static/TF04ef000002.jsp), [K∗증권 M-∗∗le](https://mablewide.k∗∗ec.com/go.able?linkcd=m17050000), [신∗∗자](https://www.s∗∗nh∗nsec.com/w∗z∗∗ra/v∗∗ap∗rt/install20/install_web.html?P_name=N∗S)). 맥 HTS로는 한∗∗자증권 '마카∗'(Mac App Store, 2024-03)이 있다([스마트투데이](https://www.smarttoday.co.kr/ko-kr/articles/46671)). 나∗증권 맥 HTS는 사용자 후기로만 확인되고, QR 로그인을 쓴다([클리앙](https://www.clien.net/service/board/cm_mac/19234020)). 두 앱 모두 보안 모듈을 함께 깐다는 근거는 없다.

**보험사는 제품 구성이 가장 다양하다.** 공식 맥 경로를 준 곳은 현∗해상과 K∗손보다. 현∗해상은 nP∗o∗e∗t 제거 경로를 `nP∗o∗e∗t > nP∗o∗e∗t Online Security V1 > N∗S > n∗su∗∗∗st.app`으로 적었다. Del∗∗∗o는 `del∗∗∗o.pkg`로 설치하고 "V∗∗aP∗rt > Uninstaller"로 지운다고 안내한다([현∗해상](https://direct.h∗.co.kr/service.do?m=6e00d72826)). K∗손보는 A∗∗x `a∗∗x.dmg`와 옛 Ah∗L∗b Online Security 방화벽 `a∗s∗ire∗∗ll.dmg`를 맥 다운로드로 걸어 두었다. Xec∗∗eWeb 맥 제거 안내(`Xec∗∗eWebUnified` 폴더의 `Uninstaller`)도 있다([K∗손보 통합보안](https://www.kb∗n∗∗re.co.kr/CU107030007.ec), [K∗손보 Mac](http://www.kb∗n∗∗re.co.kr/CU107030003.ec), [K∗손보 Xec∗∗eWeb 제거](http://www.kb∗n∗∗re.co.kr/pop/CU107020202.ec)). 메∗츠화재는 라∗시∗어 제품 일체를 쓴다(K∗yS∗a∗pBiz, To∗∗∗En n∗K∗y, To∗∗∗En NX∗ir∗∗∗ll, nx∗∗∗ele∗s). D∗손보는 M∗∗kA∗y MD∗ Viewer의 맥 지원을 적었지만 다운로드 칸은 "미지원"이다([메∗츠](https://www.mer∗∗zfire.com/install.do), [D∗손보](https://www.i∗b∗ns.com/crs/m∗∗ka∗y/html/MaInsta∗∗∗∗∗e.html)).

| 기관 | 요구 프로그램 | 맥 관련 | 근거 |
|---|---|---|---|
| 삼∗카드 | nP∗o∗e∗t, Mag∗∗∗i∗eNX(설치형과 무설치형), IPin∗∗∗e | 셋 다 Mac OS X 10.9 이상 | (a) [삼∗카드](https://www.s∗∗su∗gcard.com/personal/certification/security-program/UHPPCC0321M0.jsp) |
| 신∗카드 | nP∗o∗e∗t(통합보안, 안심클릭) | `nP∗o∗e∗tOnlineSecurityV1.dmg` 제공 | (a) [신∗카드](https://www.s∗∗nh∗ncard.com/cconts/html/customer/CRP54000/CRP54410/2204199_101661.html) |
| 현∗카드 | Del∗∗∗o G3, nP∗o∗e∗t, V∗∗ap∗rt | 2015 공지: Mac OS X 10.6 이상 | (a) [2015 공지](https://www.h∗∗∗daicard.com/cms_content/cp_notice/156308_notice_1.html) |
| 롯∗카드 | nP∗o∗e∗t V1.0, An∗S∗∗n | OS X 11~, An∗S∗∗n은 10.13~ | (a) [롯∗카드](https://www.l∗t∗ecard.co.kr/pluginfree/pluginfreeInstall.jsp) |
| 하∗카드 | V∗∗ap∗rt, Del∗∗∗o G3, A∗∗x, IPin∗∗∗e | 오래된 맥 표 | (a) [하∗카드](https://www.h∗n∗∗ard.co.kr/jsp/pcd/sa/OSA70000100P.jsp) |
| 우∗카드 | V∗∗ap∗rt, nP∗o∗e∗t·IPin∗∗∗eLWS·K∗yS∗a∗pBiz(필수) | 맥 정보 없음 | (a) [우∗카드](https://pc.w∗ori∗∗∗d.com/dcpc/yh2/mmb/mmb05/H1MMB205S00.do) |
| B∗카드 | nP∗o∗e∗t Ke∗∗∗ypt 표기 | OS X 10.8~10.11 | (a) [B∗카드](https://www.b∗∗ard.com/app/card/ContentsLinkActn.do?pgm_id=ind0773) |
| N∗농∗카드 | V∗∗ap∗rt, Del∗∗∗o G3, nP∗o∗e∗t, A∗∗x | 맥 결제 화면에서 nP∗o∗e∗t 반복 설치 보고 | (a) [N∗카드](https://card.no∗g∗y∗p.com/servlet/IpCoB014S.act); (b) [익스트림 매뉴얼](https://extrememanual.net/59812) |
| 교∗생명 | V∗∗ap∗rt, A∗∗x(필수), C∗o∗s∗eb EX V3, To∗∗∗En n∗K∗y | OSX 10.6~10.12 표 | (a) [교∗](https://www.ky∗∗o.com/dgt/web/dtm/sc/securityProgram/install/info) |
| 삼∗화재 | N∗S Launcher, An∗S∗∗n4PC, nP∗o∗e∗t | 표가 비어 있음 | (a) [삼∗화재](https://www.s∗∗su∗gfire.com/util/P_U04_00_00_001.html) |
| 현∗해상 | nP∗o∗e∗t, Del∗∗∗o | 맥 설치·제거 경로 안내 | (a) [현∗해상](https://direct.h∗.co.kr/service.do?m=6e00d72826) |
| K∗손보 | A∗∗x, AO∗ 방화벽, V∗∗ap∗rt, Xec∗∗eWeb | `a∗∗x.dmg`, `a∗s∗ire∗∗ll.dmg`, `Xec∗∗eWebUnified` | (a) [K∗손보](http://www.kb∗n∗∗re.co.kr/CU107030003.ec) |
| 키∗·미∗∗셋·한∗∗자·K∗·신∗∗자증권 | A∗∗x, S∗g∗∗∗rea 계열, V∗∗ap∗rt, nP∗o∗e∗t, Ki∗∗s, ePa∗e∗A∗∗R | 맥 설치 파일 미노출(접속 UA 한계 가능) | (a) 위 본문 출처 |

### 공공기관: 홈∗스는 다섯 개를 '선택 설치'로 내건다

맥 설치 파일이 공식 JS에 직접 적혀 있어 가장 확실한 곳은 공공기관이다. **홈∗스 통합설치 페이지는 맥 분기에서 `Mag∗∗∗i∗e4NX.pkg`, `NTSM∗g∗c∗MLSecurityNP.pkg`, `r∗∗nk-2018.pkg`, `N∗S_IPin∗∗∗eAgent.pkg`와 V∗∗ap∗rt를 "필요할 경우에만 선택적으로 설치"하는 항목으로 보여 준다.** 증명서 위변조 방지(`M∗Sa∗eViewer.pkg`) 행은 맥에서 숨긴다. To∗∗∗En(`n∗k∗y.pkg`)과 N∗S-CRYPTO(`N∗S∗∗∗eC∗∗ptNP.pkg`)는 다운로드 함수만 남기고 표에서 주석 처리했다([홈∗스](https://www.h∗m∗∗ax.go.kr/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html)). 주석 처리된 두 패키지는 예전에 설치한 맥에 남아 있을 수 있다. 간편인증·브라우저 인증서·금융인증서로 로그인하면 홈∗스도 설치가 필요 없다([lainyzine](https://www.lainyzine.com/ko/article/h∗m∗∗ax-on-macos/)).

| 사이트 | 맥에서 확인된 설치 프로그램 | 근거 |
|---|---|---|
| 홈∗스 | V∗∗ap∗rt, Mag∗∗∗i∗e4NX, N∗S M∗g∗c∗ML, R∗∗N K, IPin∗∗∗e(모두 선택). M∗Sa∗eViewer는 맥에서 숨김. n∗k∗y·N∗S∗∗∗eC∗∗pt는 주석 처리 | (a) [홈∗스 JS](https://www.h∗m∗∗ax.go.kr/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html) |
| 정∗∗4 | 맥 접속에도 .exe만 나온다(An∗S∗∗n4PC 1.1.4.4, To∗∗∗En n∗K∗y 1.0.0.90, e∗C∗r∗∗orCl∗∗nt, e∗P∗FReader, D∗∗T5). 2017년 맥 페이지에는 `an∗s∗∗n4pc_mac_universal.pkg`가 있었다 | (a) [정∗∗4](https://www.go∗.∗r/nlogin/v∗∗ap∗rt), [2017 공지](https://www.go∗.∗r/portal/ntcItm/39697) |
| 인터넷등∗소 | `To∗∗∗En_n∗K∗y_Installer.pkg`(macDaemonVer 1.0.1.8)와 nP∗o∗e∗t pluginfree JS. 발급 출력은 맥 미지원이라는 보고가 있다 | (a) [등∗소 JS](https://www.i∗∗s.go.kr/index.jsp); (b) [헤럴드경제](https://biz.heraldcorp.com/article/3350786) |
| 건∗보험 징∗∗털 | A∗∗x(`a∗∗x.dmg#A∗∗x.pkg`), An∗S∗∗n4PC, To∗∗∗En n∗K∗y(선택). Safari 8 이상은 설치 없이 이용 가능 | (a) [s∗∗n FAQ](https://s∗∗n.n∗∗s.or.kr/jpcb/JpCbb00101.do) |
| 건∗보험 EDI | V∗∗ap∗rt, An∗S∗∗n4PC, A∗∗x, To∗∗∗En n∗K∗y, To∗∗∗En n∗∗eb(`T∗∗eb_Installer.pkg`), M∗Sa∗eViewer(`M∗Sa∗eViewer.pkg`) | (a) [EDI](https://edi.n∗∗s.or.kr/webedi/w∗z∗∗ra/v∗∗ap∗rtG3/install20/install_pc.jsp) |
| 4∗보험 정보연계센터 | V∗∗ap∗rt 맥 pkg만 있고 나머지는 .exe. 샘플 페이지일 가능성이 있다 | (a) [4∗∗su∗e](https://www.4∗∗su∗e.or.kr/solution/w∗z∗∗ra/v∗∗ap∗rt/install20/install_4∗∗su∗e.html) |
| 나∗∗터 | 하드디스크·보안토큰 인증서를 쓰면 `Mag∗∗∗i∗e4NX_230913.pkg`(MacClientVersion 1.0.0.18). R∗∗N K Upload | (a) [ML∗W∗b_Config.js](https://www.g2∗.go.kr/Mag∗∗∗i∗e4Web/ML∗W∗b/js/ML∗W∗b_Config.js) |
| 전∗∗송 | macOS Catalina 이상, "인증·보안 프로그램 설치 필요"(제품명 미확인, 검색 요약) | (a) [설명서](https://e∗∗s.s∗ou∗t.go.kr/psp/help/e∗∗s_s∗ou∗t_manual_v1.1.pdf) |
| 그 밖(제3자 조사) | 위∗스·고∗∗4·우∗국예금: To∗∗∗En n∗K∗y. 고∗∗4·전∗∗송·4∗보험·병무∗: An∗S∗∗n4PC. 이택∗: A∗∗x·nP∗o∗e∗t. 복지∗·특허∗: nP∗o∗e∗t | (b) [Hoax Eliminator README](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/README.md) |

정책은 설치형을 줄이는 쪽으로 움직이지만 끝난 곳은 없다. 국정원 가이드(2026-11-16)는 다음을 요구한다. 전자서명 SW는 클라우드 공동인증서로 바꾸고, 키보드·문서보안은 무설치를 먼저 검토하고, 설치가 필요한 프로그램은 로그인 흐름이 아니라 자료실에서 골라 받게 한다. 그러나 **모든 사이트에 공통으로 적용되는 완료일은 없다**([데일리시큐](https://www.dailysecu.com/news/articleView.html?idxno=209557)). 금융권은 2025년 범부처 대책에 따라 "연말까지 전면 전환" 지침을 받았다고 보도됐지만([보안뉴스](http://www.boannews.com/news/articleView.html?idxno=142897)), 10월 국감 시점에도 은행 9곳이 무설치 뱅킹을 제공하지 않았다. 새 설치는 줄겠지만, 이미 깔린 흔적을 지우는 수요는 남는다(c).

## 2. 공식 문서는 앱 폴더에서 멈추고, 나머지는 두 제3자 기록이 채운다

공개 자료의 근거는 세 층이다. 제작사와 기관 문서(a)는 설치 파일 이름, `/Applications` 아래 앱 폴더, 제작사 제거 앱 위치까지만 말한다. 이보다 깊이 들어간 예외는 둘뿐이다. 잉∗인터넷 FAQ가 루트 인증서 이름(I∗∗A Internet Co., Ltd. G3)을 밝혔고, 라∗시∗어 FAQ가 가상 키보드 드라이버 승인 절차를 밝혔다. launchd 레이블과 plist 경로, pkg 영수증 ID, 인증서 DN은 두 제3자 저장소가 거의 전부를 채운다.

**GuraKilla(이하 G)**는 은행이 배포한 공식 pkg를 macOS 26.6.2 VM에 설치해 설치 전후를 비교하고 바이너리 문자열까지 읽은 기록이다(2026-11). 가장 정밀하지만 두 가지 한계가 있다. VM의 SIP가 꺼져 있었고, **저장소에 라이선스가 없어 코드와 정의 파일은 쓸 수 없고 사실만 참고할 수 있다**([G 저장소](https://github.com/hjun1052/gurakilla), [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md), [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)). **Hoax Eliminator for Mac(이하 B)**는 28개 제품을 다룬다. "제작사 설치 파일을 풀어서 확인"했다고 하지만 근거 문서(ANALYSIS.md)는 공개되지 않았다. 경로에 glob을, 인증서에는 이름 부분 일치를 쓰고, 지금은 404인 다른 저장소에서 목록을 시작했다([B Security.swift](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/HoaxEliminatorForMac/Sources/Security.swift)). 2019년에 멈춘 **MacSAFER(이하 M)**는 NPAPI 시절 경로와 제작사 제거 앱 위치를 담고 있고, 목록을 원격 JSON에서 받는다([M plugins.json](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)). 인증서 지문은 **fake-root.github.io**가 원본 `.cer`와 함께 공개하지만, 어느 OS에서 모았는지는 밝히지 않는다([fake-root](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs)). 넷 중 어느 것도 구라청소기의 매칭 방식(규칙 2·3·5)을 쓰지 않는다. 그러므로 아래 값은 모두 **맥 실측으로 확정할 후보**다.

이 층을 가로지르는 사실이 두 가지 있다.

첫째, **윈도우 인증서는 맥 인증서가 아니다.** A∗∗x의 경우 윈도우판 루트는 고정 `O=A∗∗xRoot2`이다. 개발 맥에서는 맥마다 생성되는 `A∗∗xLocalCA`가 나왔고, G의 맥 설치본에서는 다시 `A∗∗xRoot2`가 나왔다. 맥 A∗∗x에도 적어도 두 형태가 있다는 뜻이다([fake-root #382](https://github.com/fake-root/fake-root.github.io/issues/382), [G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)). 위∗∗라도 마찬가지다. 윈도우에서는 고정 `W∗Z∗∗RA-CA-SHA1` 등을 쓰지만, 맥 VM에서는 설치마다 새로 만드는 `V∗∗AP∗RT-CA`가 나왔다([fake-root usages.json](https://github.com/fake-root/fake-root.github.io/blob/main/src/usages.json), [G VM](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run1/w∗z∗∗ra-v∗∗ap∗rt/1-installed.json)).

둘째, **제작사 제거 앱은 체계적으로 덜 지운다.** 보고된 맥 제거 앱 가운데 `pkgutil --forget`까지 하는 것은 하나도 없다. 루트 인증서를 지우는 것은 A∗∗x(SHA-1로)와 nP∗o∗e∗t(이름으로)뿐이다. V∗∗ap∗rt 제거 앱은 plist만 지우고 앱 폴더·인증서·영수증을 모두 남긴다([G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)). 영수증이 남으므로 탐지는 지금처럼 경로 존재로 해야 한다. 그리고 남은 흔적이 바로 이 앱이 쓸모 있는 이유다.

### 2.1 위∗∗라 V∗∗ap∗rt: 설치할 때마다 루트가 하나씩 쌓인다

| 흔적 | 값 | 등급·출처 |
|---|---|---|
| 설치 파일 | `v∗∗ap∗rt-g3.pkg`(K∗·하∗·신∗ 기업), `V∗∗ap∗rt-g3.pkg`(수∗), `v∗∗ap∗rt-2.pkg`(부∗), `v∗∗ap∗rt.pkg`(건∗보험 EDI·4∗보험) | (a) [수∗](https://su∗y∗p-bank.com/ib20/mnu/PBM01668), [부∗ PDF](https://www.b∗s∗nb∗∗k.co.kr/vupload/csc/w∗z∗∗ra_V∗∗aP∗rt_%ED%94%84%EB%A1%9C%EA%B7%B8%EB%9E%A8%EC%95%88%EB%82%B4.pdf), [EDI](https://edi.n∗∗s.or.kr/webedi/w∗z∗∗ra/v∗∗ap∗rtG3/install20/install_pc.jsp); (b) [G products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json) |
| 앱 폴더 | `/Applications/V∗∗ap∗rt` | (a) [우∗ CQSCT0065](https://spot.w∗or∗b∗∗k.com/pot/Dream?withyou=CQSCT0065), 부∗ PDF; (b) G·B·M·[익스트림 매뉴얼](https://extrememanual.net/59812) |
| 제작사 제거 앱 | `/Applications/V∗∗ap∗rt/Uninstaller.app`(K∗·하∗ 빌드, 번들 `com.w∗z∗∗ra.uninstaller.Uninstaller`), `/Applications/V∗∗ap∗rt/V∗∗ap∗rtUninstaller.app`(신∗ 빌드) | (a) 우∗·부∗·수∗(Uninstaller.app); (b) [G](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)(신∗ 빌드) |
| 실행 파일 | `/Applications/V∗∗ap∗rt/v∗∗ap∗rt.app/Contents/MacOS/v∗∗ap∗rt`, 번들 ID `com.w∗z∗∗ra.vp∗0ha∗∗l∗r` 3,8,6,6, x86_64 전용, 팀 `C86MGS2A3T`. 프로세스는 사용자 권한으로 돈다 | (b) [G VM](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run1/w∗z∗∗ra-v∗∗ap∗rt/1-installed.json), [MacRumors 2018](https://forums.macrumors.com/threads/finder-minimizing-glitch-frequent-freezing.2109008/) |
| launchd | `/Library/LaunchAgents/com.w∗z∗∗ra.v∗∗ap∗rt.plist`는 앱 안 `Contents/Resources/com.w∗z∗∗ra.v∗∗ap∗rt.plist`를 가리키는 **심볼릭 링크**다. Label `com.w∗z∗∗ra.v∗∗ap∗rt`, gui 도메인, KeepAlive(종료해도 5초 안에 다시 뜬다) | (b) G VM, [installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md) |
| pkg 영수증 | `com.w∗z∗∗ra.vp∗0ha∗∗l∗r`(설치 위치 `Applications/V∗∗ap∗rt`) | (b) G VM; B는 접두어 |
| 지원 폴더 | `/Library/Application Support/w∗z∗∗ra/v∗∗ap∗rt`(VM 설치 직후 비교에는 나오지 않음) | (b) [G Registry](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift)·B |
| 인증서 | `CN=V∗∗AP∗RT-CA,O=W∗Z∗∗RA,C=KR`: 자체 서명 CA, **설치마다 새로 생성**(notBefore = 설치 시각, 유효 20년), 재설치할 때마다 하나씩 더 쌓인다. `CN=127.0.0.1,O=W∗Z∗∗RA,C=KR`: V∗∗AP∗RT-CA가 발급한 leaf(CA 아님). 둘 다 System 키체인, 관리자 신뢰(CA는 trustRoot, leaf는 trustAsRoot). Firefox NSS DB에도 넣는다 | (b) G VM, [cleanup-verification.md](https://github.com/hjun1052/gurakilla/blob/main/research/cleanup-verification.md) |
| 구형 | `/Library/Internet Plug-Ins/V∗∗ap∗rt.plugin` | (b) B·M·[ssumer 2015](https://ssumer.com/qa-%EA%B8%B0%EC%97%85%EC%9D%80%ED%96%89-%EB%A7%A5-%EC%82%AC%ED%8C%8C%EB%A6%AC-%EB%98%90%EB%9D%BC%EC%9D%B4-%ED%94%8C%EB%9F%AC%EA%B7%B8%EC%9D%B8-%EC%82%AD%EC%A0%9C-%EB%B0%A9%EB%B2%95/) |
| 로컬 포트 | 16106(블로그), 16105(농∗ FAQ) | (b) 익스트림 매뉴얼; (a) [농∗ FAQ](https://banking.no∗g∗y∗p.com/faq.html) |
| 윈도우판 참고 | 고정 `CN=W∗Z∗∗RA-CA-SHA1,O=W∗Z∗∗RA,C=KR`(SHA-1 `04C604DDC5D3D37B389D086FFF0DEAE0FD9F52A0`) 외 3종. 2026 윈도우판은 `V∗∗ap∗rt-CA`. 맥에서는 확인되지 않음 | (b) [fake-root](https://github.com/fake-root/fake-root.github.io/blob/main/src/certs.json), [addsoft](https://blog.addsoft.co.kr/post/del∗∗∗o-g3-v∗∗ap∗rt-w∗z∗∗ra) |

G는 VM에서 제작사 제거 앱을 직접 돌려 봤다. **제거 앱은 plist를 내리고 지우는 것이 전부였다.** 스크립트에는 잘못된 경로(`/Applications/Del∗∗∗o/v∗∗ap∗rt.app/...`)가 들어 있어 오류가 찍혔다. 같은 제거 스크립트가 Del∗∗∗o에도 들어 있고, K∗yS∗a∗p NX Biz용 `k∗ys∗a∗pnxbiz.sh`도 포함돼 있다([G vendor.log](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/vendor/vendor-w∗z∗∗ra-v∗∗ap∗rt/vendor.log)). 구현 메모로 두 가지를 적는다(c). LaunchAgent가 심볼릭 링크이므로 앱 폴더를 먼저 지우면 깨진 링크가 남는다. 따라서 탐지와 삭제 모두 링크를 따라가지 않는 방식(lstat)이어야 한다. 또 V∗∗AP∗RT-CA가 여러 개일 수 있으므로 매칭된 것을 모두 찾아야 한다.

### 2.2 위∗∗라 Del∗∗∗o G3: 제거 앱 이름이 출처마다 다르다

| 흔적 | 값 | 등급·출처 |
|---|---|---|
| 설치 파일과 맥 지원 | `del∗∗∗o-g3.pkg`(새마∗금고), `del∗∗∗o.pkg`(현∗해상). K∗는 Mac용 Wi∗∗N Del∗∗∗o G3의 지원 범위를 OS X 10.6~15.6으로 적었다. G4는 브라우저 저장소를 쓰는 무설치 방식 | (a) [새마∗금고](https://mgcheck.k∗∗c.co.kr/cmn/guid/cmnSecuInst.do), [현∗해상](https://direct.h∗.co.kr/service.do?m=6e00d72826), [K∗ C034282](https://obank.k∗∗tar.com/quics?page=C034282) |
| 앱 폴더 | `/Applications/Del∗∗∗o` | (b) G·B·[lieps 2020](https://blog.lieps.kr/2020/02/blog-post_10.html)·[익스트림 매뉴얼 55037](https://extrememanual.net/55037)·MacRumors 2018 |
| 제작사 제거 앱 | **세 가지로 엇갈린다.** `Del∗∗∗oUninstaller.app`(G, 2025 블로그), `Uninstaller.app`(M 2018), 현∗해상은 "응용프로그램 > V∗∗aP∗rt > Uninstaller" | (a) 현∗해상; (b) [G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md), [M](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json) |
| launchd | `/Library/LaunchAgents/com.w∗z∗∗ra.del∗∗∗o.plist` → `/Applications/Del∗∗∗o/del∗∗∗o.app/Contents/MacOS/del∗∗∗o`(2018 보고). Label `com.w∗z∗∗ra.del∗∗∗o` | (b) [MacRumors 2018](https://forums.macrumors.com/threads/finder-minimizing-glitch-frequent-freezing.2109008/), [G Registry](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift) |
| pkg 영수증 | `com.w∗z∗∗ra.del∗∗∗o` | (b) G·B |
| 지원 폴더 | `/Library/Application Support/w∗z∗∗ra/del∗∗∗o` | (b) G·B |
| 인증서 | `CN=DEL∗∗∗O-CA,O=W∗Z∗∗RA,C=KR`와 이 CA가 발급한 `127.0.0.1` leaf. 생성 방식은 V∗∗ap∗rt와 같은 구조로 보이지만 확인되지 않음 | (b) G DN, B(이름 "DEL∗∗∗O"); 생성 방식 (c) |
| 설치 스크립트 동작 | `killall firefox` 실행 | (b) G |
| 부속 | Del∗∗∗o CertConverter `/Applications/CertConverter.app`(국∗은행 인증서 변환) | (b) B만 |

G는 Del∗∗∗o를 VM에 설치한 뒤 자기 방식으로 지웠고, 잔여물이 남지 않았다([cleanup-verification.md](https://github.com/hjun1052/gurakilla/blob/main/research/cleanup-verification.md)). 제거 앱 이름이 버전마다 다르므로, 카탈로그에는 제거 앱 이름 대신 `/Applications/Del∗∗∗o` 폴더 단위로 넣는 편이 안전하다(c). 다만 `/Library/Application Support/w∗z∗∗ra`라는 상위 폴더는 V∗∗ap∗rt와 함께 쓴다.

### 2.3 To∗∗∗En n∗K∗y와 Cro∗∗∗X Service: 키보드보안 하나가 두 제품을 깐다

To∗∗∗En n∗K∗y 맥판은 설치 과정에서 이∗∗인 Cro∗∗∗X Service를 자동으로 함께 깐다. 루트 인증서를 넣는 쪽은 n∗K∗y가 아니라 Cro∗∗∗X다([G compatibility-matrix](https://github.com/hjun1052/gurakilla/blob/main/research/compatibility-matrix.md)).

| 흔적 | 값 | 등급·출처 |
|---|---|---|
| 설치 파일 | `To∗∗∗En_n∗K∗y_Installer.pkg`(라∗ 공식·인터넷등∗소·건∗보험), `To∗∗∗En n∗K∗y.pkg`(IB∗) | (a) [라∗ 다운로드](https://faq.to∗∗∗en.co.kr/n∗K∗y/download/download.html), [등∗소](https://www.i∗∗s.go.kr/index.jsp), [IB∗](https://mybank.ib∗.co.kr/uib/jsp/guest/gud/CGUD204004_i_01.jsp) |
| 앱 폴더(제거 앱만 있음) | `/Applications/To∗∗∗En n∗K∗y`. 제거 앱 `TKUn∗∗∗ta∗l.app`(번들 `com.r∗∗nsecure.TKUn∗∗∗ta∗l`), 강제 제거 앱 `T∗∗l∗Cl∗an∗r.app`(지우는 목록 비공개) | (a) [라∗ FAQ](http://faq.to∗∗∗en.co.kr/n∗K∗y/page/damage_mac.htm); (b) G·M·B |
| 실행 파일 폴더 | `/Library/Application Support/r∗∗nsecure/To∗∗∗En n∗K∗y`(`T∗K_Daemon`, `T∗K_UserAgent.app`, `T∗Ag∗∗t.app`, `TKP∗∗f.app`, 팀 `9TKT2BJHQF`) | (b) [G VM](https://github.com/hjun1052/gurakilla/blob/main/research/vm-test/run2/to∗∗∗en-n∗k∗y/1-installed.json), B |
| launchd 3개 | `/Library/LaunchDaemons/com.r∗∗n.to∗∗∗en.n∗k∗y.plist`(Label 같음, system, root), `/Library/LaunchAgents/com.r∗∗n.agent.to∗∗∗en.n∗k∗y.plist`(gui), `/Library/LaunchAgents/com.r∗∗n.to∗∗∗en.UserAgent.plist`(gui). 모두 RunAtLoad·KeepAlive | (b) G VM; 데몬 plist는 다른 실제 맥에서도 관찰됨 [slack.green](https://slack.green/en/blog/how-to-check-if-work-mac-is-monitored) |
| pkg 영수증 | `com.r∗∗nsecure.pkg.n∗k∗y`(신∗·하∗·IB∗ pkg 모두 같음). B는 `com.r∗∗n.to∗∗∗en.n∗k∗y`도 적음 | (b) G VM, [products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json); B |
| 커널 확장 | `/Library/Extensions/T∗∗HD.kext`. 서명 팀이 `Z4BS3F3UYR`로 앱 팀과 다르다. `TKU∗∗D.kext`는 G 레지스트리에만 있고 설치에서 관찰되지 않았다. 제작사 제거 앱은 문자열로 보면 `/System/Library/Extensions`에서만 지운다 | (a) [라∗ FAQ 드라이버 승인](https://faq.to∗∗∗en.co.kr/n∗K∗y/page/driver_set.html); (b) G VM, [uninstallation.md](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) |
| 플러그인 링크 | `/Library/Internet Plug-Ins/npr∗∗nto∗∗∗enex.plugin`(G는 n∗K∗y, B는 Cro∗∗∗X 소속으로 분류) | (b) G·B |
| 설치 잔여 사본 | `/Library/T∗K_Daemon`, `/Library/T∗K_Daemon2`, `/Library/T∗K_Daemon3`, `/Library/T∗K_UserAgent.app`, `/Library/T∗∗HD.kext`, `/Library/TKU∗∗D.kext`, `/Library/com.r∗∗n.to∗∗∗en.UserAgent.plist` | (b) B만. G는 작성자 맥에서는 이미 정리돼 있었다고 적음 |
| 아키텍처 | 인텔 전용, macOS 27부터 Rosetta를 먼저 설치해야 함 | (a) [라∗ FAQ Rosetta](https://faq.to∗∗∗en.co.kr/n∗K∗y/page/rosetta_set.html) |
| 구형 To∗∗∗En Key | `/Library/Internet Plug-Ins/k∗y∗roPlugIn.plugin`(수동 삭제 안내) | (a) [라∗ FAQ](http://faq.to∗∗∗en.co.kr/page/mac_era.htm) |
| Cro∗∗∗X 폴더 | `/Applications/Cro∗∗∗X`(하위 `cro∗∗∗x`, `to∗∗∗enex`), `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X` | (b) G VM, M, B(하위 폴더만) |
| Cro∗∗∗X 제거 앱 | `/Applications/Cro∗∗∗X/cro∗∗∗x/UnInstallCro∗∗∗XService.app`, `/Applications/Cro∗∗∗X/to∗∗∗enex/UnInstallCro∗∗∗X.app`. 번들 ID가 템플릿 그대로인 `com.yourcompany.*`, 팀 `W77CBPNBYQ` | (b) G VM, M |
| Cro∗∗∗X launchd | `~/Library/LaunchAgents/kr.co.i∗il∗∗e.cro∗∗∗x-service.plist`(사용자 홈에 있어 계정마다 있을 수 있음), Label `kr.co.i∗il∗∗e.cro∗∗∗x-service` → `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/cro∗∗∗x/Cro∗∗∗XService` | (b) G VM |
| Cro∗∗∗X 영수증 | `kr.co.i∗il∗∗e.pkg.Cro∗∗∗XPackage`, `kr.co.i∗il∗∗e.pkg.Cro∗∗∗XServicePackage` | (b) G VM; B 접두어 |
| 브라우저 연결 | `/Library/Google/Chrome/NativeMessagingHosts/kr.co.r∗∗n.to∗∗∗enex.json`, `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.r∗∗n.to∗∗∗enex.firefox.json`. 어느 제작사 제거 앱도 지우지 않는다 | (b) G VM, B |
| 중첩 설치 사본 | `/Library/r∗∗n_to∗∗∗enex_Install.pkg`, `/Library/Cro∗∗∗XService_Install.pkg` | (b) B(경로), G(설치 프로그램 문자열) |
| Cro∗∗∗X 인증서 | `CN=i∗iL∗∗E Cro∗∗∗X RootCA2,O=i∗iL∗∗E Co.\, Ltd.,L=Seoul,ST=Some-State,C=KR`: 자체 서명, 2018-10-10~2099-12-31, **패키지에 든 고정 인증서**, System 키체인·관리자 신뢰. SHA-256 `22:EC:41:46:…:6A:43`(G 맥 VM). SHA-1 `DC2F16A0E1AF8FAF0D3E93EAC9ACA7315A409C79`(fake-root, OS 미기재, DN·유효기간 일치) | (b) G VM; (b) [fake-root](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs) |

조사 노트 사이에 어긋난 부분이 있다. 키보드보안 노트는 "SHA-1을 공개 자료에서 찾지 못했다"고 적었다. 그런데 인증서 노트는 fake-root의 `.cer`에서 같은 DN·같은 유효기간을 가진 인증서의 SHA-1을 직접 계산해 두었다. fake-root `.cer`의 SHA-256을 계산해 G의 값과 맞춰 보면, 설치 없이 이 SHA-1을 맥 값으로 확정할 수 있다(c). 또 하나, 익스트림 매뉴얼은 `/Applications/r∗∗nk/`를 To∗∗∗En n∗K∗y 경로로 적었지만 이것은 라∗∗즈의 R∗∗N K다(M·B·G가 모두 R∗∗N K로 분류). **r∗∗nk를 n∗K∗y 흔적으로 묶으면 안 된다**([M](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json), [G Registry](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift)).

### 2.4 nP∗o∗e∗t Online Security V1: 공식 경로는 있지만 데몬 경로와 영수증은 없다

| 흔적 | 값 | 등급·출처 |
|---|---|---|
| 설치 파일 | `nP∗o∗e∗tOnlineSecurityV1.dmg` 안의 `nP∗o∗e∗tOnlineSecurityV1.pkg` | (a) [I∗∗A FAQ 설치](https://cs.np∗o∗e∗t.com/faq/1_3_3.html), [신∗카드](https://www.s∗∗nh∗ncard.com/cconts/html/customer/CRP54000/CRP54410/2204199_101661.html) |
| 앱 폴더 | `/Applications/nP∗o∗e∗t/nP∗o∗e∗t Online Security V1` | (a) [I∗∗A FAQ 삭제](https://cs.np∗o∗e∗t.com/faq/1_3_4.html), [현∗해상](https://direct.h∗.co.kr/service.do?m=6e00d72826); (b) G |
| 제작사 제거 앱 | `/Applications/nP∗o∗e∗t/nP∗o∗e∗t Online Security V1/N∗S/n∗su∗∗∗st.app` | (a) I∗∗A FAQ, 현∗해상; (b) G·M·[dobiho](https://dobiho.com/50126/) |
| launchd | Label `com.np∗o∗e∗t.n∗s∗∗t∗∗mn`(system, RunAtLoad). **plist 경로는 공개 자료에 없다.** `/Library/LaunchDaemons/com.np∗o∗e∗t.n∗s∗∗t∗∗mn.plist`일 가능성이 높다 | (b) [G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md); 경로 (c) |
| 프로세스 | `n∗s∗∗t∗∗mn`이 CPU를 99.8%까지 썼다는 보고 | (b) [dobiho](https://dobiho.com/50126/) |
| 번들·팀 | `com.np∗o∗e∗t.no∗∗∗in`, `com.np∗o∗e∗t.n∗sui∗∗t`, 팀 `R2PBZJ465V`, x86_64 전용 | (b) [G Registry](https://github.com/hjun1052/gurakilla/blob/main/GuraKilla/Engine/Registry.swift), products.json |
| pkg 영수증 | `com.np∗o∗e∗t.np∗o∗e∗tOnlineSecurityV1.*` **32개**(예: `…kernel.pkg`). 전체 ID 목록은 공개되지 않음 | (b) [G products.json](https://github.com/hjun1052/gurakilla/blob/main/research/products.json) |
| 시스템 확장 | 네트워크 시스템 확장 `com.np∗o∗e∗t.no∗∗w`(팀 R2PBZJ465V). kext 패키지도 설치한다. "제작사 앱만 비활성화 가능" | (b) [G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) |
| 인증서 | `CN=I∗∗A Internet Co.\, Ltd. G3,OU=I∗∗A Internet Co.\, Ltd. - For Authorized use only,O=I∗∗A Internet Co.\, Ltd.,C=KR`, **사용자 도메인 신뢰**로 관찰됨. 제작사 FAQ는 로그인 또는 시스템 키체인에서 "항상 신뢰"로 바꾸라고 안내한다. 예전 판은 G2. 로그인 키체인에 `PF∗ V2`도 있다. 고정인지 생성형인지, SHA-1, 자체 서명 여부는 모두 확인되지 않음 | (a) [I∗∗A FAQ 1_2_7](https://cs.np∗o∗e∗t.com/faq/1_2_7.html)(이름); (b) G DN, [삼∗ 협력사 가이드](https://cpc.sec.s∗∗su∗g.net/guidePcAuthorityKO.jsp) |
| 백그라운드 항목 | 알림에 "I∗∗A Internet Co., Ltd"로 표시 | (b) [JuneTein](https://www.junetein.com/blog/%EB%A7%A5%EB%B6%81-%EB%B0%B1%EA%B7%B8%EB%9D%BC%EC%9A%B4%EB%93%9C-%ED%95%AD%EB%AA%A9%EC%9D%B4-%EC%B6%94%EA%B0%80%EB%90%A8-nP∗o∗e∗t-%EC%82%AD%EC%A0%9C) |
| B만 적은 경로 | `/Library/Application Support/nP∗o∗e∗t`, `/Library/Application Support/I∗∗A*`, `/Library/PrivilegedHelperTools/com.np∗o∗e∗t.*`(G는 이 위치에 없다고 관찰), `~/Library/Preferences/com.np∗o∗e∗t.*` 등 glob | (b) B |
| 구형·부속 | N∗ti∗∗n 제거 앱 `/Applications/nP∗o∗e∗t N∗ti∗∗n/n∗ti∗∗n Uninstaller.app`(M). S∗∗u∗og `/Applications/nP∗o∗e∗t SLM`, `npe∗∗s∗lu∗∗n.plugin`, `~/INC∗∗n∗e∗∗et`, 영수증 `com.np∗o∗e∗t.np∗o∗e∗tEfds`(B만) | (b) M, B |

G에 따르면 제작사 제거 앱 `n∗su∗∗∗st`는 **인증서를 이름으로(`security delete-certificate -c`)** System과 로그인 키체인에서 지운다. kext·시스템 확장 처리 코드도 들어 있지만 영수증은 남긴다. 블로그들이 흔히 권하는 `sudo rm -rf /Applications/nP∗o∗e∗t`는 시스템 확장, 데몬, 인증서, 영수증을 모두 남긴다([velog](https://velog.io/@maliethy/mac-nP∗o∗e∗t-terminal%EC%97%90%EC%84%9C-%EC%82%AD%EC%A0%9C%ED%95%98%EA%B8%B0)). G 자료에는 이 정보가 VM 시험이 아닌 기존 설치본 관찰에서 나왔다고 적혀 있다. 다섯 묶음 가운데 실측 공백이 가장 크다.

### 2.5 Mag∗∗∗i∗e4NX와 홈∗스 N∗S 모듈: 세 앱이 루트 하나를 나눠 쓴다

| 흔적 | 값 | 등급·출처 |
|---|---|---|
| 설치 파일 | `Mag∗∗∗i∗e4NX.pkg`·`NTSM∗g∗c∗MLSecurityNP.pkg`(홈∗스, 선택), `N∗S∗∗∗eC∗∗ptNP.pkg`(홈∗스, 현재 주석), `Mag∗∗∗i∗e4NX_230913.pkg`(나∗∗터), `Mag∗∗∗i∗e4NPIZ.pkg`(2019, K∗∗니시스 결제용) | (a) [홈∗스](https://www.h∗m∗∗ax.go.kr/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html), [ML∗W∗b_Config.js](https://www.g2∗.go.kr/Mag∗∗∗i∗e4Web/ML∗W∗b/js/ML∗W∗b_Config.js), [서∗대 평생교육원](https://s∗∗i.sn∗.ac.kr/el/info/info_notice_view_form.acl?ARTL_NUM=10&b=G02) |
| 앱 | `/Applications/Mag∗∗∗i∗e4NX`(G·B), `/Applications/NTSMag∗∗∗i∗eNP.app`(B·M), `/Applications/NTSM∗g∗c∗MLSecurityNP.app`, `/Applications/N∗S∗∗∗eC∗∗ptNP.app`(B·M). 번들 ID `com.d∗∗∗mse∗urity.NTSMag∗∗∗i∗eNP`(앱 이름 Mag∗∗∗i∗e4NX, v1.0.0.15~20, 인텔 전용) | (b) G·B·M·[rosettacheck](https://rosettacheck.com/apps/com.d∗∗∗mse∗urity.NTSMag∗∗∗i∗eNP) |
| 제작사 제거 앱 | `/Applications/Mag∗∗∗i∗e4NX/Uninstaller.app`(AppleScript). 앱과 plist는 지우고 영수증과 루트 CA는 남긴다 | (b) [G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md) |
| launchd | Label `com.d∗∗∗mse∗urity.Mag∗∗∗i∗e4NX`, `com.d∗∗∗mse∗urity.NTSMag∗∗∗i∗eNP`(plist 경로 미공개). N∗S 두 모듈은 B의 glob만 있음 | (b) G·B |
| pkg 영수증 | `com.d∗∗∗mse∗urity.Mag∗∗∗i∗e4NX`(G). `com.d∗∗∗mse∗urity.N∗S∗∗∗eC∗∗ptNP.ntsm∗g∗c∗mlsecuritynp`, `com.d∗∗∗mse∗urity.N∗S∗∗∗eC∗∗ptNP.n∗s∗∗∗ec∗∗ptnp`(B만) | (b) |
| 인증서 | 키체인 이름 "D∗∗∗mse∗urity ROOT CA". **설치 뒤 자동으로 신뢰되지 않아** 기관이 사용자에게 "항상 신뢰"로 바꾸라고 안내하고, D∗∗∗mse∗urity 인증서가 "1~2개"라고 적는다. DN `CN=D∗∗∗mse∗urity ROOT CA,O=D∗∗∗mse∗urity Inc.,C=KR`(G). fake-root SHA-1 `0BAFEC00CC085C92F94FD1F2DECA2374C72EFFDA`(2015-09-03~2035-08-29, OS 미기재). Mag∗∗∗i∗e4NX와 N∗S 모듈이 함께 쓴다 | (a) 서∗대, [sso.o∗.ac.kr](https://sso.o∗.ac.kr/page/account/guide/guide_mac.jsp); (b) G, [B v0.2](https://github.com/bambari0410/hoax-eliminator-for-mac/releases/tag/v0.2), fake-root |
| 로컬 포트 | 테스트 주소 `https://127.0.0.1:42233/`(어느 모듈 것인지 불명) | (a) sso.o∗.ac.kr |
| B만 적은 경로 | `/Applications/D∗∗∗mSe∗urity`, `/Library/Application Support/D∗∗∗mSe∗urity`, `/Library/Application Support/Mag∗∗∗i∗e*` | (b) B |
| 팀 ID | `PVRBEFNNC6` | (b) G |

### 2.6 기존 4종에도 빠진 흔적이 있다

현재 `Catalog.swift`의 4개 항목은 개발 맥 한 대의 실측에서 나왔다. 그 맥의 An∗S∗∗n은 빈 `/Applications/So∗t∗∗∗um`과 인증서만 남은 상태였다(설계 문서 5.5). 그래서 정상 설치 상태의 흔적 일부가 목록에 없다. 모든 항목의 `receiptIDs`도 비어 있다.

| 항목 | 지금 목록 | 공개 자료가 더하는 것 | 등급·출처 |
|---|---|---|---|
| A∗∗x | `/Applications/Ah∗L∗b`(상위 폴더 통째), launchd 3개, 인증서 `A∗∗xLocalCA`(DN + 자체 서명) | 고정 루트 `O=A∗∗xRoot2`, SHA-1 `E6E5C1EB1E19E4F89A0C37DDCDA50C8B6EDDDD8F`. 맥 설치본에서 관찰됐고, 제작사 제거 앱도 이 지문으로 지운다. fake-root 윈도우판과 지문이 같다. 영수증 `com.ah∗l∗b.a∗∗xagent.pkg`, `com.ah∗l∗b.a∗∗xd.pkg`, `com.ah∗l∗b.a∗∗x.Ah∗L∗b.pkg`. 숨은 폴더 `/Library/Application Support/ah∗l∗b/.{0D02314D-EC55-4D53-95FD-41183118B518}`(지금 목록의 상위 폴더 삭제에 포함됨). macOS 11 이하는 2025-11부터 설치 미지원 | (b) [G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md), [fake-root #382](https://github.com/fake-root/fake-root.github.io/issues/382); (a) [Ah∗L∗b 공지](https://ask.ah∗l∗b.com/hc/en-us/articles/50384903925785--Notice-End-of-OS-Support-for-A∗∗x-for-Mac-macOS-11) |
| C∗o∗s∗eb EX | 앱 폴더, LaunchAgent(Label 추정), NPAPI 2개, 루트 SHA-1 | `/Library/Application Support/i∗iL∗∗E/C∗o∗s∗ebEX`, `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/c∗o∗s∗ebex`, `/Library/Frameworks/C∗o∗s∗ebEXFramework.framework`, `/Library/Google/Chrome/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.json`, `/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.firefox.json`, 영수증 `kr.co.in∗∗∗ch.pkg.C∗o∗s∗ebEX`, Label `com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc`(G가 같은 값을 기록해 지금의 추정을 뒷받침). 제작사 스크립트는 `NaviteMessagingHosts` 오타 때문에 Firefox 매니페스트를 남기고, localhost 인증서는 빈 해시로 호출해 지우지 못한다(VM) | (b) G·B |
| IPin∗∗∗e | 앱, LaunchDaemon, `I∗∗∗RE∗EN CA`(DN + 자체 서명) | 영수증 `com.i∗∗∗re∗en.IPin∗∗∗e`. 설치 파일 `IPin∗∗∗eAgent.pkg`(우∗), `N∗S_IPin∗∗∗eAgent.pkg`(홈∗스). 공식 제거는 앱을 열어 확인하는 방식(우∗). 같은 DN의 고정판이 있다(SHA-1 `A9A41C09E8B58DD59C97B6F0524BB48D9A15BD4F`). DN + 자체 서명 규칙이면 고정판도 함께 잡힌다. 구형 `/Applications/N∗S_IPin∗∗∗e`, `/Library/Internet Plug-Ins/NPI3G∗a∗∗∗er.plugin` | (a) [우∗](https://spot.w∗or∗b∗∗k.com/pot/Dream?withyou=CQSCT0085), 홈∗스; (b) G, [fake-root](https://github.com/fake-root/fake-root.github.io/blob/main/src/certs.json), M·B |
| An∗S∗∗n | `/Applications/So∗t∗∗∗um`, 인증서 SHA-1 2개, launchd 없음 | **LaunchDaemon `/Library/LaunchDaemons/com.so∗t∗∗∗um.an∗s∗∗n.plist`(Label `com.so∗t∗∗∗um.an∗s∗∗n`, KeepAlive)가 목록에 없다.** 지금 목록으로 지우면 데몬 plist가 남는다(c). 영수증 `com.so∗t∗∗∗um.an∗s∗∗n4pc`. 새 루트 `CN=H∗n∗om With Root Authority,OU=Research and development office,O=H∗n∗om With Inc.,C=KR`(SHA-1 미공개). 제거 앱 `Uninstaller_An∗S∗∗n4PC.app`은 postinstall이 만들어 영수증에 없다. Firefox `prefs.js`에 `security.enterprise_roots.enabled=true`를 넣는다. `H∗n∗om Secure Root Authority` SHA-1은 fake-root와 정확히 일치한다(교차 확인). `So∗t∗∗∗um Application Root Authority`는 교차 확인하지 못했다 | (b) [G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md), [slack.green](https://slack.green/en/blog/how-to-check-if-work-mac-is-monitored)(실제 맥의 데몬 plist), fake-root |

Xec∗∗eWeb은 So∗t∗∗∗um 계열이지만 경로가 `/Applications/Xec∗∗eWebUnified`로 다르다(a, [K∗손보](http://www.kb∗n∗∗re.co.kr/pop/CU107020202.ec)). 그래서 지금 An∗S∗∗n 항목으로는 지워지지 않는다. 별도 항목이 필요하다.

### 2.7 그 밖의 후보: 수요와 흔적 근거가 서로 맞지 않는다

| 제품 | 맥 수요 근거 | 알려진 흔적 | 판단 |
|---|---|---|---|
| M∗∗kA∗y M∗Sa∗eViewer | (a) 건∗보험 EDI·하∗ 기업·우∗·D∗손보 | `/Applications/M∗Sa∗eViewer.app`, `/Applications/M∗∗∗ro∗er.app`(B·M, 겹치는 계보라 약한 2개). B만: `/Applications/M∗∗kA∗yEPS`, `/Library/m∗∗ka∗y`, `/Library/m∗∗ka∗yTemp`, launchd `com.m∗∗ka∗y.*` | 수요는 (a)로 넓은데 흔적이 약하다. 2군 1순위로 실측 |
| R∗∗N K | (a) 홈∗스 `r∗∗nk-2018.pkg`, 나∗∗터 | `/Applications/r∗∗nk`(B), 제거 `/Applications/r∗∗nk/uninstall.app`(M), 인증서 `CN=R∗∗N K CA,OU=Research and Development Division,O=R∗∗NWIZ Inc.,C=KR`(G가 실제 맥에서 발견, 설치 구성요소는 없음), 영수증 `com.mygreatcompany.pkg.k∗p∗∗adrelease`(B만, 템플릿 ID) | 인증서만 남는 경우가 있어 루트 항목이 유용하다 |
| To∗∗∗En n∗∗eb | (a) 건∗보험 EDI `T∗∗eb_Installer.pkg` | `/Applications/r∗∗nsecure/To∗∗∗Enn∗∗eb`, launchd `com.r∗∗n.To∗∗∗EN_T∗∗eb*`, 영수증 `com.r∗∗nsecure.To∗∗∗EN-T∗∗eb`. postinstall이 시스템 TCC.db에 손쉬운 사용 권한을 쓴다(B만) | TCC 기록은 경로 삭제로 지워지지 않는다 |
| K∗yS∗a∗p Biz / NX Biz | (a) 우∗카드·메∗츠(OS 미표기) | `/Applications/k∗ys∗a∗pnxbiz`(G·B), Label `com.w∗z∗∗ra.k∗ys∗a∗pbiz`(G: 위∗∗라 제거 스크립트에서 읽음, 실제 설치는 미관찰) | G는 위∗∗라, B는 라∗시∗어 제품으로 표기해 제작사가 엇갈린다 |
| SK∗∗rtService | (a) 유안∗ 맥 dmg. 제거는 앱을 휴지통에 버리라는 안내뿐 | 생성형 루트 `CN=Root,OU=S∗g∗∗∗rea NA,O=Personal,C=KR`(1년). G가 맥 로그인 키체인에서 사용자 신뢰로 발견했지만, 어떤 구성요소가 설치했는지는 확인하지 못했다 | 증권 수요는 크지만 흔적이 비어 있다 |
| Xec∗∗eWeb | (a) K∗손보 맥 제거 안내 | `/Applications/Xec∗∗eWebUnified`(a). B만: `/Applications/Xec∗∗eWeb`, `npXec∗∗eMacuxNPPlugin.plugin`, 영수증 `com.so∗t∗∗∗um.xec∗∗eweb` | 기존 So∗t∗∗∗um 항목과 별개 |
| Ah∗L∗b Online Security(구형 방화벽) | (a) K∗손보 `a∗s∗ire∗∗ll.dmg`(현행 링크인지 불명). 대∗증권은 2023년 서비스 종료 | `/Applications/Ah∗L∗b/ASP`, 제거 앱 `/Applications/Ah∗L∗b/ASP/Firewall/Uninstaller.app`(M), 영수증 `com.ah∗l∗b.firewall`(B) | 지금 A∗∗x 항목의 상위 폴더 삭제가 이 폴더까지 지운다 |
| I∗N∗∗IX EX Agent | 기관 근거 없음 | `/tmp/I∗N∗∗IX-EX`(재시동하면 사라짐), 영수증 `com.i∗n∗∗ix.i∗n∗∗ixexagent.*` 11개, 루트 `CN=I∗N∗∗IX.CA,O=I∗N∗∗IX,C=KR`(G) | 루트와 영수증만 남는 유형 |
| Ves∗∗e∗t | 공식 안내는 윈도우 exe만, Safari는 설치 없이 사용([중진∗](https://www.k∗sm∗s.or.kr/v∗∗tsi∗n/library/information/ves∗∗e∗tInstall.html)) | `/Applications/Ves∗∗e∗t.app`, `~/Library/M∗∗∗oW∗re`(B). 루트 `CN=Root,OU=M∗∗∗oW∗re,O=Personal,C=KR`(G가 사용자 신뢰로 발견. 제품 귀속은 B만) | `~/Library/M∗∗∗oW∗re`는 내용이 불명이라 지우면 안 된다 |
| 보류 | Se∗∗K∗t N∗S(공식 FAQ가 "Mac OS 설치 및 업무 불가"([sig∗∗∗te](https://www.sig∗∗∗te.com/faq/list.sg)), B만 맥 흔적을 적음), KS∗∗n K∗a∗eAg∗∗t, KSC∗∗∗∗elay nx(`/Library` 바로 아래 배치), To∗∗∗En nx∗ir∗∗∗ll(`T∗∗WNet.kext`), Mo∗∗∗gn EX/S, Un∗∗i∗n·Un∗∗RS(NPAPI, Safari 전용 인텔 pkg), Cr∗∗s∗∗rpEX, nP∗o∗e∗t N∗ti∗∗n·S∗∗u∗og, CertConverter, P∗i∗∗ma∗e3, 구형 C∗o∗s∗eb | 대부분 B나 M 단일 출처이거나 NPAPI 시절 자료 | 실측 전에는 넣지 않는다 |

## 3. V∗∗ap∗rt·Del∗∗∗o부터 넣고, nP∗o∗e∗t는 실측 뒤로 미룬다

우선순위는 네 가지를 함께 따졌다. 지금 맥에서 요구하는 기관의 폭, 정확한 식별자가 독립 출처 둘 이상에서 맞는지, 사용자 불만 신호, 그리고 안전 규칙과 부딪히는 정도다. 수요만 보면 순서가 달라진다. 카드·보험·증권에서는 nP∗o∗e∗t가 가장 흔하다. B가 2026년 10월 은행·관공서 49곳을 조사한 사용처 표에서는 V∗∗ap∗rt·A∗∗x·To∗∗∗En n∗K∗y·IPin∗∗∗e·An∗S∗∗n4PC·Del∗∗∗o가 각각 5~7곳으로 비슷하다([B README](https://github.com/bambari0410/hoax-eliminator-for-mac/blob/main/README.md)). nP∗o∗e∗t는 사용자 불만 신호가 가장 강하다. 여기서는 **"지금 규칙만으로 안전하게 넣을 수 있는가"에 가중치를 더 줬다.** 그 결과 nP∗o∗e∗t는 수요가 2위권인데도 마지막에 놓인다. nP∗o∗e∗t의 걸림돌은 4장의 D4·D5·D6 결정 그 자체다. 이 셋이 정해지면 nP∗o∗e∗t는 바로 앞으로 올라온다.

| 순위 | 후보 | 이 순위인 이유 | 넣기 전에 확인할 것 |
|---|---|---|---|
| 0(병행) | 기존 4종 보강 | 이미 "지원"하는 제품인데 An∗S∗∗n 데몬, C∗o∗s∗eb EX 브라우저 연결 파일, 영수증을 남긴다. 값 대부분이 G·B 두 출처에서 일치한다 | An∗S∗∗n 실제 설치에서 plist 경로·Label·`H∗n∗om With` 인증서. A∗∗xRoot2 지문. D2·D3 결정 |
| 1 | V∗∗ap∗rt | 수요가 가장 넓다(은행 12곳, 카드 4, 보험 4, 증권 3, 공공 3). 앱 폴더·제거 앱은 (a), 나머지 전 항목은 G VM으로 확인된다. 제작사 제거 앱이 거의 다 남긴다. 커널 구성요소가 없다 | D1(leaf) 결정. 심볼릭 링크 처리. V∗∗AP∗RT-CA가 여러 개일 때 처리 |
| 2 | Del∗∗∗o G3 | V∗∗ap∗rt와 제작사·구조가 같고 은행·카드·보험에 걸친다. 설치 파일과 맥 지원은 (a) | 제거 앱 이름(세 갈래), DEL∗∗∗O-CA 생성 방식, plist 경로 실측 |
| 3 | To∗∗∗En n∗K∗y + Cro∗∗∗X | 공공(등∗소·건∗보험)과 IB∗·보험사가 쓴다. G VM으로 전 항목이 확인됐다. 다만 kext와 공용 Cro∗∗∗X가 걸린다 | D3·D4 결정. RootCA2 SHA-1 교차 확인. 사용자별 LaunchAgent 처리 |
| 4 | Mag∗∗∗i∗e4NX + N∗S | 홈∗스·나∗∗터라는 큰 공공 수요가 있고, 설치 파일·인증서 이름은 (a)로 확인된다 | 경로·plist·영수증 실측. D∗∗∗mse∗urity 루트 지문. D3·D5 결정 |
| 5 | nP∗o∗e∗t Online Security | 수요와 불만 신호(CPU 99.8%, 백그라운드 알림)가 강하다. 그러나 시스템 확장이 있고, 영수증 32개가 비공개이고, plist 경로를 모르고, 인증서 신뢰가 사용자 영역에 있다 | 실측이 필수다. D4·D5·D6 결정 |
| 6 | M∗Sa∗eViewer, R∗∗N K | 공공 배포는 (a)로 확인되지만 흔적은 B·M뿐이다 | 실측 |
| 7 | Xec∗∗eWeb, SK∗∗rtService, AO∗, K∗yS∗a∗p, To∗∗∗En n∗∗eb, I∗N∗∗IX, S∗g∗∗∗rea·M∗∗∗oW∗re 루트 | 출처가 하나이거나 옛 판이다. 인증서만 남는 유형이 섞여 있다 | 실측. 일부는 보류 |

다섯 묶음의 순서와 별개로, **실측 방법 자체가 가장 값싼 투자**다. G가 쓴 방식이 그대로 본보기가 된다. 새 macOS VM에 기관이 배포한 공식 pkg를 설치하고, 설치 전후 목록을 비교한다. 이 방식이면 개발 맥의 시스템 파일을 건드리지 않고 (b)를 자기 실측으로 바꿀 수 있다. 입력이 될 공식 설치 파일 주소도 이미 공개돼 있다. A∗∗x는 `sa∗∗tx.ah∗l∗b.com/master/mac/a∗∗x.dmg`, V∗∗ap∗rt는 `download.k∗∗tar.com/security/w∗z∗∗ra/v∗∗ap∗rt/g3/v∗∗ap∗rt-g3.pkg`, n∗K∗y는 `download.r∗∗nsecure.com/To∗∗∗Enn∗K∗y/current/…`, An∗S∗∗n은 `download.so∗t∗∗∗um.com/Published/An∗S∗∗n/v1.1.5.0/an∗s∗∗n4pc_mac_universal.pkg`, nP∗o∗e∗t는 `update.np∗o∗e∗t.net/cs/n∗s/setup/mac/nP∗o∗e∗tOnlineSecurityV1.dmg`다([G installations.md](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md), [I∗∗A](https://cs.np∗o∗e∗t.com/)). 다만 Mag∗∗∗i∗e4NX·IPin∗∗∗e·nP∗o∗e∗t의 설치 파일 내용을 독립적으로 확인한 출처는 아직 없다.

## 4. 안전 규칙과 부딪히는 아홉 가지는 소유자가 정한다

아래 항목은 조사 결과가 프로젝트 안전 규칙이나 설계 문서와 맞지 않는 지점이다. 각 항목에는 사실과 선택지만 적었고, 결정은 하지 않았다.

| # | 결정할 것 | 걸리는 규칙 | 해당 제품 |
|---|---|---|---|
| D1 | CA가 발급한 127.0.0.1/localhost leaf 인증서를 지울 근거 | 규칙 5(설계 5.2.1에는 issuer DN 규칙이 있음) | V∗∗ap∗rt, Del∗∗∗o, C∗o∗s∗eb EX, Mag∗∗∗i∗e(추정) |
| D2 | C∗o∗s∗eb EX 루트를 SHA-1로 둘지, DN + 자체 서명으로 바꿀지 | 규칙 5 | C∗o∗s∗eb EX(Mo∗∗∗gn EX도 같은 구조) |
| D3 | 공용 구성요소와 제작사 상위 폴더 | 규칙 2의 취지 | Cro∗∗∗X, D∗∗∗mse∗urity 루트, `/Applications/Ah∗L∗b` 등 |
| D4 | 커널 확장·시스템 확장 | 설계 5.4.1 | T∗∗HD.kext, TKU∗∗D.kext, T∗∗WNet.kext, com.np∗o∗e∗t.no∗∗w |
| D5 | 사용자 영역 신뢰 설정 | 규칙 5, 설계 5.2.1 | Mag∗∗∗i∗e, nP∗o∗e∗t, S∗g∗∗∗rea·M∗∗∗oW∗re 루트, H∗n∗om |
| D6 | 전체 목록이 없는 영수증과 템플릿 식별자 | 규칙 2 | nP∗o∗e∗t 32개, I∗N∗∗IX 11개, `com.mygreatcompany.*`, `com.yourcompany.*` |
| D7 | 브라우저 프로필 안의 흔적 | 설계 범위 | V∗∗ap∗rt Firefox NSS, An∗S∗∗n prefs.js, Del∗∗∗o G4 |
| D8 | 금지 경로를 넓힐지 | 규칙 1 | GPKI, 이동식 디스크 NPKI, `~/Library/M∗∗∗oW∗re` |
| D9 | 제3자 값을 채택하는 기준과 실측 절차 | 규칙 3·6 | 모든 후보 |

**D1. CA가 발급한 leaf 인증서.** CLAUDE.md 규칙 5는 인증서를 SHA-1, 또는 "subject DN 전체 일치 + 자체 서명"으로만 매칭하라고 한다. 그런데 V∗∗ap∗rt·Del∗∗∗o·C∗o∗s∗eb EX는 로컬 HTTPS 서버용 leaf(`CN=127.0.0.1,O=W∗Z∗∗RA,C=KR`, In∗∗∗ch `localhost`)를 자기 CA로 발급해 신뢰 목록에 넣는다. 이 leaf는 자체 서명이 아니어서 규칙 5만으로는 매칭되지 않는다. 설계 문서 5.2.1은 "issuer DN이 위 CA와 정확히 일치할 때만" 하위 인증서를 지우는 규칙을 이미 두었고, 개발 맥의 In∗∗∗ch `localhost`에 적용했다. 하지만 이 규칙은 CLAUDE.md의 예외 없는 규칙 목록에는 없다. V∗∗ap∗rt에서는 문제가 더 날카롭다. V∗∗AP∗RT-CA는 재설치할 때마다 같은 DN으로 하나씩 쌓인다. V∗∗ap∗rt와 Del∗∗∗o의 leaf는 subject가 같아서 issuer만이 둘을 가른다(c). leaf에도 별도 관리자 신뢰(trustAsRoot)가 걸려 있어 신뢰 삭제 확인 창이 인증서 수만큼 늘어난다([G](https://github.com/hjun1052/gurakilla/blob/main/research/installations.md)). 정해야 할 것은 세 가지다. issuer DN 규칙을 규칙 5에 명시할지, leaf를 같은 실행에서 그 CA가 매칭됐을 때만 지울지(고아 leaf는 남김), 서명 검증까지 요구할지. 반대 방향의 사례도 있다. KS∗∗N의 `CN=KS∗∗N CO. LTD. CA`는 CA:FALSE인 자체 서명 서버 인증서를 루트처럼 신뢰시킨다(2026-07 만료). "CA 인증서만 찾는다"는 필터를 쓰면 이런 인증서를 놓친다([fake-root](https://github.com/fake-root/fake-root.github.io/tree/main/public/certs)).

**D2. C∗o∗s∗eb EX 루트가 고정인지, PC마다 생성되는지.** 설계 문서와 카탈로그는 `In∗∗∗ch Root Authority - C∗o∗s∗eb EX`를 고정 인증서로 보고 SHA-1 `D7E9ECDC…2F45`로 매칭한다. 개발 맥에서 이 인증서의 발급일은 2024-12-02였다. 그런데 fake-root 이슈 #4와 Palant는 윈도우 기준으로 이 CA가 **PC마다 생성되고, 설치일부터 10년 유효하다**고 보고한다([fake-root #4](https://github.com/fake-root/fake-root.github.io/issues/4), [Palant](https://palant.info/2023/02/06/weakening-tls-protection-south-korean-style/)). 맥에서도 생성형이라면 지금 매칭은 개발 맥에서만 맞고 다른 맥에서는 놓친다. 이 실패는 덜 지우는 쪽(안전한 실패)이다. 선택지는 두 가지다. SHA-1을 유지하는 것, 또는 DN 전체(`CN=In∗∗∗ch Root Authority - C∗o∗s∗eb EX,OU=PKI_DEV,O=IN∗∗∗CH,C=kr`, C 값이 소문자 `kr`) + 자체 서명으로 바꾸거나 둘 다 두는 것이다. 설치 없이 판단할 단서도 있다. G는 C∗o∗s∗eb EX를 새 VM에 설치해 시험했으므로(2026-11 기록), G의 VM 기록에서 이 인증서의 notBefore가 VM 설치일과 같은지 보면 된다(c). Mo∗∗∗gn EX 루트도 같은 구조로 보고됐다.

**D3. 공용 구성요소와 제작사 상위 폴더.** To∗∗∗En n∗K∗y가 까는 Cro∗∗∗X(`/Applications/Cro∗∗∗X`, `/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X`, 사용자 LaunchAgent, RootCA2, 영수증 2개)는 C∗o∗s∗eb EX도 함께 쓴다. C∗o∗s∗eb EX 영수증에는 그 하위 `c∗o∗s∗ebex` 폴더가 속해 있다. G가 VM에서 C∗o∗s∗eb EX를 지운 뒤에도 빈 `i∗iL∗∗E/Cro∗∗∗X` 폴더가 남았다([G cleanup-verification](https://github.com/hjun1052/gurakilla/blob/main/research/cleanup-verification.md)). B에 따르면 KSC∗∗∗∗elay와 nx∗ir∗∗∗ll도 Cro∗∗∗X를 함께 깐다. D∗∗∗mse∗urity ROOT CA는 Mag∗∗∗i∗e4NX와 N∗S 두 모듈이 함께 쓴다([B v0.2](https://github.com/bambari0410/hoax-eliminator-for-mac/releases/tag/v0.2)). 지금 목록에도 같은 유형의 문제가 있다. **A∗∗x 항목은 `/Applications/Ah∗L∗b`과 `/Library/Application Support/ah∗l∗b` 상위 폴더를 통째로 지운다.** G는 "never the parent `/Applications/Ah∗L∗b`"이라며 V3 등 다른 안∗ 제품을 보호한다. 구형 AO∗ 방화벽은 `/Applications/Ah∗L∗b/ASP`에 산다([G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md), [M](https://github.com/kyujin-cho/MacSAFER/blob/master/plugins.json)). `/Applications/nP∗o∗e∗t`, `/Applications/r∗∗nsecure`, `/Library/Application Support/r∗∗nsecure`, `/Library/Application Support/w∗z∗∗ra`도 같은 유형이다. 정해야 할 것은 다음과 같다. 공용 구성요소를 별도 카탈로그 항목으로 두고 "의존 제품이 모두 선택됐거나 없을 때만 지운다"는 의존 규칙을 둘지. "비었을 때만 상위 폴더를 지운다"는 판정을 규칙 2가 금지하는 "폴더 탐색"으로 볼지. A∗∗x 경로를 하위 폴더로 좁힐지.

**D4. 커널 확장과 시스템 확장.** To∗∗∗En n∗K∗y는 `/Library/Extensions/T∗∗HD.kext`를 남긴다. 서명 팀이 앱과 달라서 팀 ID 규칙으로는 잡히지 않고, 제작사 제거 앱도 놓칠 가능성이 있다. G의 VM에서 n∗K∗y 제거 뒤 남은 유일한 흔적이 이것이었다. nP∗o∗e∗t는 네트워크 시스템 확장 `com.np∗o∗e∗t.no∗∗w`와 kext 패키지를 설치하고, 시스템 확장은 "제작사 앱만 비활성화할 수 있다"([G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)). nx∗ir∗∗∗ll의 `T∗∗WNet.kext`는 B 단일 출처다. G와 B는 둘 다 이런 확장을 **보고만 하고 지우지 않는다.** 설계 5.4.1에는 이미 "재시동 후 정리됨"과 "직접 조치 필요" 상태가 있다. 정해야 할 것은 kext 파일을 정확한 경로로 지울지, 아니면 보고만 하고 제작사 제거 앱을 안내할지다. 판단할 때 고려할 사실이 둘 있다. G의 VM은 SIP가 꺼진 상태였다. 그리고 nP∗o∗e∗t 제작사 제거 앱을 안내하면, 사용자 손으로 이름 기반 인증서 삭제(`security delete-certificate -c`)가 일어난다. 규칙 5 밖의 동작이다.

**D5. 사용자 영역 신뢰 설정.** 여러 인증서의 신뢰는 사용자 쪽에 있다. Mag∗∗∗i∗e 루트는 자동으로 신뢰되지 않아, 기관이 사용자에게 직접 "항상 신뢰"로 바꾸게 한다([서∗대](https://s∗∗i.sn∗.ac.kr/el/info/info_notice_view_form.acl?ARTL_NUM=10&b=G02), [sso.o∗.ac.kr](https://sso.o∗.ac.kr/page/account/guide/guide_mac.jsp)). nP∗o∗e∗t G3는 제작사가 로그인이나 시스템 키체인에서 신뢰를 바꾸라고 안내하고, G는 이 인증서를 사용자 도메인 신뢰로 관찰했다([I∗∗A FAQ](https://cs.np∗o∗e∗t.com/faq/1_2_7.html)). S∗g∗∗∗rea·M∗∗∗oW∗re 루트도 로그인 키체인에 사용자 신뢰로 있었다(G). 블로그는 `H∗n∗om Secure Root Authority`와 I∗∗A 인증서를 직접 신뢰로 바꾸라고 권한다([익스트림 매뉴얼](https://extrememanual.net/59812)). 설계 5.2.1은 관리자·사용자 영역 신뢰를 모두 Security API로 지우고, 인증서마다 확인 창을 띄운다. 정해야 할 것은 세 가지다. 사용자가 스스로 준 신뢰까지 지울지(남겨 두면 같은 인증서가 다시 들어올 때 곧바로 신뢰된다). 확인 창 수를 어떻게 다룰지. 실행한 사용자의 로그인 키체인만 다룰지(설계는 다른 계정을 범위 밖에 뒀다).

**D6. 전체 목록이 없는 영수증과 템플릿 식별자.** nP∗o∗e∗t의 영수증은 `com.np∗o∗e∗t.np∗o∗e∗tOnlineSecurityV1.*` 32개인데 공개된 ID는 예시 하나뿐이다. I∗N∗∗IX도 `com.i∗n∗∗ix.i∗n∗∗ixexagent.*` 11개다(G). 규칙 2의 취지(패턴 금지)를 따르면 실측으로 32개를 모두 받아 내장해야 한다. 다른 선택지는 `pkgutil --forget`이 메타데이터만 지운다는 점을 근거로 영수증에 한해 접두어를 허용하는 것이다. 다만 어느 쪽을 고르든 지켜야 할 것이 있다. 템플릿 그대로인 식별자(`com.mygreatcompany.pkg.T∗∗WInstaller`, `com.mygreatcompany.pkg.k∗p∗∗adrelease`, 번들 `com.yourcompany.UnInstallCro∗∗∗X*`, launchd `com.o∗xk∗∗∗el.T∗∗WNet*`)는 다른 회사 제품과 겹칠 수 있으므로 접두어로 매칭하면 안 된다(c).

**D7. 브라우저 프로필 안의 흔적.** V∗∗ap∗rt는 Firefox NSS DB에 인증서를 넣는다. An∗S∗∗n은 모든 사용자의 Firefox `prefs.js`에 `security.enterprise_roots.enabled=true`를 넣고, 어떤 제거 앱도 이 설정을 되돌리지 않는다([G](https://github.com/hjun1052/gurakilla/blob/main/research/uninstallation.md)). Del∗∗∗o G4의 인증서는 브라우저 로컬 저장소에 있다([K∗ C034282](https://obank.k∗∗tar.com/quics?page=C034282)). 셋 다 "정확한 경로를 지운다"는 모델 밖이다. 설계도 브라우저 프로필을 1차 범위에서 뺐다. 정해야 할 것은 그대로 두고 안내만 할지, 파일 편집 기능을 새로 둘지다.

**D8. 금지 경로를 넓힐지.** 규칙 1은 `~/Library/Preferences/NPKI`만 명시한다. 조사에서 같은 성격의 위치가 더 나왔다. 행정·교육 인증서 `~/Library/Preferences/GPKI/Certificate/class1|class2`(교육부 기술표준, (a) ([EPKI PDF](https://www.epki.go.kr/boardCnts/fileDown.do?fileSeq=718774559e287ebbfb2cf31221f97186))), 이동식 디스크의 `/Volumes/<디스크>/NPKI`·`/Volumes/<디스크>/GPKI/...`, 그리고 Ves∗∗e∗t 계열로 보고된 `~/Library/M∗∗∗oW∗re`(내용 불명)다. 홈∗스 FAQ는 경로를 `~/library/Preferences/NPKI`처럼 소문자로 적어, 경로 비교에서 대소문자를 구분하지 말아야 한다는 점도 시사한다([홈∗스 FAQ](https://h∗m∗∗ax.speedycdn.net/html/pp/info/faq.html?idx=0&brwsInfr=Y)). 금지 목록을 넓히는 것은 안전한 방향이지만 규칙을 바꾸는 일이다.

**D9. 제3자 값을 채택하는 기준.** G는 라이선스가 없어 사실만 쓸 수 있다. B는 MIT지만 glob과 인증서 이름 부분 일치를 쓴다. M은 원격 목록을 받으므로 방식 자체가 규칙 3과 맞지 않는다([M MacSAFER.py](https://github.com/kyujin-cho/MacSAFER/blob/master/macsafer/MacSAFER.py)). 정해야 할 것은 두 가지다. G와 B가 독립적으로 일치하는 (b) 값을 실측 없이 내장해도 되는지. 그리고 규칙 6에 따라 소유자가 승인할 실측 절차(VM, 공식 pkg, 설치 전후 비교)를 미리 정해 둘지. A∗∗x 인증서가 좋은 예다. 맥 설치본(G), 제작사 제거 앱, fake-root 세 곳이 같은 A∗∗xRoot2 지문을 가리킨다. 규칙 5와도 맞는다. 이 정도면 실측 없이 넣을지가 이 기준이 처음 적용될 사례다.

## 결론

이번 조사는 "무엇을 넣을지"보다 "무엇으로 넣을지"가 병목이라는 것을 보여 준다. 다섯 묶음은 기관 자료로 분명히 드러난다. 그러나 구라청소기가 정확히 일치시켜야 하는 값(launchd 레이블, 영수증, 인증서 DN과 지문)은 어떤 제작사·기관 문서에도 없다. 그 값을 가진 제3자 기록은 라이선스나 매칭 방식 때문에 그대로 쓸 수 없다. 그래서 다음 확장의 실제 첫 단계는 제품 추가가 아니라 **자체 VM 실측 절차를 만드는 일**이다. 이 절차가 있으면 (b) 근거가 자체 실측으로 바뀌고, 개발 맥을 건드리지 않으므로 규칙 6과도 충돌하지 않는다. 제작사 제거 앱이 영수증·인증서·브라우저 연결 파일·kext를 체계적으로 남긴다는 사실은 이 앱의 존재 이유를 확인해 준다. 동시에 그 남은 흔적이 바로 규칙이 걸리는 지점(leaf 인증서, 공용 구성요소, 확장, 사용자 신뢰)이다. 4장의 결정은 확장의 뒷정리가 아니라 선행 조건이다.

인증서 쪽의 무게중심도 바뀐다. 지금 규칙은 고정 SHA-1을 기본으로, 생성형 DN 매칭을 예외로 다룬다. 그런데 새 후보의 루트 가운데 고정으로 확인된 것은 Cro∗∗∗X RootCA2와 아마도 D∗∗∗mse∗urity 루트 정도다. V∗∗ap∗rt·A∗∗x(개발 맥)·IPin∗∗∗e(추정)는 설치마다 생성되고, V∗∗ap∗rt는 재설치할 때마다 루트가 쌓인다. 앞으로는 "DN 전체 + 자체 서명"과 issuer DN 연쇄가 예외가 아니라 주된 경로가 될 가능성이 크다. 두 결정은 위험 방향도 반대다. C∗o∗s∗eb EX 루트를 SHA-1로 두는 오류는 덜 지우는 쪽으로 실패한다. leaf를 issuer DN으로 지우는 규칙은 지우는 범위를 넓힌다. 이 비대칭을 의식하고 규칙 5를 다시 쓰는 것이 다섯 묶음을 안전하게 넣는 가장 짧은 길이다.
