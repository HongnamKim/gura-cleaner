# 공공·정부 사이트가 macOS 사용자에게 설치를 요구하는 보안 프로그램 (2026-12 기준)

조사일: 2026-12-07. 방법: 웹 검색과 공식 설치 안내 페이지 확인. 공식 페이지는 맥 Safari/Chrome 사용자 에이전트로 HTML·JS만 받아서 설치 파일 경로(.pkg/.dmg)를 읽었다. 설치 파일은 받거나 실행하지 않았다.
"현재 JS"라고 쓴 항목은 2026-12-07에 해당 URL에서 직접 읽은 내용이다. 페이지에 보이는 날짜가 따로 있으면 함께 적었다.

## 1. 사이트별로 맥에서 설치를 요구하는 프로그램

### Takeaway
설치 안내 JS에 맥 설치 파일(.pkg/.dmg)이 직접 적혀 있어 확인된 곳은 홈∗스, 인터넷등∗소, 국민건∗보험(사회보험통합징∗∗털·EDI), 나∗∗터다. 기존 목록에 없는 맥 제품으로는 위∗∗라 V∗∗ap∗rt, 드림시∗∗티 Mag∗∗∗i∗e4NX·N∗S M∗g∗c∗ML, 라∗시∗어 To∗∗∗En n∗K∗y·To∗∗∗En n∗∗eb, 마∗∗니 M∗Sa∗eViewer(ePa∗e∗A∗∗R 계열 위변조 방지 뷰어), R∗∗N K Upload가 나왔다. 정∗∗4는 맥 사용자에게 보여 주는 설치 페이지에 윈도우용 .exe만 있다. 나머지 사이트 대부분은 맥에서 무엇을 설치하게 하는지 확인하지 못했다.

