#!/bin/sh
# 묶음 10: 홈택스·KB손보 설치 파일로 넣은 항목(IPinside 보강, MagicLine4NX, RAON K, AhnLab Online Security 방화벽)을
# 새 구라청소기가 지우는지 검증한다. gg-raonk(RAON K 설치 상태)를 gg-verify-hometax로 복제하고,
# 나머지 셋을 SSH로 더 설치한 뒤(신뢰 설정 없음 → 인증서 확인 창 없이 비밀번호 창만 뜸) 앱을 연다.
# 사용법: gui-session8.sh <구라청소기.app 경로>
set -u
app="$1"
here=$(cd "$(dirname "$0")/.." && pwd)
v="$here/bin/vm.sh"; vm=gg-verify-hometax; out="$here/runs/verify-hometax"; mkdir -p "$out"
log() { echo "[$(date +%H:%M:%S)] $*"; }
g() { "$v" ssh "$vm" "$@" </dev/null 2>/dev/null; }
wait_ssh() { ip=$(tart ip --wait 240 "$vm") || return 1; i=0; while [ $i -lt 80 ]; do nc -z -G 2 "$ip" 22 2>/dev/null && return 0; sleep 3; i=$((i+1)); done; return 1; }
sa() { g "pgrep -x SecurityAgent >/dev/null"; }

left() {
  g '
echo "## 프록시 예외"
networksetup -listallnetworkservices | tail -n +2 | while IFS= read -r s; do s=${s#\*}; echo "[$s]"; networksetup -getproxybypassdomains "$s" | sed "s/^/  | /"; done
echo "## 경로"
for p in /Applications/IPinside.app /Library/LaunchDaemons/com.interezen.nwsdaemon.plist \
  /Applications/MagicLine4NX /Library/LaunchAgents/com.dreamsecurity.MagicLine4NX.plist \
  /Applications/raonk /Library/LaunchAgents/com.raonwiz.raonk.plist \
  /Applications/AhnLab/ASP/Firewall "/Library/Internet Plug-Ins/npaosmgr.plugin" /Library/LaunchDaemons/com.aos.firewalld.plist \
  /Library/LaunchAgents/com.aos.firewallAgent.plist /private/var/log/aos.log /private/var/log/aoserr.log \
  "-- 남아야 함" /Applications/AhnLab /Applications/AhnLab/ASP /Users/admin/Library/Preferences/NPKI; do
  case "$p" in --*) echo "$p"; continue;; esac
  if sudo test -e "$p" || sudo test -L "$p"; then echo "  있음 $p"; else echo "  없음 $p"; fi
done
echo "## pf"
sudo pfctl -s Anchors 2>/dev/null | sed "s/^/  /"
echo "## 시스템 키체인 인증서"
security find-certificate -a -Z /Library/Keychains/System.keychain | awk "/^SHA-1/{h=\$3} /\"labl\"/{print \"  \" h \" \" \$0}" | sed "s/<blob>=//"
echo "## 관리자 신뢰"
security dump-trust-settings -d 2>&1 | grep -E "^Cert [0-9]|Number of|No Trust"
echo "## 설치 기록"
pkgutil --pkgs | grep -iE "interezen|dreamsecurity|mygreatcompany|ahnlab" | sed "s/^/  /"
echo "## launchd"
sudo launchctl print system 2>/dev/null | grep -iE "interezen|dreamsecurity|raonwiz|com.aos" | sed "s/^/  /"
launchctl print gui/501 2>/dev/null | grep -iE "interezen|dreamsecurity|raonwiz|com.aos" | sed "s/^/  /"
echo "## 프로세스"
pgrep -lif "NWSDaemon|IPinside|MagicLine|raonk|ahnlabfw" | sed "s/^/  /"
'
}

record() { # prev step
  "$v" snap "$vm" "$2" "$out" >/dev/null </dev/null
  [ -n "$1" ] && "$here/bin/snap-diff.sh" "$out/$1" "$out/$2" > "$out/diff-$1--$2.txt"
  left > "$out/$2-left.txt" 2>&1
}

tart list | grep -q " $vm " || { log "gg-raonk 를 $vm 으로 복제합니다"; tart clone gg-raonk "$vm"; }
log "$vm 창을 띄웁니다"
tart list | grep " $vm " | grep -q running || (nohup tart run "$vm" > "$here/run-$vm.log" 2>&1 &)
wait_ssh || { log "SSH 실패"; exit 1; }; sleep 40
log "IPinside, MagicLine4NX, AOS 방화벽을 더 설치합니다"
g 'set -e; mkdir -p /private/var/tmp/dl2; cd /private/var/tmp/dl2
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15"
curl -fsSL -A "$UA" -o ipinside.pkg https://sesw.hometax.go.kr/dn_dir/veraport/ipinside/NWS_IPinsideAgent.pkg
curl -fsSL -A "$UA" -o magicline.pkg https://sesw.hometax.go.kr/dn_dir/veraport/magic-pki/MagicLine4NX.pkg
curl -fsSL -A "$UA" -o aos.dmg http://ahnlabdownload.nefficient.co.kr/aos/sup/aosfirewall.dmg
hdiutil attach -nobrowse -readonly -mountpoint /private/var/tmp/dl2/mnt aos.dmg >/dev/null
shasum -a 256 ipinside.pkg magicline.pkg aos.dmg
for p in ipinside.pkg magicline.pkg "$(ls mnt/*.pkg | head -1)"; do sudo installer -pkg "$p" -target / 2>&1 | tail -1; done
hdiutil detach mnt >/dev/null' > "$out/install.txt" 2>&1
cat "$out/install.txt"; sleep 20
record "" 0-before
log "지우기 전 상태:"; sed 's/^/    /' "$out/0-before-left.txt" | head -70
tar -C "$(dirname "$app")" -cf - "$(basename "$app")" | "$v" ssh "$vm" "cd /Applications && rm -rf '/Applications/$(basename "$app")' && tar -xf -"
log ">>> [$vm] 구라청소기를 엽니다. 찾은 프로그램(IPinside, MagicLine4NX, RAON K, AhnLab Online Security 방화벽)을 모두 골라 제거해 주세요."
log "    비밀번호 창에 admin 을 입력합니다. 결과 화면을 확인한 뒤 구라청소기를 종료(Cmd+Q)해 주세요."
g "sudo launchctl asuser 501 sudo -u admin open '/Applications/$(basename "$app")'"
seen=0; shown=0; i=0
while [ $i -lt 600 ]; do
  if g "pgrep -f 'MacOS/GuraCleaner' >/dev/null"; then seen=1
    if sa; then [ $shown = 0 ] && log "    확인/비밀번호 창이 떠 있습니다"; shown=1; else shown=0; fi
  elif [ $seen = 1 ] || [ $i -gt 15 ]; then break; fi
  sleep 4; i=$((i+1))
done
log "    구라청소기 종료됨. 10초 뒤 기록합니다"; sleep 10
record 0-before 1-after
log "지운 뒤 상태:"; sed 's/^/    /' "$out/1-after-left.txt" | head -80
tart stop "$vm" >/dev/null 2>&1
log "묶음 10 끝"
