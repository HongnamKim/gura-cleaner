#!/bin/sh
# 묶음 25: To∗∗∗En nx∗ir∗∗∗ll과 K∗yS∗a∗p Biz 2.2(둘 다 To∗∗∗En EX·Cro∗∗∗X Service 함께 설치)를 새 구라청소기가 지우는지 검증한다(2026-12-09).
# gg-n∗∗w(우∗국예금 nx∗ir∗∗∗ll SSH 설치 후 재시동)를 gg-verify-n∗∗w로 복제하고, 우∗카드 K∗yS∗a∗p Biz 2.2를 더 설치한 뒤 앱을 연다.
# 사용법: gui-session12.sh <구라청소기.app 경로>
set -u
app="$1"
here=$(cd "$(dirname "$0")/.." && pwd)
v="$here/bin/vm.sh"; vm=gg-verify-n∗∗w; out="$here/runs/verify-n∗∗w"; mkdir -p "$out"
log() { echo "[$(date +%H:%M:%S)] $*"; }
g() { "$v" ssh "$vm" "$@" </dev/null 2>/dev/null; }
wait_ssh() { ip=$(tart ip --wait 240 "$vm") || return 1; i=0; while [ $i -lt 80 ]; do nc -z -G 2 "$ip" 22 2>/dev/null && return 0; sleep 3; i=$((i+1)); done; return 1; }
sa() { g "pgrep -x SecurityAgent >/dev/null"; }

left() {
  g '
echo "## 프록시 예외"
networksetup -listallnetworkservices | tail -n +2 | while IFS= read -r s; do s=${s#\*}; echo "[$s]"; networksetup -getproxybypassdomains "$s" | sed "s/^/  | /"; done
echo "## 경로"
for p in "/Applications/K∗yS∗a∗p biz v2.2" "/Applications/K∗yS∗a∗p biz v2.1" "/Library/Application Support/r∗∗nsecure/biz" /Library/Frameworks/KS∗∗zApp.framework \
  "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/biz.json" \
  /Applications/r∗∗nsecure/To∗∗∗Ennx∗ir∗∗∗ll /Library/Extensions/T∗∗WNet.kext /Library/LaunchDaemons/com.o∗xk∗∗∗el.T∗∗WNet.plist \
  "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/nx∗ir∗∗∗ll" "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/nx∗ir∗∗∗ll.json" \
  /Applications/Cro∗∗∗X/to∗∗∗enex "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex" /Library/Google/Chrome/NativeMessagingHosts/kr.co.r∗∗n.to∗∗∗enex.json \
  "/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.r∗∗n.to∗∗∗enex.firefox.json" "/Library/Internet Plug-Ins/npr∗∗nto∗∗∗enex.plugin" \
  /Applications/Cro∗∗∗X/cro∗∗∗x "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/cro∗∗∗x" /Users/admin/Library/LaunchAgents/kr.co.i∗il∗∗e.cro∗∗∗x-service.plist \
  "-- 남아야 함" "/Library/Application Support/r∗∗nsecure" /Applications/r∗∗nsecure /Applications/Cro∗∗∗X "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X" \
  /Library/Google/Chrome/NativeMessagingHosts/com.apple.passwordmanager.json /Users/admin/Library/Preferences/NPKI; do
  case "$p" in --*) echo "$p"; continue;; esac
  if sudo test -e "$p" || sudo test -L "$p"; then echo "  있음 $p"; else echo "  없음 $p"; fi
done
echo "## 적재된 커널 확장"
kmutil showloaded 2>/dev/null | grep -i t∗∗w | sed "s/^/  /"
echo "## pf"
sudo pfctl -s Anchors 2>/dev/null | sed "s/^/  /"
echo "## 시스템 키체인 인증서"
security find-certificate -a -Z /Library/Keychains/System.keychain | awk "/^SHA-1/{h=\$3} /\"labl\"/{print \"  \" h \" \" \$0}" | sed "s/<blob>=//"
echo "## 관리자 신뢰"
security dump-trust-settings -d 2>&1 | grep -E "^Cert [0-9]|Number of|No Trust"
echo "## 설치 기록"
pkgutil --pkgs | grep -iE "r∗∗nsecure|i∗il∗∗e" | sed "s/^/  /"
echo "## launchd"
sudo launchctl print system 2>/dev/null | grep -iE "i∗il∗∗e|r∗∗n|o∗xk∗∗∗el" | sed "s/^/  /"
launchctl print gui/501 2>/dev/null | grep -iE "i∗il∗∗e|r∗∗n|o∗xk∗∗∗el" | sed "s/^/  /"
echo "## 프로세스"
pgrep -lf "bizapp|KS∗∗z|Cro∗∗∗X|Cro∗∗∗x|nx∗ir∗∗∗ll|kextload" | sed "s/^/  /"
'
}

record() { # prev step
  "$v" snap "$vm" "$2" "$out" >/dev/null </dev/null
  [ -n "$1" ] && "$here/bin/snap-diff.sh" "$out/$1" "$out/$2" > "$out/diff-$1--$2.txt"
  left > "$out/$2-left.txt" 2>&1
}

tart list | grep -q " $vm " || { log "gg-n∗∗w 를 $vm 으로 복제합니다"; tart clone gg-n∗∗w "$vm"; }
log "$vm 창을 띄웁니다"
tart list | grep " $vm " | grep -q running || (nohup tart run "$vm" > "$here/run-$vm.log" 2>&1 &)
wait_ssh || { log "SSH 실패"; exit 1; }; sleep 40
log "우∗카드 K∗yS∗a∗p Biz 2.2를 더 설치합니다"
g 'cd /private/var/tmp && curl -fsSL -o ks∗∗z22.pkg https://pc.w∗ori∗∗∗d.com/dcpc/r∗∗nx/ks∗∗z/module/KS∗∗z_Installer_Mac.pkg && sudo installer -pkg ks∗∗z22.pkg -target / 2>&1 | tail -1'
record "" 0-before
log "지우기 전 상태:"; sed 's/^/    /' "$out/0-before-left.txt" | head -70
tar -C "$(dirname "$app")" -cf - "$(basename "$app")" | "$v" ssh "$vm" "cd /Applications && rm -rf '/Applications/$(basename "$app")' && tar -xf -"
log ">>> [$vm] 구라청소기를 엽니다. 찾은 프로그램(To∗∗∗En nx∗ir∗∗∗ll, K∗yS∗a∗p Biz, To∗∗∗En EX, Cro∗∗∗X Service)을 모두 골라 제거해 주세요."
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
log "묶음 25 끝"
