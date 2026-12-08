#!/bin/sh
# 묶음 5: 새 구라청소기로 ASTx 전체 제거 검증(방화벽·프록시 포함, ASTx 데몬이 살아 있는 상태).
# gg-astx(SSH 설치 + 재시동 상태)를 gg-verify-astx 로 복제해 쓴다. 복제본은 MAC 주소가 바뀌어 프록시 설정이 초기화되지만,
# ASTx 데몬이 부팅 때 lx.astxsvc.com 을 다시 넣는다.
# 사용법: gui-session5.sh <구라청소기.app 경로>
set -u
app="$1"
here=$(cd "$(dirname "$0")/.." && pwd)
vm=gg-verify-astx; out="$here/runs/verify-astx"; v="$here/bin/vm.sh"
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
for p in /Applications/CrossWebEX /Library/LaunchAgents/com.initech.INISAFECrossWebEXSvc.plist \
  "/Library/Internet Plug-Ins/npCrossWebEXPlugin.plugin" "/Library/Internet Plug-Ins/npinilinecrosswebex.plugin" \
  "/Library/Application Support/iniLINE/CrossWebEX" "/Library/Application Support/iniLINE/CrossEX/crosswebex" \
  /Library/Frameworks/CrossWebEXFramework.framework /Library/Google/Chrome/NativeMessagingHosts/kr.co.iniline.crosswebex.json \
  /Library/Application\ Support/Mozilla/NativeMessagingHosts/kr.co.iniline.crosswebex.firefox.json \
  /private/var/root/Library/Preferences/initech.INISAFECrossWebEXSvc.plist \
  /Applications/SoftForum /Library/LaunchDaemons/com.softforum.anysign.plist /private/var/root/.AnySign4PC /private/var/root/.npki_pkcs11.cnf \
  /Applications/AhnLab/ASTx /Library/LaunchDaemons/com.ahnlab.astxd.plist /Library/LaunchAgents/com.ahnlab.astxagent.plist \
  "/Library/Application Support/AhnLab/ASTx" "/Users/admin/Library/Application Support/AhnLab/ASTx" \
  "-- 남아야 함" /private/var/root/.softforum/certstorage "/Library/Application Support/iniLINE/CrossEX" \
  "/Library/Application Support/iniLINE/CrossEX/crossex" "/Library/Application Support/iniLINE/CrossEX/touchenex" \
  /Users/admin/Library/Preferences/NPKI /Applications/Veraport /Applications/Delfino /Applications/TouchEnnxKey "/Library/Application Support/ahnlab"; do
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
pkgutil --pkgs | grep -iE "initech|softforum|ahnlab|wizvera|raon|iniline" | sed "s/^/  /"
echo "## launchd"
sudo launchctl print system 2>/dev/null | grep -iE "anysign|initech|astx|wizvera|raon" | sed "s/^/  /"
launchctl print gui/501 2>/dev/null | grep -iE "anysign|initech|astx" | sed "s/^/  /"
echo "## 프로세스"
pgrep -lif "anysign|crossweb|astx" | sed "s/^/  /"
'
}

record() { # prev step
  "$v" snap "$vm" "$2" "$out" >/dev/null </dev/null
  [ -n "$1" ] && "$here/bin/snap-diff.sh" "$out/$1" "$out/$2" > "$out/diff-$1--$2.txt"
  left > "$out/$2-left.txt" 2>&1
}

tart list | grep -q " $vm " || { log "gg-astx 를 $vm 으로 복제합니다"; tart clone gg-astx "$vm"; }
log "$vm 창을 띄웁니다"
tart list | grep " $vm " | grep -q running || (nohup tart run "$vm" > "$here/run-$vm.log" 2>&1 &)
wait_ssh || { log "SSH 실패"; exit 1; }; sleep 40
record "" 0-before
log "지우기 전 상태:"; sed 's/^/    /' "$out/0-before-left.txt" | head -60

tar -C "$(dirname "$app")" -cf - "$(basename "$app")" | "$v" ssh "$vm" "cd /Applications && rm -rf '/Applications/$(basename "$app")' && tar -xf -"
log ">>> 구라청소기를 엽니다. ASTx 를 골라 제거해 주세요."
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
log "묶음 5 끝"
