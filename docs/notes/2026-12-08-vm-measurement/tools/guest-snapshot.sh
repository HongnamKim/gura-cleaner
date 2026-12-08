#!/bin/sh
# 가상 맥 안에서 root로 실행한다. 설치 흔적 비교용 상태 기록.
# 사용법: sudo sh guest-snapshot.sh <이름>  → /private/var/tmp/gura-snap/<이름>/
# 직전 기록 이후 생기거나 바뀐 파일(ctime 기준)도 함께 적는다. pkg는 원본 mtime을 유지하므로 ctime을 쓴다.
set -u
name="$1"
base=/private/var/tmp/gura-snap
out="$base/$name"
U=admin
UID_=$(id -u "$U")
rm -rf "$out"; mkdir -p "$out"
ROOTS="/Applications /Library /Users /usr/local /opt /private/etc /private/var/root /private/var/db/receipts"

find $ROOTS 2>"$out/find-errors.txt" | LC_ALL=C sort > "$out/files.txt"
if [ -f "$base/marker" ]; then
  find $ROOTS -cnewer "$base/marker" 2>/dev/null | LC_ALL=C sort > "$out/changed-since-prev.txt"
  while IFS= read -r p; do stat -f '%Sp	%Su:%Sg	%z	%N%SY' "$p" 2>/dev/null; done < "$out/changed-since-prev.txt" > "$out/changed-stat.txt"
fi

launchctl list | awk 'NR>1{print $3}' | LC_ALL=C sort > "$out/launchd-system.txt"
launchctl print "gui/$UID_" > "$out/launchd-gui-raw.txt" 2>&1
pkgutil --pkgs | LC_ALL=C sort > "$out/pkgutil.txt"
mkdir -p "$out/pkgs"
for id in $(grep -v '^com\.apple\.' "$out/pkgutil.txt"); do
  { pkgutil --pkg-info "$id"; echo; pkgutil --files "$id"; } > "$out/pkgs/$id.txt" 2>&1
done
security find-certificate -a -Z -p /Library/Keychains/System.keychain > "$out/certs-system.txt" 2>&1
security find-certificate -a -Z -p "/Users/$U/Library/Keychains/login.keychain-db" > "$out/certs-login.txt" 2>&1
security trust-settings-export -d "$out/trust-admin.plist" > "$out/trust-admin.log" 2>&1
tu=$(sudo -u "$U" mktemp /private/var/tmp/trust-user.XXXXXX)
sudo -u "$U" security trust-settings-export "$tu" > "$out/trust-user.log" 2>&1 && cp "$tu" "$out/trust-user.plist"
rm -f "$tu"
systemextensionsctl list > "$out/sysext.txt" 2>&1
kmutil showloaded --list-only 2>&1 | grep -v 'com\.apple\.' > "$out/kexts-loaded.txt"
ps -axo user,pid,ppid,comm > "$out/ps.txt"
lsof -iTCP -sTCP:LISTEN -n -P > "$out/listen.txt" 2>&1
sfltool dumpbtm > "$out/btm.txt" 2>&1
profiles list -all > "$out/profiles.txt" 2>&1
cp /etc/hosts "$out/hosts.txt"
{ scutil --proxy; networksetup -listallnetworkservices | tail -n +2 | while IFS= read -r s; do s=${s#\*}; echo "[$s] $(networksetup -getproxybypassdomains "$s" | tr '\n' ' ')"; done; } > "$out/proxy.txt" 2>&1
/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate --listapps > "$out/firewall.txt" 2>&1
{ spctl --status; csrutil status; sw_vers; } > "$out/system.txt" 2>&1
date '+%Y-%m-%d %H:%M:%S' > "$out/taken-at.txt"
touch "$base/marker"
chmod -R a+rX "$base"
