#!/bin/sh
# 옛 macOS에서 구라청소기가 동작하는지 확인한다(2026-12-08).
# 1) 앱이 읽는 시스템 명령의 출력 형식을 설치 전·후로 기록한다.
# 2) ASTx(우리은행 astx.dmg, 방화벽·프록시·launchd·인증서 흔적이 모두 생김)를 명령줄로 설치한다.
# 3) 구라청소기(릴리스 파일)를 사용자 세션에서 열고, 사용자가 지운 뒤 남은 것을 기록한다.
# 사용법: oldos-check.sh <가상 맥 이름> <이미지> <구라청소기.app 경로>
set -u
vm="$1"; image="$2"; app="$3"
here=$(cd "$(dirname "$0")/.." && pwd)
v="$here/bin/vm.sh"; out="$here/runs/$vm"; mkdir -p "$out"
log() { echo "[$(date +%H:%M:%S)] $*"; }
g() { "$v" ssh "$vm" "$@" </dev/null 2>/dev/null; }
wait_ssh() { ip=$(tart ip --wait 300 "$vm") || return 1; i=0; while [ $i -lt 100 ]; do nc -z -G 2 "$ip" 22 2>/dev/null && return 0; sleep 3; i=$((i+1)); done; return 1; }
sa() { g "pgrep -x SecurityAgent >/dev/null"; }

probe() { # 앱이 읽는 명령 출력. 공백·탭이 보이도록 cat -vet
  g '
echo "## sw_vers"; sw_vers
echo "## socketfilterfw --listapps (cat -vet)"; /usr/libexec/ApplicationFirewall/socketfilterfw --listapps | cat -vet; echo "exit=$?"
echo "## bootout 없는 서비스: system"; sudo launchctl bootout system/kr.gura.none 2>&1 | cat -vet; echo "exit=$?"
echo "## bootout 없는 서비스: gui/501"; sudo launchctl bootout gui/501/kr.gura.none 2>&1 | cat -vet; echo "exit=$?"
echo "## launchctl print 없는 서비스"; launchctl print system/kr.gura.none >/dev/null 2>&1; echo "exit=$?"
echo "## launchctl print astx"; sudo launchctl print system/com.astx.firewall.Daemon >/dev/null 2>&1; echo "system daemon exit=$?"
sudo launchctl print system/com.astx.firewall.Agent >/dev/null 2>&1; echo "system agent exit=$?"
launchctl print gui/501/com.astx.firewall.Agent >/dev/null 2>&1; echo "gui agent exit=$?"
echo "## 프록시 예외"
networksetup -listallnetworkservices | tail -n +2 | while IFS= read -r s; do s=${s#\*}; echo "[$s]"; networksetup -getproxybypassdomains "$s" | sed "s/^/  | /"; done
echo "## 경로"
for p in /Applications/AhnLab/ASTx /Applications/AhnLab /Library/LaunchDaemons/com.ahnlab.astxd.plist /Library/LaunchAgents/com.ahnlab.astxagent.plist \
  "/Library/Application Support/AhnLab/ASTx" "/Users/admin/Library/Application Support/AhnLab/ASTx" /Users/admin/Library/Preferences/NPKI; do
  if sudo test -e "$p" || sudo test -L "$p"; then echo "  있음 $p"; else echo "  없음 $p"; fi
done
echo "## 시스템 키체인 인증서"
security find-certificate -a -Z /Library/Keychains/System.keychain | awk "/^SHA-1/{h=\$3} /\"labl\"/{print \"  \" h \" \" \$0}" | sed "s/<blob>=//"
echo "## 관리자 신뢰"; security dump-trust-settings -d 2>&1 | grep -E "^Cert [0-9]|Number of|No Trust"
echo "## 설치 기록"; pkgutil --pkgs | grep -i ahnlab | sed "s/^/  /"
echo "## 프로세스"; pgrep -lf "astx|AhnLab" | sed "s/^/  /"
'
}

tart list | grep -q " $vm " || { log "$image 를 $vm 으로 복제합니다"; tart clone "$image" "$vm" || exit 1; }
log "$vm 창을 띄웁니다"
tart list | grep " $vm " | grep -q running || (nohup tart run "$vm" > "$here/run-$vm.log" 2>&1 &)
wait_ssh || { log "SSH 실패"; exit 1; }; sleep 40
g "sudo -n true" || { log "sudo가 암호를 요구합니다"; exit 1; }
g "sudo mkdir -p /Users/admin/Library/Preferences/NPKI && sudo touch /Users/admin/Library/Preferences/NPKI/keep && sudo chown -R admin /Users/admin/Library/Preferences/NPKI"
probe > "$out/0-clean.txt" 2>&1; log "설치 전 기록: $out/0-clean.txt"

# ASTx 설치 파일은 아키텍처 표시가 없어 Apple 실리콘에서는 로제타가 있어야 설치된다(소유자 승인, 2026-12-08: 시험용 가상 맥에서만).
log "로제타를 설치합니다"
g '/usr/bin/pgrep -q oahd || sudo softwareupdate --install-rosetta --agree-to-license 2>&1 | tail -1'
log "ASTx를 명령줄로 설치합니다"
g 'cd /private/var/tmp && curl -fsSL -o astx.dmg https://www.wooribank.com/download/ASTX2/astx.dmg && hdiutil attach -nobrowse -readonly -mountpoint /private/var/tmp/m astx.dmg >/dev/null && sudo installer -pkg "$(ls /private/var/tmp/m/*.pkg | head -1)" -target / 2>&1 | tail -2; hdiutil detach /private/var/tmp/m >/dev/null; sleep 10'
probe > "$out/1-installed.txt" 2>&1; log "설치 후 기록: $out/1-installed.txt"

tar -C "$(dirname "$app")" -cf - "$(basename "$app")" | "$v" ssh "$vm" "cd /Applications && rm -rf '/Applications/$(basename "$app")' && tar -xf -"
log ">>> [$vm] 구라청소기를 엽니다. 찾은 AhnLab Safe Transaction을 골라 제거해 주세요."
log "    비밀번호 창에 admin 을 입력합니다. 결과 화면을 확인한 뒤 구라청소기를 종료(Cmd+Q)해 주세요."
g "sudo launchctl asuser 501 sudo -u admin open '/Applications/$(basename "$app")'"
seen=0; shown=0; i=0
while [ $i -lt 900 ]; do
  if g "pgrep -f 'MacOS/GuraCleaner' >/dev/null"; then seen=1
    if sa; then [ $shown = 0 ] && log "    확인/비밀번호 창이 떠 있습니다"; shown=1; else shown=0; fi
  elif [ $seen = 1 ] || [ $i -gt 15 ]; then break; fi
  sleep 4; i=$((i+1))
done
[ $seen = 1 ] || log "    구라청소기가 실행되지 않았습니다"
log "    구라청소기 종료됨. 10초 뒤 기록합니다"; sleep 10
probe > "$out/2-after.txt" 2>&1; log "지운 뒤 기록: $out/2-after.txt"
tart stop "$vm" >/dev/null 2>&1
log "$vm 끝"
