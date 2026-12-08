#!/bin/sh
# 묶음 11: 하나은행 기업 사이트(biz.kebhana.com) 맥 설치 파일. 스크린샷 VM이 떠 있어 한 대씩 차례로 측정한다.
here=$(cd "$(dirname "$0")/.." && pwd); m="$here/bin/measure.sh"
"$m" kscertrelay https://biz.kebhana.com/sw/raon/TouchEn/nxCR/module/KSCertRelay_nx_Installer.pkg
"$m" isas https://biz.kebhana.com/sw/coocon/bin/iSASService_2.7.0.pkg
"$m" ipinside-old https://biz.kebhana.com/sw/interezen/agent/np_v6/macOS_ipinside_3.0.0.19.dmg
echo "묶음 11 끝"
