#!/bin/sh
# 여러 사이트를 차례로 webprobe.py로 열어 맥 설치 파일 이름을 모은다(2026-12-09).
# 사용법: sweep.sh <목록 파일: "이름 URL" 한 줄에 하나>   결과: runs/web/<이름>.json, 요약은 표준 출력
here=$(cd "$(dirname "$0")/.." && pwd)
while read -r name url; do
  [ -z "$name" ] && continue
  case "$name" in \#*) continue ;; esac
  echo "=== $name $url"
  python3 -I "$here/bin/webprobe.py" "$name" "$url" 10 2>&1 | grep -E "^url|\.(pkg|dmg|mpkg)|^errors|^navigate" | sed -E 's/^- \[[^]]*\] /- /' | sort -u
done < "$1"
