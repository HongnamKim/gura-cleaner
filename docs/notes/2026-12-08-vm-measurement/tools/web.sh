#!/bin/sh
# 가상 맥 Safari를 WebDriver로 열어 둔다(2026-12-09). 페이지 탐색은 가상 맥 안에서만 한다.
# 사용법: web.sh up <vm>    — gg-base를 <vm>으로 복제해 띄우고 safaridriver를 켜고, 메인 맥 4444 → 가상 맥 4444 터널을 연다
#         web.sh down <vm>  — 터널을 닫고 가상 맥을 멈춘다
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
v="$here/bin/vm.sh"; cmd="$1"; vm="$2"
case "$cmd" in
  up)
    tart list | grep -q " $vm " || tart clone gg-base "$vm"
    tart list | grep " $vm " | grep -q running || (nohup tart run --no-graphics "$vm" > "$here/run-$vm.log" 2>&1 &)
    ip=$(tart ip --wait 300 "$vm")
    i=0; until nc -z -G 2 "$ip" 22 2>/dev/null; do i=$((i+1)); [ $i -lt 100 ] || exit 1; sleep 3; done
    sleep 20
    "$v" ssh "$vm" 'sudo safaridriver --enable && (pgrep -x safaridriver >/dev/null || sudo launchctl asuser 501 sudo -u admin nohup /usr/bin/safaridriver -p 4444 >/dev/null 2>&1 &) ; sleep 3; pgrep -lx safaridriver' </dev/null
    SSH_ASKPASS="$here/bin/askpass.sh" SSH_ASKPASS_REQUIRE=force \
      ssh -f -N -o ExitOnForwardFailure=yes -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -o LogLevel=ERROR \
        -o PreferredAuthentications=password,keyboard-interactive -o PubkeyAuthentication=no \
        -L 4444:127.0.0.1:4444 "admin@$ip"
    curl -s http://127.0.0.1:4444/status; echo ;;
  down)
    pkill -f "ssh -f -N .*-L 4444:127.0.0.1:4444" || true
    tart stop "$vm" ;;
esac
