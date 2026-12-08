#!/bin/sh
# 가상 맥 안에서 admin으로 실행한다(SSH). 예전 Veraport(플러그인판 + G3 2022판) 제거 전후로 지워질 것과 남아야 할 것을 적는다.
echo "## 경로"
for p in /Applications/Veraport /Library/LaunchAgents/com.wizvera.veraport.plist "/Library/Internet Plug-Ins/Veraport.plugin" \
  "-- 남아야 함" "/Library/Internet Plug-Ins" /Library/LaunchAgents; do
  case "$p" in --*) echo "$p"; continue;; esac
  if [ -e "$p" ] || [ -L "$p" ]; then echo "  있음 $p"; else echo "  없음 $p"; fi
done
echo "## 설치 기록"
pkgutil --pkgs | grep -i wizvera | sed 's/^/  /'
echo "## 시스템 키체인 (WIZVERA-CA-SHA2 9DE8690D…, 127.0.0.1 4B5FC928…)"
security find-certificate -a -Z /Library/Keychains/System.keychain 2>/dev/null | grep -E "9DE8690DAECF18B1A4ACD2B7CEE9B35FBBA2DDC4|4B5FC928A208F9FFFBB0367EC8B3D7F60101BEEB" | sed 's/^/  /'
echo "## 관리자 신뢰"
security dump-trust-settings -d 2>&1 | grep -E "^Cert [0-9]|Number of|No Trust" | sed 's/^/  /'
echo "## launchd·프로세스·포트"
launchctl print gui/501/com.wizvera.veraport 2>&1 | head -1 | sed 's/^/  /'
pgrep -lf /Applications/Veraport | sed 's/^/  /'
lsof -iTCP:16105 -sTCP:LISTEN -n -P 2>/dev/null | sed 's/^/  /'
echo "## 프록시 예외 (Ethernet)"
networksetup -getproxybypassdomains Ethernet | sed 's/^/  /'
