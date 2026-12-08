#!/bin/sh
# 가상 맥 안에서 admin으로 실행한다(SSH). V∗∗ap∗rt 4.0.1.0(한∗∗자증권) 제거 전후로 지워질 것과 남아야 할 것을 적는다.
echo "## 경로"
for p in /Applications/V∗∗ap∗rt /Library/LaunchAgents/com.w∗z∗∗ra.v∗∗ap∗rt.plist "/Library/Application Support/w∗z∗∗ra/v∗∗ap∗rt" \
  "-- 남아야 함" "/Library/Application Support/w∗z∗∗ra"; do
  case "$p" in --*) echo "$p"; continue;; esac
  if [ -e "$p" ] || [ -L "$p" ]; then echo "  있음 $p"; else echo "  없음 $p"; fi
done
echo "## 설치 기록"
pkgutil --pkgs | grep -i w∗z∗∗ra | sed 's/^/  /'
echo "## 시스템 키체인 V∗∗AP∗RT-CA·127.0.0.1"
security find-certificate -a -Z -c V∗∗AP∗RT-CA /Library/Keychains/System.keychain 2>/dev/null | grep -E "SHA-1" | sed 's/^/  CA /'
security find-certificate -a -Z -c 127.0.0.1 /Library/Keychains/System.keychain 2>/dev/null | grep -E "SHA-1" | sed 's/^/  127 /'
echo "## 관리자 신뢰"
security dump-trust-settings -d 2>&1 | grep -E "^Cert [0-9]|Number of|No Trust" | sed 's/^/  /'
echo "## launchd·프로세스·포트"
launchctl print gui/501/com.w∗z∗∗ra.v∗∗ap∗rt 2>&1 | head -1 | sed 's/^/  /'
pgrep -lf /Applications/V∗∗ap∗rt | sed 's/^/  /'
lsof -iTCP:16105 -sTCP:LISTEN -n -P 2>/dev/null | sed 's/^/  /'
echo "## 프록시 예외 (Ethernet)"
networksetup -getproxybypassdomains Ethernet | sed 's/^/  /'
