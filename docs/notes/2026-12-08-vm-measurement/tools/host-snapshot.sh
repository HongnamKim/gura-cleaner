#!/bin/sh
# 메인 맥 상태 기록(가상 맥 조사 전후 비교용). 사용법: host-snapshot.sh <출력 폴더>
set -u
out="$1"; mkdir -p "$out"
brew list --formula | sort > "$out/brew-formula.txt" 2>&1
brew list --cask | sort > "$out/brew-cask.txt" 2>&1
brew tap | sort > "$out/brew-tap.txt" 2>&1
ls -A "$(brew --cache)/downloads" 2>/dev/null | sort > "$out/brew-cache-downloads.txt"
ls -A "$HOME" | sort > "$out/home.txt"
ls -A "$HOME/.ssh" 2>/dev/null | sort > "$out/ssh-dir.txt"
shasum -a 256 "$HOME/.ssh/known_hosts" > "$out/known_hosts.sha256" 2>&1
for d in "Library/Caches" "Library/Application Support" "Library/Preferences" "Library/LaunchAgents" "Library/HTTPStorages"; do
  ls -A "$HOME/$d" 2>/dev/null | sort > "$out/home-$(echo "$d" | tr ' /' '__').txt"
done
ls -A /Applications | sort > "$out/applications.txt"
for d in /Library/LaunchDaemons /Library/LaunchAgents /Library/Extensions "/Library/Application Support" /Library/PrivilegedHelperTools; do
  ls -A "$d" 2>/dev/null | sort > "$out/sys-$(echo "$d" | tr ' /' '__').txt"
done
pkgutil --pkgs | sort > "$out/pkgutil.txt"
security find-certificate -a -Z /Library/Keychains/System.keychain 2>/dev/null | awk '/^SHA-1/{print $3}' | sort > "$out/certs-system-sha1.txt"
security find-certificate -a -Z "$HOME/Library/Keychains/login.keychain-db" 2>/dev/null | awk '/^SHA-1/{print $3}' | sort > "$out/certs-login-sha1.txt"
security dump-trust-settings -d > "$out/trust-admin.txt" 2>&1
security dump-trust-settings > "$out/trust-user.txt" 2>&1
systemextensionsctl list > "$out/sysext.txt" 2>&1
launchctl list | awk 'NR>1{print $3}' | grep -v '^application\.' | sort > "$out/launchctl-gui-labels.txt"
if [ -f /var/db/dhcpd_leases ]; then cat /var/db/dhcpd_leases > "$out/dhcpd_leases.txt"; else echo "(파일 없음)" > "$out/dhcpd_leases.txt"; fi
df -k / > "$out/df.txt"
date '+%Y-%m-%d %H:%M:%S' > "$out/taken-at.txt"
