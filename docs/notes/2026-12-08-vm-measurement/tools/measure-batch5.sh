#!/bin/sh
# 묶음 12: 하나은행 개인 사이트의 KSCertRelay(2024-12판). 기업 사이트판(2023-05)과 다른지 본다.
here=$(cd "$(dirname "$0")/.." && pwd)
"$here/bin/measure.sh" kscertrelay-2024 https://www.kebhana.com/raon_nxcr/module/KSCertRelay_nx_Installer.pkg
echo "묶음 12 끝"
