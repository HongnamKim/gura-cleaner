# 구라청소기 root 스크립트와 같은 함수로 ASTx 에이전트를 내리고, 다시 살아나는지 본다.
killexact() { /usr/sbin/lsof -a -p "$1" -d txt -Fn 2>/dev/null | /usr/bin/grep -qxF "n$2" || return 0; /bin/kill -TERM "$1" 2>/dev/null; /bin/sleep 1; /bin/kill -0 "$1" 2>/dev/null && /bin/kill -KILL "$1" 2>/dev/null; return 0; }
bootout() { out=$(/bin/launchctl bootout "$1" 2>&1) && return 0; case "$out" in *"No such process"*|*"Could not find"*|*"not find specified service"*) return 0;; esac; printf '%s' "$out"; return 1; }
echo "전: system=$(launchctl print system | grep -c 'com.astx.firewall.Agent') gui=$(launchctl print gui/501 | grep -c 'com.astx.firewall.Agent')"
bootout system/com.astx.firewall.Daemon; echo "bootout system/firewalld => $?"
bootout gui/501/com.astx.firewall.Agent; echo "bootout gui/501/firewallAgent => $?"
bootout system/com.astx.firewall.Agent; echo "bootout system/firewallAgent => $?"
for p in $(pgrep -f /Applications/AhnLab/ASTx/); do killexact $p "$(ps -o comm= -p $p)"; done
sleep 10
echo "후: system=$(launchctl print system | grep -c 'com.astx.firewall.Agent') gui=$(launchctl print gui/501 | grep -c 'com.astx.firewall.Agent')"
echo "프로세스:"; pgrep -lf astx || echo "  없음"
