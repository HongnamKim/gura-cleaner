#!/bin/sh
# 제품 하나를 원본 가상 맥 복제본에서 측정한다.
# 사용법: measure.sh <이름> <설치 파일 URL>   결과: runs/<이름>/
set -u
name="$1"; url="$2"
here=$(cd "$(dirname "$0")/.." && pwd)
vm="gg-$name"; out="$here/runs/$name"; v="$here/bin/vm.sh"
mkdir -p "$out"
log() { echo "[$(date +%H:%M:%S)] $*"; }
wait_ssh() { ip=$(tart ip --wait 240 "$vm") || return 1; i=0; while [ $i -lt 80 ]; do nc -z -G 2 "$ip" 22 2>/dev/null && return 0; perl -e 'select(undef,undef,undef,3)'; i=$((i+1)); done; return 1; }
tart list | grep -q " $vm " && { log "이미 있음: $vm"; exit 1; }
tart clone gg-base "$vm" || exit 1
tart run --no-graphics "$vm" > "$here/run-$vm.log" 2>&1 &
wait_ssh || { log "SSH 실패"; exit 1; }; perl -e 'select(undef,undef,undef,30)'
log "설치 전 기록"; "$v" snap "$vm" 0-before "$out" >/dev/null
log "다운로드·서명"
"$v" ssh "$vm" "set -e; mkdir -p /private/var/tmp/dl; cd /private/var/tmp/dl
curl -fsSL -A 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15' -o inst.bin '$url'
ls -l inst.bin; shasum -a 256 inst.bin
case '$url' in *.dmg*) hdiutil attach -nobrowse -readonly -mountpoint /private/var/tmp/dl/mnt inst.bin >/dev/null 2>&1; p=\$(ls mnt/*.pkg | head -1);; *) p=inst.bin;; esac
ln -sf \"/private/var/tmp/dl/\$p\" /private/var/tmp/dl/target.pkg
pkgutil --check-signature /private/var/tmp/dl/target.pkg
rm -rf exp; pkgutil --expand-full /private/var/tmp/dl/target.pkg exp
grep -E 'pkg-ref id=.*#|<title|os-version|hostArchitectures' exp/Distribution 2>/dev/null || true
for s in \$(find exp -path '*/Scripts/*' -type f -maxdepth 4); do echo \"--- \$s\"; file -b \"\$s\"; done" > "$out/download.txt" 2>&1 || { log "다운로드/서명 단계 실패"; cat "$out/download.txt"; }
mkdir -p "$out/scripts"
"$v" ssh "$vm" "cd /private/var/tmp/dl/exp && tar -cf - Distribution \$(find . -path '*/Scripts/*' -type f -maxdepth 4) 2>/dev/null" | tar -C "$out/scripts" -xf - 2>/dev/null
log "설치"
"$v" ssh "$vm" "sudo perl -e 'alarm 600; exec @ARGV' installer -pkg /private/var/tmp/dl/target.pkg -target / 2>&1; echo exit=\$?; sudo grep -E '\./(pre|post)install' /var/log/install.log | grep -vE 'Preparing|Executing' | sed 's/^.*\]: //'" > "$out/install.txt" 2>&1
tail -3 "$out/install.txt"
log "설치 후 기록"; "$v" snap "$vm" 1-installed "$out" >/dev/null
log "재시동"; "$v" ssh "$vm" 'sudo shutdown -r now' >/dev/null 2>&1; perl -e 'select(undef,undef,undef,20)'
wait_ssh || { log "재시동 후 SSH 실패"; exit 1; }; perl -e 'select(undef,undef,undef,60)'
"$v" ssh "$vm" 'pgrep -l SecurityAgent || echo "승인 창 없음"; sudo log show --last 3m --predicate "process == \"authd\"" --style compact 2>/dev/null | grep -E "authorizing right|running mechanism builtin:authenticate" | tail -5; systemextensionsctl list 2>&1 | tail -3; ps -axo user,pid,comm | grep -viE "/System/|/usr/(libexec|sbin|bin)/|^USER|launchd|kernel_task|/sbin/" ' > "$out/after-reboot.txt" 2>&1
log "재시동 후 기록"; "$v" snap "$vm" 2-rebooted "$out" >/dev/null
"$here/bin/snap-diff.sh" "$out/0-before" "$out/1-installed" > "$out/diff-0-1.txt"
"$here/bin/snap-diff.sh" "$out/1-installed" "$out/2-rebooted" > "$out/diff-1-2.txt"
"$here/bin/snap-diff.sh" "$out/0-before" "$out/2-rebooted" > "$out/diff-0-2.txt"
"$v" ssh "$vm" 'sudo shutdown -h now' >/dev/null 2>&1
wait
log "끝: $name"