### 사이트별 요약표
| 사이트 | 맥에서 확인된 설치 프로그램(제품 / 제조사 / 용도 / 맥 파일명) | 상태·근거 |
|---|---|---|
| 홈∗스(국∗청) | V∗∗ap∗rt(위∗∗라, 통합설치) / Mag∗∗∗i∗e4NX(드림시∗∗티, 공동인증서 전자서명, `Mag∗∗∗i∗e4NX.pkg`) / MAG∗C-∗∗L(전자서명, `NTSM∗g∗c∗MLSecurityNP.pkg`) / K∗P∗∗AD(R∗∗N K, 2MB 넘는 파일 전송, `r∗∗nk-2018.pkg`) / IPin∗∗∗e(인∗∗젠, 부정접속 차단, `N∗S_IPin∗∗∗eAgent.pkg`) | 현재 JS에서 확인. 모두 "선택적 설치". 증명서 위변조 방지 E-∗A∗ER(마∗∗니, 맥용 `M∗Sa∗eViewer.pkg`)는 맥에서 표 행을 숨긴다. To∗∗∗En n∗K∗y(`n∗k∗y.pkg`)와 N∗S-CRYPTO(`N∗S∗∗∗eC∗∗ptNP.pkg`)는 다운로드 함수만 남아 있고 표 행은 주석 처리됐다 |
| 정∗∗4 | 맥용 설치 파일 확인 안 됨. 맥으로 접속해도 An∗S∗∗n4PC 1.1.4.4, To∗∗∗En n∗K∗y 1.0.0.90, e∗C∗r∗∗orCl∗∗nt 5.0.0.3, e∗P∗FReader 2.0.2.25, D∗∗T5가 모두 .exe 링크로만 나온다 | 현재 페이지. 2017년 리눅스/매킨토시 안내 페이지에는 `an∗s∗∗n4pc_mac_universal.pkg`가 있었다 |
| 인터넷등∗소(미∗∗기시스템, 2025-02 개편) | To∗∗∗En n∗K∗y(라∗시∗어, 키보드 보안, `To∗∗∗En_n∗K∗y_Installer.pkg`, macDaemonVer 1.0.1.8). I∗∗A nP∗o∗e∗t Online Security pluginfree(n∗∗fs-1.13.0.js)도 함께 불러온다. T∗an∗∗ey 모바일 가상 키패드도 쓰지만 설치형은 아니다 | 현재 JS(`?ver=20251204`). nP∗o∗e∗t의 맥 설치 파일은 확인 못 함. 발급(출력) 모듈은 맥을 지원하지 않는다는 이용자 보고가 있다 |
| 국민건∗보험 사회보험통합징∗∗털(s∗∗n) | Ah∗L∗b Safe Transaction(`a∗∗x.dmg`, 안의 `A∗∗x.pkg`) / An∗S∗∗n4PC(한∗위드, `an∗s∗∗n4pc_mac_universal.pkg`) / To∗∗∗En n∗K∗y | 현재 JS와 FAQ에서 확인. 방화벽·백신·키보드 보안은 선택적 설치다. 최신 브라우저(Safari 8 이상 포함)에서는 설치 없이 쓸 수 있다고 안내한다 |
| 국민건∗보험 EDI(사업장·요양기관용) | V∗∗ap∗rt(`v∗∗ap∗rt.pkg`, `v∗∗ap∗rt-g3.pkg`) / An∗S∗∗n4PC / A∗∗x / To∗∗∗En n∗K∗y / **To∗∗∗En n∗∗eb(라∗시∗어, 화면 캡처 방지, `T∗∗eb_Installer.pkg`)** / **M∗∗kA∗y ePa∗e∗a∗∗rRT(문서 위변조 방지, 맥 `M∗Sa∗eViewer.pkg`, 리눅스 `md∗v∗∗w∗r-m∗∗ka∗y-2.5.1.4`)** | 현재 설치 페이지 JS |
| 국민건∗보험(개인 민원 출력) | "설치 프로그램 수동 설치" 버튼이 있지만 제품명이 없다 | 확인 못 함 |
| 4∗∗회보험 정보연계센터 | 설치 페이지 목록: V∗∗ap∗rt, An∗S∗∗n_19(공동인증서 보안), Ah∗L∗b Safe Transaction(개인PC방화벽), ePa∗e∗a∗∗rRT(문서위변조방지). 맥 링크는 V∗∗ap∗rt `v∗∗ap∗rt.pkg`/`v∗∗ap∗rt-g3.pkg`뿐이고 나머지는 .exe | 현재 페이지. 다만 "테스트1~4", "Sample" 행이 남은 V∗∗ap∗rt 샘플 형태라 실제로 쓰는 목록인지는 확인 못 함 |
| 나∗∗터(조달∗, 차세대) | Mag∗∗∗i∗e4Web(드림시∗∗티 웹형). 하드디스크·보안토큰 인증서를 쓰면 맥용 CS인 `Mag∗∗∗i∗e4NX_230913.pkg`(MacClientVersion 1.0.0.18)를 설치한다. 파일 첨부는 R∗∗N K Upload, 편집기는 N∗∗o Cro∗s∗∗i∗or를 쓴다 | 현재 JS. 웹·클라우드 공동인증서와 금융인증서는 설치 없이 쓴다 |
| 근∗∗지공단 고용·산재 토탈서비스 | C∗i∗∗∗port(클립∗∗트) 리포트 서버 URL을 쓰고 간편인증 코드가 있다. 설치형 모듈 참조는 찾지 못했다 | 현재 메인 HTML. 확인 못 함 |
| 대∗원 전∗∗송 | 공식 설명서에 Safari 권장, macOS Catalina 이상 지원, "인증·보안 프로그램 설치 필요"라고 적혀 있다. 제품명은 확인 못 함 | 설명서 v1.1(날짜 확인 못 함) |
| 병무∗ | 2016-04-08 게시물에서 각종 통지서 출력용으로 M∗∗kA∗y ePa∗e∗A∗∗R(`Setup_ePa∗e∗a∗∗r`)를 배포했다 | 오래된 정보. 현재 맥 상황은 확인 못 함 |
| 세∗터(건축물대장) | 2025-02 이용자 글에 ePa∗e∗a∗∗r가 네트워크 프린터를 막는다는 불만이 있다 | 맥인지 윈도우인지 불명확. 확인 못 함 |
| 위∗스 | 2020년 무렵 블로그에 "맥에서는 납부가 안 됨"이라는 글이 있다 | 오래된 정보. 현재 상황 확인 못 함 |
| 나이∗ 학부모서비스 | 간편인증, 디지털원패스, 공동인증서로 로그인한다. 설치 프로그램은 확인 못 함 | 확인 못 함 |
| 이택∗, 국∗연금, 법∗∗매, 한국∗∗재단, 국∗신∗고, 이파∗·안∗∗전 통합민원, 복지∗, 공공기관 채용, 우∗국 | 확인 못 함. 메인 페이지 정적 HTML/JS에서 보안 모듈 참조를 찾지 못했다. 안∗∗전 통합민원은 O∗ 뷰어(포∗∗스)를 참조한다 | 정적 검사만 해서 결론을 낼 수 없다(SPA·로그인 뒤 단계는 보지 못함) |

