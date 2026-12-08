#!/bin/sh
# 가상 맥 안에서 admin으로 실행한다(SSH). SK∗∗rtService 제거 전후로 지워질 것과 남아야 할 것을 적는다.
H=/Users/admin
echo "## 경로"
for p in /Applications/SK∗∗rtService.app "$H/Library/SK∗∗rt" "$H/Library/S∗g∗∗∗rea/SK∗∗rtSecurityService" \
  "$H/Library/sa∗t∗∗go/configuration.Sa∗t∗∗go" "$H/Library/sa∗t∗∗go/rootCertificate.der" "$H/Library/sa∗t∗∗go/sslCertificate.der" \
  "-- 남아야 함" "$H/Library/S∗g∗∗∗rea" "$H/Library/sa∗t∗∗go" "$H/Library/Preferences/NPKI" \
  "$H/Library/Preferences/NPKI/S∗g∗∗∗rea/279696BEF384DC5901622423E2187BD3418D2D42_4098.der"; do
  case "$p" in --*) echo "$p"; continue;; esac
  if [ -e "$p" ]; then echo "  있음 $p"; else echo "  없음 $p"; fi
done
echo "## NPKI 파일 수"
find "$H/Library/Preferences/NPKI" -type f 2>/dev/null | wc -l | sed 's/^ */  /'
echo "## 로그인 키체인 Root(S∗g∗∗∗rea NA)"
security find-certificate -a -Z -c Root "$H/Library/Keychains/login.keychain-db" 2>/dev/null | grep -E "SHA-1" | sed 's/^/  /'
echo "## 사용자 신뢰"
security dump-trust-settings 2>&1 | grep -E "^Cert [0-9]|Number of|No Trust" | sed 's/^/  /'
echo "## 프로세스·포트"
pgrep -lf SK∗∗rtService | sed 's/^/  /'
lsof -iTCP:14098 -sTCP:LISTEN -n -P 2>/dev/null | sed 's/^/  /'
echo "## 백그라운드 항목"
sudo sfltool dumpbtm 2>/dev/null | grep -B7 "Bundle Identifier: com.s∗g∗∗∗rea.SK∗∗rtService$" | grep -E " Name:|Disposition|URL:" | sed "s/^/  /"
