#!/bin/sh
# 묶음 7: 실측한 5개 제품(V∗∗ap∗rt, Del∗∗∗o, To∗∗∗En n∗K∗y+To∗∗∗En EX+Cro∗∗∗X Service, nP∗o∗e∗t, M∗Sa∗eViewer)을
# 새 구라청소기가 지우는지, 공용 폴더·공동인증서는 남기는지 검증한다.
# 설치 상태 원본을 남기려고 복제본을 쓴다:
#   gg-verify-merge(V∗∗ap∗rt·Del∗∗∗o·n∗K∗y 화면 설치) → gg-verify-5
#   gg-gui-np∗o∗e∗t(nP∗o∗e∗t 화면 설치, G3 사용자 신뢰) → gg-verify-np∗o∗e∗t
#   gg-m∗∗ka∗y(M∗Sa∗eViewer) → gg-verify-m∗∗ka∗y
# 사용법: gui-session7.sh <구라청소기.app 경로>
set -u
app="$1"
here=$(cd "$(dirname "$0")/.." && pwd)
v="$here/bin/vm.sh"
log() { echo "[$(date +%H:%M:%S)] $*"; }
g() { "$v" ssh "$vm" "$@" </dev/null 2>/dev/null; }
wait_ssh() { ip=$(tart ip --wait 240 "$vm") || return 1; i=0; while [ $i -lt 80 ]; do nc -z -G 2 "$ip" 22 2>/dev/null && return 0; sleep 3; i=$((i+1)); done; return 1; }
sa() { g "pgrep -x SecurityAgent >/dev/null"; }

left() {
  g '
echo "## 프록시 예외(서비스마다 한 줄에 한 항목)"
networksetup -listallnetworkservices | tail -n +2 | while IFS= read -r s; do s=${s#\*}; echo "[$s]"; networksetup -getproxybypassdomains "$s" | sed "s/^/  | /"; done
echo "## 경로"
for p in /Applications/V∗∗ap∗rt /Library/LaunchAgents/com.w∗z∗∗ra.v∗∗ap∗rt.plist ~/.w∗z∗∗ra/v∗∗ap∗rt.crt ~/.w∗z∗∗ra/v∗∗ap∗rt.dat ~/.w∗z∗∗ra/v∗∗ap∗rt_ca.crt \
  /Applications/Del∗∗∗o /Library/LaunchAgents/com.w∗z∗∗ra.del∗∗∗o.plist "/Library/Application Support/w∗z∗∗ra/del∗∗∗o" ~/.del∗∗∗o.conf \
  "/Applications/To∗∗∗En n∗K∗y" "/Library/Application Support/r∗∗nsecure/To∗∗∗En n∗K∗y" "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex/n∗k∗y.json" \
  /Library/Extensions/T∗∗HD.kext /Library/LaunchDaemons/com.r∗∗n.to∗∗∗en.n∗k∗y.plist /Library/LaunchAgents/com.r∗∗n.agent.to∗∗∗en.n∗k∗y.plist \
  /Library/LaunchAgents/com.r∗∗n.to∗∗∗en.UserAgent.plist \
  /Applications/Cro∗∗∗X/to∗∗∗enex "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/to∗∗∗enex" /Library/Google/Chrome/NativeMessagingHosts/kr.co.r∗∗n.to∗∗∗enex.json \
  "/Library/Application Support/Mozilla/NativeMessagingHosts/kr.co.r∗∗n.to∗∗∗enex.firefox.json" "/Library/Internet Plug-Ins/npr∗∗nto∗∗∗enex.plugin" \
  /Applications/Cro∗∗∗X/cro∗∗∗x "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X/cro∗∗∗x" ~/Library/LaunchAgents/kr.co.i∗il∗∗e.cro∗∗∗x-service.plist \
  "/Applications/nP∗o∗e∗t/nP∗o∗e∗t Online Security V1" /Library/LaunchDaemons/com.np∗o∗e∗t.n∗s∗∗t∗∗mn.plist /Library/LaunchAgents/com.np∗o∗e∗t.n∗∗∗sg∗ox.plist \
  /Applications/M∗Sa∗eViewer.app /Applications/M∗∗∗ro∗er.app \
  "-- 남아야 함" ~/.w∗z∗∗ra "/Library/Application Support/w∗z∗∗ra" "/Library/Application Support/r∗∗nsecure" /Applications/Cro∗∗∗X \
  "/Library/Application Support/i∗iL∗∗E/Cro∗∗∗X" /Applications/nP∗o∗e∗t /Library/Google/Chrome/NativeMessagingHosts/com.apple.passwordmanager.json \
  /Users/admin/Library/Preferences/NPKI ~/Library/Preferences/com.apple.LaunchServices/com.apple.launchservices.secure.plist; do
  case "$p" in --*) echo "$p"; continue;; esac
  if sudo test -e "$p" || sudo test -L "$p"; then echo "  있음 $p"; else echo "  없음 $p"; fi
done
echo "## 안내만 하는 변경(그대로 두어야 함)"
ls -ld /Library/Google ~/Library/Preferences/com.apple.LaunchServices/com.apple.launchservices.secure.plist 2>&1 | sed "s/^/  /"
systemextensionsctl list 2>&1 | sed "s/^/  /"
echo "## 시스템 키체인 인증서"
security find-certificate -a -Z /Library/Keychains/System.keychain | awk "/^SHA-1/{h=\$3} /\"labl\"/{print \"  \" h \" \" \$0}" | sed "s/<blob>=//"
echo "## 로그인 키체인 인증서"
security find-certificate -a -Z ~/Library/Keychains/login.keychain-db | awk "/^SHA-1/{h=\$3} /\"labl\"/{print \"  \" h \" \" \$0}" | sed "s/<blob>=//"
echo "## 관리자 신뢰"
security dump-trust-settings -d 2>&1 | grep -E "^Cert [0-9]|Number of|No Trust"
echo "## 사용자 신뢰"
security dump-trust-settings 2>&1 | grep -E "^Cert [0-9]|Number of|No Trust"
echo "## 설치 기록"
pkgutil --pkgs | grep -iE "w∗z∗∗ra|r∗∗n|i∗il∗∗e|np∗o∗e∗t|m∗∗ka∗y" | sed "s/^/  /"
echo "## launchd"
sudo launchctl print system 2>/dev/null | grep -iE "w∗z∗∗ra|r∗∗n|i∗il∗∗e|np∗o∗e∗t" | sed "s/^/  /"
launchctl print gui/501 2>/dev/null | grep -iE "w∗z∗∗ra|r∗∗n|i∗il∗∗e|np∗o∗e∗t" | sed "s/^/  /"
echo "## 프로세스"
pgrep -lif "v∗∗ap∗rt|del∗∗∗o|T∗K_|Cro∗∗∗XService|n∗s∗∗t∗∗mn|no∗∗∗in|n∗∗∗sg∗ox|M∗Sa∗e|M∗∗∗ro∗er" | sed "s/^/  /"
'
}