### Cited Findings
- 홈∗스 "통합설치 프로그램 안내" 페이지(현재. JS 주석에 2024.11.28, 2025.01.14 수정 기록)의 맥 분기는 다음과 같다. MA∗∗C-P∗I → `/dn_dir/v∗∗ap∗rt/magic-pki/Mag∗∗∗i∗e4NX.pkg`, K∗P∗∗AD → `/dn_dir/v∗∗ap∗rt/k∗p∗∗ad/r∗∗nk-2018.pkg`, MAG∗C-∗∗L → `/dn_dir/v∗∗ap∗rt/magic-xml/NTSM∗g∗c∗MLSecurityNP.pkg`, IPIN∗∗∗E → `/dn_dir/v∗∗ap∗rt/ipin∗∗∗e/N∗S_IPin∗∗∗eAgent.pkg`, E-∗A∗ER → `/dn_dir/v∗∗ap∗rt/e-∗a∗er/M∗Sa∗eViewer.pkg`(윈도우는 `M∗∗kA∗y_N∗S_NOAXRp.exe`), TO∗∗∗EN → `/dn_dir/v∗∗ap∗rt/to∗∗∗en/n∗k∗y.pkg`, N∗S-CRYPTO → `/dn_dir/v∗∗ap∗rt/n∗s-crypto/N∗S∗∗∗eC∗∗ptNP.pkg` — [홈∗스 통합설치 프로그램 안내](https://www.h∗m∗∗ax.go.kr/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html)
- 같은 페이지에서 표에 실제로 나오는 행은 V∗∗AP∗RT("필요할 경우에만 선택적으로 설치"), 공동인증서(MA∗∗C-P∗I) "공동인증서 전자서명용 프로그램", 보고서(R∗X∗∗RT, 윈도우 .exe만), 파일전송(K∗P∗∗AD) "대용량파일(2MB이상) 전송의 경우 설치", 전자서명(MAG∗C-∗∗L), PDF뷰어(E-PAP∗∗∗S, 윈도우만), 부정접속차단(IPIN∗∗∗E), 증명서위변조방지(E-∗A∗ER) "민원증명 발급 시 사용"이다. N∗TI∗∗N, TO∗∗∗EN, MAG∗∗-∗SA, M∗∗NF∗S, V∗∗∗EYE, N∗S-CRYPTO 행은 HTML 주석으로 막혀 있다. 맥에서는 `if(VP_platformInfo.Mac){ $('#tr_E-∗A∗ER-NX').hide(); }`로 E-∗A∗ER 행을 숨긴다. 안내 문구는 "모든 프로그램은 홈∗스 업무 처리 시 필요할 경우에만 선택적으로 설치하여 이용할 수 있습니다"이다 — [홈∗스 통합설치 프로그램 안내](https://www.h∗m∗∗ax.go.kr/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html)
- 홈∗스는 간편인증, 브라우저 인증서, 금융인증서로는 맥에서 "별도의 설치 없이" 로그인된다. 하드디스크·이동식 공동인증서는 "별도의 인증서 프로그램을 설치해야" 한다(2023-09-17) — [lainyzine](https://www.lainyzine.com/ko/article/h∗m∗∗ax-on-macos/)
- 정∗∗4 보안센터 "보안프로그램 설치" 페이지에는 통합설치(V∗∗aP∗rt), 공인인증·암호화(An∗S∗∗n4PC), 키보드보안(To∗∗∗En n∗K∗Y, To∗∗∗En Extention), 문서출력 보안(e∗C∗r∗∗orCl∗∗nt, e∗P∗FReader) "민원서류 출력 시 위ㆍ변조 방지"가 있다. 맥 사용자 에이전트로 받아도 다운로드 함수는 모두 .exe다(An∗S∗∗n v1.1.4.4, To∗∗∗En n∗K∗y minwon 1.0.0.90, e∗C∗r∗∗orCl∗∗nt 5.0.0.3, e∗P∗FReader 2.0.2.25, D∗∗T5) — [정∗∗4 보안프로그램 설치](https://www.go∗.∗r/nlogin/v∗∗ap∗rt)
- 정∗∗4 "프로그램 내려받기(리눅스/매킨토시)"(2017-03-22)의 맥 항목은 An∗S∗∗n4PC 수동설치(`an∗s∗∗n4pc_mac_universal.pkg`, 개인정보 암호화)와 D∗∗T5 업로드다 — [정∗∗4 공지 39697](https://www.go∗.∗r/portal/ntcItm/39697); 윈도우 목록(2017-03-22)은 [정∗∗4 공지 39696](https://www.go∗.∗r/portal/ntcItm/39696)
- 2020-09-01 클리앙 글: 정∗∗4가 Safari에서 An∗s∗∗n4PC 설치를 요구했지만 브라우저 인증서로 로그인하고 PDF로 저장하면 설치 없이 끝낼 수 있었다 — [클리앙](https://www.clien.net/service/board/lecture/15339180)
- 2025-02 X 게시물: "정∗∗4는 맥에서도 보안 프로그램 없이 잘 출력해주는데…" — [X @cooked_go9ma](https://x.com/cooked_go9ma/status/1886396660626166123) (본문은 검색 결과 요약에서만 확인했다. 페이지는 402로 열리지 않았다)
- 인터넷등∗소 index.jsp(현재)는 `/solution/i∗∗a/pluginfree/js/n∗∗fs-1.13.0.js`(I∗∗A nP∗o∗e∗t pluginfree), `/solution/r∗∗nnx/n∗K∗y/js/n∗k∗y_config.js?ver=20251204`, `/solution/r∗∗n/t∗an∗∗ey_mobile/t∗an∗∗ey.js`를 불러온다. n∗k∗y_config.js에는 `macDaemonVer: "1.0.1.8"`, `exMacVer: "1.0.0.16"`, `macDaemonDownURL: …/n∗K∗y/module/To∗∗∗En_n∗K∗y_Installer.pkg`가 있다 — [인터넷등∗소](https://www.i∗∗s.go.kr/index.jsp)
- 2025-02-03 X 게시물: "2월 1일자로 완전히 리뉴얼된 인터넷등∗소 여전히 맥에서는 열람조차 할 수 없으며 … 로그인 페이지에 들어가면 5초쯤 뒤에 키보드보안 프로그램을 깔라고 나오는데" — [X @cooked_go9ma](https://x.com/cooked_go9ma/status/1886394890520784938) (검색 결과 요약으로만 확인)
- 2024-03-20 헤럴드경제: 인터넷등∗소는 "맥 OS로는 등기부등본 열람이 불가능"하다며 윈도우 사용을 권했다. 법∗ 관계자는 노후 시스템을 개편하겠다고 했다 — [헤럴드경제](https://biz.heraldcorp.com/article/3350786)
- Threads 게시물(날짜 확인 못 함): "발급은 출력으로 연결시키는 프로그램이 mac OS를 지원하지 않아 맥북으로 처리할 수 없습니다" — [Threads](https://www.threads.com/@yunasunshine/post/Dd7W7BLDOWz/)
- 사회보험통합징∗∗털 FAQ "보안프로그램 선택적 설치"(현재): "IE11, Edge 12이상, Chrome 50 이상, Firefox 40 이상, safari8.0 이상의 브라우저에서는 솔루션 사용 설치 없이 사용 할 수 있음". 처음 로그인할 때 설치되는 프로그램은 A∗∗x(악성코드 탐지/차단, 네트워크 차단, 단말정보 수집 등), To∗∗∗En n∗K∗y, An∗S∗∗n for PC다. 선택적 설치 대상은 "PC방화벽, 백신, 키보드보안"이다. 같은 페이지 JS의 맥 경로는 `http://sa∗∗tx.ah∗l∗b.com/master/mac/a∗∗x.dmg#A∗∗x.pkg`와 `…/an∗s∗∗n4pc_mac_universal.pkg`다 — [s∗∗n FAQ](https://s∗∗n.n∗∗s.or.kr/jpcb/JpCbb00101.do)
- 건∗보험 EDI 설치 페이지(현재)는 통합설치(V∗∗ap∗rt), 공인인증서 보안(An∗S∗∗n), 온라인백신(A∗∗x), 키보드보안(To∗∗∗EnN∗K∗y), "화면 캡처 방지(To∗∗∗EnN∗∗eb) – 화면의 캡처기능 및 키보드,마우스를 이용한 복사 기능 사용을 차단", "문서 위변조 방지 프로그램"(ePa∗e∗a∗∗rRT)을 싣고 있다. 맥 경로는 `/mac/a∗∗x.dmg`, `an∗s∗∗n4pc_mac_universal.pkg`, `To∗∗∗En_n∗K∗y_Installer.pkg`(download.r∗∗nsecure.com/To∗∗∗Enn∗K∗y/n∗∗c), `T∗∗eb_Installer.pkg`(download.r∗∗nsecure.com/To∗∗∗Enn∗∗eb/n∗∗c), `M∗Sa∗eViewer.pkg`(idcwww.n∗∗s.or.kr/m∗∗ka∗y/V25/bin), `v∗∗ap∗rt.pkg`/`v∗∗ap∗rt-g3.pkg`다 — [건∗보험 EDI 프로그램 설치](https://edi.n∗∗s.or.kr/webedi/w∗z∗∗ra/v∗∗ap∗rtG3/install20/install_pc.jsp)
- 국민건∗보험 자격득실확인서 안내: "미리보기 화면이 나오지 않거나 인쇄가 되지 않는 경우 버튼을 클릭하여 설치 프로그램을 수동 설치 후 재시도 바랍니다"(제품명 없음) — [N∗∗S 이용가이드](https://www.n∗∗s.or.kr/static/html/guide/sub2_010103.html)
- 4∗∗회보험 정보연계센터 설치 페이지(현재)의 필수 항목은 V∗∗aP∗rt, "공동인증서 보안 (An∗S∗∗n_19)", "개인PC방화벽 (Ah∗L∗b Safe Transaction)", "문서위변조방지 (ePa∗e∗a∗∗rRT)"다. 테스트 행으로 A∗∗x Anti-Keylogger, nP∗o∗e∗t Online Security, An∗S∗∗n4PC, IN∗S∗∗E Web EX가 남아 있다. A∗∗x(`a∗∗x_setup_4∗∗su∗e.exe`), An∗S∗∗n(`An∗S∗∗n_Installer.exe`), ePa∗e∗a∗∗r(`/report/N∗∗X_RT/bin/Setup_ePa∗e∗a∗∗rRT.exe`)는 OS 분기 없이 .exe만 있다 — [4∗∗su∗e 프로그램 설치안내](https://www.4∗∗su∗e.or.kr/solution/w∗z∗∗ra/v∗∗ap∗rt/install20/install_4∗∗su∗e.html)
- 나∗∗터 메인(현재)은 `/k∗p∗∗ad/js/r∗∗nk∗p∗∗ad.js`, `/Cro∗s∗∗i∗or/js/n∗∗o_scripteditor.js`, `/Mag∗∗∗i∗e4Web/ML∗W∗b/js/ML∗W∗b_Config.js`를 불러온다. ML∗W∗b_Config.js에는 `MacClientVersion: "1.0.0.18"`, "MAC용 CS 설치 파일 주소" `install_bin/Mag∗∗∗i∗e4NX_230913.pkg`, `STORAGELIST: ["web","new_cloud","hdd","token","smar∗∗∗∗tnx"]`가 있다 — [나∗∗터](https://www.g2∗.go.kr/), [ML∗W∗b_Config.js](https://www.g2∗.go.kr/Mag∗∗∗i∗e4Web/ML∗W∗b/js/ML∗W∗b_Config.js)
- 나∗∗터: 조달∗이 맥용 보안 모듈을 제공하고 Safari와 Chrome을 지원한다는 블로그 주장(비공식) — [mybidwise](https://mybidwise.com/blog/g2∗-electronic-bidding)
- 근∗∗지공단 토탈서비스 메인 HTML(현재)의 env 설정에는 `"c∗i∗∗∗portUrl":"https://total.c∗m∗el.or.kr/C∗i∗∗∗port/reportView"`와 간편인증 제공자 코드가 있다 — [근∗∗지공단 토탈서비스](https://total.c∗m∗el.or.kr/)
- 전∗∗송포털 사용자 설명서: "권장 브라우저 : Chrome, Edge(크로뮴), Safari, 운영체제 : Windows 10 이상 …, MacOS Catalina 이상". 인증·보안 프로그램 설치가 필요하다(검색 결과 요약으로 확인했고 PDF 본문은 직접 읽지 못함) — [전∗∗송포털 사용자 설명서 v1.1](https://e∗∗s.s∗ou∗t.go.kr/psp/help/e∗∗s_s∗ou∗t_manual_v1.1.pdf)
- 병무∗ 게시물(2016-04-08): 각종 통지서 출력 설치 프로그램 "M∗∗ka∗y ePa∗e∗a∗∗r e-Pa∗e∗A∗∗R 문서출력", 파일 `Setup_ePa∗e∗a∗∗r` — [병무∗](https://www.mm∗.go.kr/board/boardView.do?gesipan_id=169&gsgeul_no=1491210&pageIndex=1&searchCondition=&searchKeyword=&pageUnit=10&mc=usr0000285&jbc_gonggibodo=0)
- 위∗스: "위∗스에서 지방세 납부하기. 주의 - 맥에서는 안됩니다."(검색 요약 기준 약 6년 전 글) — [junho85 블로그](https://junho85.pe.kr/1645)
- 나이∗ 학부모서비스는 아이디/비밀번호, 간편인증, 디지털원패스, 공동인증서로 로그인한다. 설치 프로그램 안내는 찾지 못했다 — [학부모서비스 시작하기(PDF)](https://www.pa∗e∗∗s.go.kr/site/par/ko/download/%EB%82%98%EC%9D%B4%EC%8A%A4%20%ED%95%99%EB%B6%80%EB%AA%A8%EC%84%9C%EB%B9%84%EC%8A%A4%20%EC%8B%9C%EC%9E%91%ED%95%98%EA%B8%B0.pdf) (검색 요약 기준)
- 2026-04-15 익스트림 매뉴얼: macOS가 백그라운드 에이전트를 막으면 "금융, 정부 사이트는 보안프로그램을 미설치 상태로 판단"해 재설치를 반복하게 한다. 맥 모듈로 To∗∗∗En n∗K∗y(라∗시∗어, 로컬 포트 16100), IPin∗∗∗e LWS Agent(인∗∗젠, 21300), V∗∗ap∗rt(위∗∗라, 16106), Cr∗∗s∗∗rpEX(이∗∗인), nP∗o∗e∗t Online Security, 한∗시큐어를 언급한다(특정 공공 사이트 이름은 없음) — [익스트림 매뉴얼](https://extrememanual.net/59812)

### Inferences
- 기존 목록 밖에서 공공 사이트가 맥에 실제로 배포하는 제품(현재 JS 기준)은 다음과 같다. ① 위∗∗라 V∗∗ap∗rt(홈∗스, 건∗보험 EDI, 4∗보험) ② 드림시∗∗티 Mag∗∗∗i∗e4NX(홈∗스, 나∗∗터) ③ 드림시∗∗티 N∗S M∗g∗c∗ML Security NP(홈∗스 전용) ④ R∗∗N K Upload(홈∗스 `r∗∗nk-2018.pkg`) ⑤ 라∗시∗어 To∗∗∗En n∗K∗y(인터넷등∗소, 건∗보험 EDI·징∗∗털) ⑥ 라∗시∗어 To∗∗∗En n∗∗eb(건∗보험 EDI) ⑦ 마∗∗니 M∗Sa∗eViewer(건∗보험 EDI, 홈∗스는 맥에서 숨김). 홈∗스의 N∗S File Crypt NP와 홈∗스 n∗k∗y.pkg는 현재 표에서 빠졌지만 예전에 깔린 맥이 있을 수 있다.
- A∗∗x와 An∗S∗∗n4PC는 기존 목록에 있다. 이 둘은 국민건∗보험(징∗∗털·EDI)이 맥에서도 요구하고, IPin∗∗∗e는 홈∗스가 요구한다.
- I∗∗A nP∗o∗e∗t Online Security는 인터넷등∗소가 웹 모듈을 불러오지만 맥 에이전트 설치를 요구하는지는 이번 조사로 확정하지 못했다. 금융권 조사 쪽 결과와 맞춰 보는 것이 좋다.
- 공공 사이트의 문서 출력 보안은 대부분 윈도우 전용(.exe)이거나 맥에서 숨겨져 있다. 맥 이용자는 "설치하라는 창"보다 "맥에서는 발급이 안 됨"을 겪는 경우가 많아 보인다(인터넷등∗소, 홈∗스 E-∗A∗ER 숨김, 정∗∗4 .exe만 제공).

### Gaps
- 위∗스, 이택∗, 국∗연금, 법∗∗매, 한국∗∗재단, 국∗신∗고, 이파∗·안∗∗전 통합민원, 복지∗, 공공기관 채용, 우∗국, 나이∗, 병무∗(현재)의 맥 설치 프로그램은 확인 못 함. 대부분 We∗S∗∗∗re/N∗xa∗∗o SPA라 정적 HTML로는 로그인 뒤 단계를 볼 수 없었다. 웹 검색(미국 지역 검색 엔진)도 한국 블로그 결과가 적었다.
- 인터넷등∗소의 발급(출력) 모듈 제품명과 맥용 nP∗o∗e∗t 설치 여부는 확인 못 함.
- 4∗보험 설치 페이지가 실제 운영 목록인지, V∗∗ap∗rt 샘플이 남은 것인지 확인 못 함.
- 전∗∗송의 "인증·보안 프로그램" 제품명은 확인 못 함(설명서 PDF 본문을 읽지 못함).
- R∗∗N K Upload의 정확한 제조사(라∗ 계열 회사명)는 확인 못 함.

## 2. 문서 발급·출력 보안(출력 보안, 위변조 방지)이 맥에 설치되는가

### Takeaway
공공 사이트의 출력 보안·위변조 방지 제품은 마∗∗니 ePa∗e∗A∗∗R/ePa∗e∗a∗∗rRT 계열(홈∗스, 건∗보험 EDI, 4∗보험, 병무∗), 정∗∗4의 e∗C∗r∗∗orCl∗∗nt/e∗P∗FReader, 홈∗스의 클립∗∗트 R∗x∗∗rt 보고서 출력이다. 맥 설치 파일이 공식 JS에 있는 것은 마∗∗니 `M∗Sa∗eViewer.pkg`뿐이다(건∗보험 EDI는 노출, 홈∗스는 맥에서 행을 숨김). 정∗∗4, 홈∗스 R∗x∗∗rt, 4∗보험 ePa∗e∗a∗∗rRT는 윈도우 .exe만 있다.

### Cited Findings
- 홈∗스 E-∗A∗ER(증명서위변조방지, "민원증명 발급 시 사용")의 윈도우 파일은 `M∗∗kA∗y_N∗S_NOAXRp.exe`, 맥은 `M∗Sa∗eViewer.pkg`, 리눅스는 `md∗v∗∗w∗r-m∗∗ka∗y-*.deb/rpm`이다. 다만 맥에서는 E-∗A∗ER 행을 숨긴다 — [홈∗스 통합설치 프로그램 안내](https://www.h∗m∗∗ax.go.kr/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html)
- 홈∗스 보고서(R∗X∗∗RT) "보고서 미리보기 및 출력용 프로그램"은 `r∗x∗∗rt30printservice.exe`만 있다. PDF뷰어(E-PAP∗∗∗S)는 `Pap∗∗∗sNtasPlugin.exe`만 있다 — [홈∗스 통합설치 프로그램 안내](https://www.h∗m∗∗ax.go.kr/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html)
- 건∗보험 EDI ePa∗e∗a∗∗rRT의 맥 파일은 `M∗Sa∗eViewer.pkg`, 리눅스는 `md∗v∗∗w∗r-m∗∗ka∗y-2.5.1.4`(경로 idcwww.n∗∗s.or.kr/m∗∗ka∗y/V25/bin)다 — [건∗보험 EDI 프로그램 설치](https://edi.n∗∗s.or.kr/webedi/w∗z∗∗ra/v∗∗ap∗rtG3/install20/install_pc.jsp)
- 4∗보험 "문서위변조방지 (ePa∗e∗a∗∗rRT) – 전자문서 원본을 검증하고 위변조 여부 등을 확인"은 `/report/N∗∗X_RT/bin/Setup_ePa∗e∗a∗∗rRT.exe`만 있다 — [4∗∗su∗e 프로그램 설치안내](https://www.4∗∗su∗e.or.kr/solution/w∗z∗∗ra/v∗∗ap∗rt/install20/install_4∗∗su∗e.html)
- 정∗∗4 문서출력 보안(e∗C∗r∗∗orCl∗∗nt, e∗P∗FReader) "민원서류 출력 시 위ㆍ변조 방지"는 맥 접속에도 .exe(gcc.nefficient.co.kr)만 제공한다 — [정∗∗4 보안프로그램 설치](https://www.go∗.∗r/nlogin/v∗∗ap∗rt)
- 병무∗ 통지서 출력용 M∗∗kA∗y ePa∗e∗A∗∗R(2016-04-08) — [병무∗](https://www.mm∗.go.kr/board/boardView.do?gesipan_id=169&gsgeul_no=1491210&pageIndex=1&searchCondition=&searchKeyword=&pageUnit=10&mc=usr0000285&jbc_gonggibodo=0)
- 공개된 ePa∗e∗A∗∗R 설치 확인 페이지들(공공·금융 여러 곳)은 지원 OS로 윈도우만 적는다는 검색 요약이 있다. 예: [국∗표∗인증 통합정보시스템 M∗∗kA∗y 설치 확인](https://st∗∗∗ard.go.kr/KSCI/m∗∗ka∗y/M∗∗dmInstallPage.jsp), [L∗ 전자조달 M∗∗kA∗y 설치 확인](https://ebid.l∗.or.kr/common/app/m∗∗ka∗y/InstallPage/installCheck2.jsp) (검색 요약 기준, 직접 열어 보지 않음)
- 2025-02 X 게시물: "ePa∗e∗a∗∗r가 문서를 안전하게 출력하도록 친히 네트워크 프린터를 차단해주는데, 테스트 출력을 마치면 그대로 뻗고 에러" — [X @cooked_go9ma](https://x.com/cooked_go9ma/status/1886396660626166123) (사이트와 OS가 글에서 분명하지 않다. 검색 요약으로만 확인)
- 근∗∗지공단은 C∗i∗∗∗port(클립∗∗트) 서버 뷰어를 쓴다(`/C∗i∗∗∗port/reportView`). 설치형인지는 확인 못 함 — [근∗∗지공단 토탈서비스](https://total.c∗m∗el.or.kr/)

### Inferences
- 제거 목록 후보로 마∗∗니 `M∗Sa∗eViewer`(MD∗ viewer) 맥 패키지가 가장 유력하다. 건∗보험 EDI가 맥에 공개 배포하고, 홈∗스도 맥 파일을 서버에 두고 있다.
- C∗i∗∗∗port, O∗, R∗x∗∗rt, e∗P∗FReader는 공공 사이트에서 맥용 설치 파일 경로를 찾지 못했다. 맥에서는 HTML5 뷰어를 쓰거나 아예 지원하지 않는 것으로 보인다(추정).

### Gaps
- `M∗Sa∗eViewer.pkg`가 맥에 무엇을 설치하는지(경로, LaunchAgent, 번들 ID)는 확인 못 함. 설치 파일 분석은 금지 범위라 하지 않았다.
- 인터넷등∗소, 세∗터, 정∗∗4의 맥 발급 경로(출력 모듈 유무)는 확인 못 함.
- 클립∗∗트 C∗i∗∗∗port, 포∗∗스 O∗, F∗s∗o, S∗∗tC∗mp 출력 보안이 맥에 에이전트를 설치하는 공공 사이트는 찾지 못했다.

## 3. 인증서·전자서명 모듈(맥)

### Takeaway
공공 사이트가 맥에 설치하게 하는 인증서 모듈은 드림시∗∗티 Mag∗∗∗i∗e4NX(홈∗스, 나∗∗터)와 M∗g∗c∗ML(홈∗스), 한∗위드 An∗S∗∗n4PC(건∗보험 징∗∗털·EDI, 예전 정∗∗4)다. 이 모듈들은 하드디스크·보안토큰에 저장한 공동인증서를 쓸 때만 필요하다. 간편인증, 금융인증서, 브라우저·클라우드 공동인증서로 로그인하면 설치하지 않아도 되는 쪽으로 바뀌는 중이다.

### Cited Findings
- 홈∗스 MA∗∗C-P∗I(`Mag∗∗∗i∗e4NX.pkg`)는 "공동인증서 전자서명용 프로그램"이고, MAG∗C-∗∗L(`NTSM∗g∗c∗MLSecurityNP.pkg`)은 "전자서명 프로그램"이다 — [홈∗스 통합설치 프로그램 안내](https://www.h∗m∗∗ax.go.kr/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html)
- 나∗∗터 ML∗W∗b 설정의 맥용 CS 설치 파일은 `Mag∗∗∗i∗e4NX_230913.pkg`이고, 지원 저장소는 `web`, `new_cloud`, `hdd`, `token`, `smar∗∗∗∗tnx`다 — [ML∗W∗b_Config.js](https://www.g2∗.go.kr/Mag∗∗∗i∗e4Web/ML∗W∗b/js/ML∗W∗b_Config.js)
- 사회보험통합징∗∗털의 "공동인증 프로그램 : An∗S∗∗n for PC Non-ActiveX 기반 공동인증 솔루션"(맥 `an∗s∗∗n4pc_mac_universal.pkg`) — [s∗∗n FAQ](https://s∗∗n.n∗∗s.or.kr/jpcb/JpCbb00101.do)
- Mag∗∗∗i∗e4NX 1.0.0.1~1.0.0.26에는 원격 코드 실행 취약점이 있었다(윈도우 기준) — [Ah∗L∗b A∗∗C](https://a∗∗c.ah∗l∗b.com/en/50606/)
- 홈∗스는 간편인증, 브라우저 인증서, 금융인증서로 설치 없이 로그인할 수 있다(2023-09-17) — [lainyzine](https://www.lainyzine.com/ko/article/h∗m∗∗ax-on-macos/)
- 전∗∗송은 금융인증서로도 신원확인과 전자서명을 할 수 있다고 설명서에 적혀 있다(검색 요약 기준) — [전∗∗송포털 사용자 설명서 v1.1](https://e∗∗s.s∗ou∗t.go.kr/psp/help/e∗∗s_s∗ou∗t_manual_v1.1.pdf)

### Inferences
- Mag∗∗∗i∗e4NX와 M∗g∗c∗ML은 둘 다 드림시∗∗티 제품이고 홈∗스에서 함께 깔릴 수 있다. 제거 목록에서는 같은 제조사 묶음으로 다루는 것이 자연스럽다(추정).
- KS∗∗n, 한국∗∗인증, 한국∗∗인증(C∗∗∗sCe∗t Un∗∗i∗n) 모듈은 이번에 본 공공 사이트 JS에서 맥 설치 파일로 나오지 않았다. 징∗∗털 JS의 c∗∗∗sce∗t/s∗g∗∗∗rea 문자열은 인증서 발급기관 식별용으로 보인다(추정).

### Gaps
- 공공 사이트의 KS∗∗n, 한국∗∗인증, 한국∗∗인증 맥 모듈 요구 여부는 확인 못 함.
- Mag∗∗∗i∗e4NX가 맥에 설치하는 경로와 LaunchAgent는 확인 못 함.

## 4. 설치 없는 방식으로 옮겨 가고 있는가(정책·현황)

### Takeaway
정책은 설치형 보안 SW를 줄이는 쪽이다. 국정원은 2026-11-16 "국가·공공기관 대민 웹사이트 설치형 보안SW 최소화 가이드"를 내고, 전자서명 SW는 클라우드 공동인증서로 바꾸고 키보드·문서보안은 무설치 방식을 먼저 검토하라고 했다. 다만 공통 완료일은 없다. 현재(2026-12)도 홈∗스, 건∗보험, 등∗소, 나∗∗터는 설치형 모듈을 선택 설치 형태로 계속 배포한다.

### Cited Findings
- 국정원 가이드(2026-11-16 발표, 기사 2026-11-17): "기존에 필수 설치로 분류했던 전자서명 소프트웨어(SW)는 클라우드 공동인증서 방식으로 전환한다", "키보드 보안과 문서보안 프로그램은 무설치 방식을 우선 검토". 바이러스 백신은 선택 사항이고 OS 내장(XProtect 등)으로 대신할 수 있다. 설치가 필요한 프로그램은 로그인 흐름이 아니라 별도 자료실 페이지에서 사용자가 골라 받게 한다. 설치 파일은 MSI/PKG/DEB·RPM 같은 네이티브 패키지와 서명·해시를 갖춰야 한다. "모든 대상 사이트에 공통으로 적용되는 전환 완료일이 제시되지 않았다" — [데일리시큐](https://www.dailysecu.com/news/articleView.html?idxno=209557)
- 2025-09-22: 대통령실이 해킹 사고 뒤 범부처 보안 대책에서 "금융사나 공공기관의 소프트웨어 설치 강요 개선"을 예고했다 — [보안뉴스](https://m.boannews.com/html/detail.html?idx=139394)
- 사회보험통합징∗∗털: "플러그인 제거를 통해 웹표준으로 대체가 곤란한 플러그인 보안프로그램에 한해 이용자가 설치를 원하는 경우에만 설치" — [s∗∗n FAQ](https://s∗∗n.n∗∗s.or.kr/jpcb/JpCbb00101.do)
- 홈∗스: "모든 프로그램은 홈∗스 업무 처리 시 필요할 경우에만 선택적으로 설치" — [홈∗스 통합설치 프로그램 안내](https://www.h∗m∗∗ax.go.kr/html/pp/v∗∗ap∗rt/html/nx_v∗∗ap∗rtView.html)
- 2018~2020년 행정안전부 공공 웹사이트 플러그인 제거 사업(정∗∗4 포함 22개 사이트 등) — [행정안전부 보도자료](https://mois.go.kr/frt/bbs/type010/commonSelectBoardArticle.do?bbsId=BBSMSTR_000000000008&nttId=68282), [디지털데일리](http://www.ddaily.co.kr/m/m_article/?no=184625) (날짜는 검색 요약만 봤고 본문은 직접 확인하지 않음)
- 2024-03-20: 디지털플랫폼정부위원회가 2026년까지 공공서비스의 서류 제출 요구를 없애겠다고 했다 — [헤럴드경제](https://biz.heraldcorp.com/article/3350786)

### Inferences
- 국정원 가이드 시행 뒤에는 공공 사이트가 맥용 .pkg를 계속 배포하더라도 "자료실에서 선택 설치" 형태가 될 가능성이 높다. 이미 깔린 맥 에이전트(V∗∗ap∗rt, Mag∗∗∗i∗e4NX, To∗∗∗En n∗K∗y, A∗∗x, M∗Sa∗eViewer 등)를 지우는 수요는 남을 것으로 보인다(추정).

### Gaps
- 국정원 가이드 원문과 사이트별 전환 일정은 확인 못 함.
- 정∗∗4, 인터넷등∗소의 공식 "맥 지원 범위" 공지는 찾지 못했다.
