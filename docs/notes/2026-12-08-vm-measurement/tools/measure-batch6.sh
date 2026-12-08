#!/bin/sh
# 묶음 15: 우리은행 www.wooribank.com/download 의 맥 설치 파일. 이미 목록에 있는 제품의 최신판이 목록과 맞는지 본다.
here=$(cd "$(dirname "$0")/.." && pwd); m="$here/bin/measure.sh"
"$m" ipinside-woori https://www.wooribank.com/download/IPinside/macOS_ipinside_3.0.0.23.pkg
"$m" astx-woori https://www.wooribank.com/download/ASTX2/astx.dmg
echo "묶음 15 끝"