record() { # prev step
  "$v" snap "$vm" "$2" "$out" >/dev/null </dev/null
  [ -n "$1" ] && "$here/bin/snap-diff.sh" "$out/$1" "$out/$2" > "$out/diff-$1--$2.txt"
  left > "$out/$2-left.txt" 2>&1
}

run_one() { # 원본 복제본 출력폴더 안내
  src=$1; vm=$2; out="$here/runs/$3"; mkdir -p "$out"
  tart list | grep -q " $vm " || { log "$src 를 $vm 으로 복제합니다"; tart clone "$src" "$vm"; }
  log "$vm 창을 띄웁니다"
  tart list | grep " $vm " | grep -q running || (nohup tart run "$vm" > "$here/run-$vm.log" 2>&1 &)
  wait_ssh || { log "SSH 실패"; return 1; }; sleep 40
  record "" 0-before
  log "지우기 전 상태:"; sed 's/^/    /' "$out/0-before-left.txt" | grep -E "있음|^    ##" | head -60
  tar -C "$(dirname "$app")" -cf - "$(basename "$app")" | "$v" ssh "$vm" "cd /Applications && rm -rf '/Applications/$(basename "$app")' && tar -xf -"
  log ">>> [$vm] 구라청소기를 엽니다. $4"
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
  log "지운 뒤 상태:"; sed 's/^/    /' "$out/1-after-left.txt" | head -90
  tart stop "$vm" >/dev/null 2>&1
}

run_one gg-verify-merge gg-verify-5 verify-5 "찾은 프로그램(V∗∗ap∗rt, Del∗∗∗o, To∗∗∗En n∗K∗y, To∗∗∗En EX, Cro∗∗∗X Service)을 모두 골라 제거해 주세요."
run_one gg-gui-np∗o∗e∗t gg-verify-np∗o∗e∗t verify-np∗o∗e∗t "nP∗o∗e∗t Online Security V1 을 골라 제거해 주세요. 안내 문구(시스템 확장)가 보이는지도 봐 주세요."
run_one gg-m∗∗ka∗y gg-verify-m∗∗ka∗y verify-m∗∗ka∗y "M∗Sa∗eViewer 를 골라 제거해 주세요. 안내 문구(기본 앱 설정 파일)가 보이는지도 봐 주세요."
log "묶음 7 끝"
