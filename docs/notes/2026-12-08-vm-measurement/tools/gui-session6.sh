#!/bin/sh
# 묶음 6: V∗∗ap∗rt가 합친 프록시 예외 항목을 구라청소기가 나눠서 되돌리는지 검증.
# gg-gui-cleaner 복제본(gg-verify-merge, 원본 MAC)은 재시동 뒤 프록시 목록이 비어 있어서(원인 미확인),
# 묶음 1에서 잰 상태를 networksetup으로 다시 넣는다: V∗∗ap∗rt가 합친 한 항목 + V∗∗ap∗rt 값 + A∗∗x가 부팅 때 다시 넣은 값.
# IPin∗∗∗e 값(127.0.0.1:21300)도 넣어 세 프로그램이 같은 서비스를 건드리는 경우를 본다.
# 사용법: gui-session6.sh <구라청소기.app 경로>
set -u
app="$1"
here=$(cd "$(dirname "$0")/.." && pwd)
vm=gg-verify-merge; out="$here/runs/verify-merge"; v="$here/bin/vm.sh"
mkdir -p "$out"
log() { echo "[$(date +%H:%M:%S)] $*"; }
g() { "$v" ssh "$vm" "$@" </dev/null 2>/dev/null; }
wait_ssh() { ip=$(tart ip --wait 240 "$vm") || return 1; i=0; while [ $i -lt 80 ]; do nc -z -G 2 "$ip" 22 2>/dev/null && return 0; sleep 3; i=$((i+1)); done; return 1; }
sa() { g "pgrep -x SecurityAgent >/dev/null"; }

# 구라청소기 목록 경로와, 지우면 안 되는 이웃 경로를 하나씩 본다.
left() {
  g '
echo "## 프록시 예외(서비스마다 한 줄에 한 항목)"
networksetup -listallnetworkservices | tail -n +2 | while IFS= read -r s; do s=${s#\*}; echo "[$s]"; networksetup -getproxybypassdomains "$s" | sed "s/^/  | /"; done
echo "## 방화벽 앱 예외"
/usr/libexec/ApplicationFirewall/socketfilterfw --listapps | grep -E "^[0-9]+ :"
echo "## 경로"
for p in /Applications/C∗o∗s∗ebEX /Library/LaunchAgents/com.in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist \
  "/Library/Internet Plug-Ins/npC∗o∗s∗ebEXPlugin.plugin" "/Library/Internet Plug-Ins/npi∗il∗∗ec∗o∗s∗ebex.plugin" \
  "/Library/Application Support/i∗iL∗∗E/C∗o∗s∗ebEX" "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/c∗o∗s∗ebex" \
  /Library/Frameworks/C∗o∗s∗ebEXFramework.framework /Library/Google/Chrome/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.json \
  /Library/Application\ Support/Mozilla/NativeMessagingHosts/kr.co.i∗il∗∗e.c∗o∗s∗ebex.firefox.json \
  /private/var/root/Library/Preferences/in∗∗∗ch.IN∗S∗∗EC∗o∗s∗ebEXSvc.plist \
  /Applications/So∗t∗∗∗um /Library/LaunchDaemons/com.so∗t∗∗∗um.an∗s∗∗n.plist /private/var/root/.An∗S∗∗n4PC /private/var/root/.npki_pkcs11.cnf \
  "-- 남아야 함" /private/var/root/.so∗t∗∗∗um/certstorage "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X" \
  "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/cro∗∗∗x" "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex" \
  /Users/admin/Library/Preferences/NPKI /Applications/V∗∗ap∗rt /Applications/Del∗∗∗o /Applications/To∗∗∗Enn∗K∗y "/Library/Application Support/ah∗l∗b"; do
  case "$p" in --*) echo "$p"; continue;; esac
  if sudo test -e "$p" || sudo test -L "$p"; then echo "  있음 $p"; else echo "  없음 $p"; fi
done
echo "## 시스템 키체인 인증서"
security find-certificate -a -Z /Library/Keychains/System.keychain | awk "/^SHA-1/{h=\$3} /\"labl\"/{print \"  \" h \" \" \$0}" | sed "s/<blob>=//"
echo "## 관리자 신뢰"
security dump-trust-settings -d 2>&1 | grep -E "^Cert [0-9]|Number of"
echo "## 사용자 신뢰"
security dump-trust-settings 2>&1 | grep -E "^Cert [0-9]|Number of|No Trust"
echo "## 설치 기록"
pkgutil --pkgs | grep -iE "in∗∗∗ch|so∗t∗∗∗um|ah∗l∗b|w∗z∗∗ra|r∗∗n|i∗il∗∗e" | sed "s/^/  /"
echo "## launchd"
sudo launchctl print system 2>/dev/null | grep -iE "an∗s∗∗n|in∗∗∗ch|a∗∗x|w∗z∗∗ra|r∗∗n" | sed "s/^/  /"
launchctl print gui/501 2>/dev/null | grep -iE "an∗s∗∗n|in∗∗∗ch|a∗∗x" | sed "s/^/  /"
echo "## 프로세스"
pgrep -lif "an∗s∗∗n|c∗o∗s∗eb|a∗∗x" | sed "s/^/  /"
'
}

record() { # prev step
  "$v" snap "$vm" "$2" "$out" >/dev/null </dev/null
  [ -n "$1" ] && "$here/bin/snap-diff.sh" "$out/$1" "$out/$2" > "$out/diff-$1--$2.txt"
  left > "$out/$2-left.txt" 2>&1
}

tart list | grep -q " $vm " || { log "$vm 이 없습니다"; exit 1; }
log "$vm 창을 띄웁니다"
tart list | grep " $vm " | grep -q running || (nohup tart run "$vm" > "$here/run-$vm.log" 2>&1 &)
wait_ssh || { log "SSH 실패"; exit 1; }; sleep 40
g 'sudo networksetup -setproxybypassdomains Ethernet "*.local 169.254/16 lx.a∗∗xsvc.com localhost" 127.0.0.1:16105 lx.a∗∗xsvc.com 127.0.0.1:21300'
record "" 0-before
log "지우기 전 상태:"; sed 's/^/    /' "$out/0-before-left.txt" | head -60

tar -C "$(dirname "$app")" -cf - "$(basename "$app")" | "$v" ssh "$vm" "cd /Applications && rm -rf '/Applications/$(basename "$app")' && tar -xf -"
log ">>> 구라청소기를 엽니다. 찾은 프로그램(A∗∗x, C∗o∗s∗eb EX, IPin∗∗∗e, An∗S∗∗n)을 모두 골라 제거해 주세요."
log "    인증서 확인 창(인증서마다)과 비밀번호 창에 admin 을 입력합니다. 결과 화면을 확인한 뒤 구라청소기를 종료(Cmd+Q)해 주세요."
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
log "지운 뒤 상태:"; sed 's/^/    /' "$out/1-after-left.txt" | head -60
log "묶음 6 끝"
