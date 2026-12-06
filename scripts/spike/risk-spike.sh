#!/bin/bash
# 구라청소기 위험 실험 (설계 7장 R3·R4·R5, 신뢰 설정 내보내기). 일회성 실험이다.
# 더미 LaunchDaemon과 더미 루트 인증서를 잠깐 추가했다가 지운다. 실제 보안 프로그램은 건드리지 않는다.
#
# 사용법: risk-spike.sh setup | observe | teardown | rebootout | cancel-test
set -euo pipefail

W="${TMPDIR:-/tmp/}gura-spike"
LABEL="io.github.hongnamkim.guracleaner.spike"
PLIST="/Library/LaunchDaemons/$LABEL.plist"
SYSKC="/Library/Keychains/System.keychain"
CN="GuraCleaner Spike CA"

# 셸 인자 이스케이프 (안전 규칙 4): 작은따옴표로 감싸고 ' 는 '\'' 로 바꾼다.
q() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }

# 앱(Task 8)과 같은 형식으로 root 실행: 비밀번호 창 1회, 스크립트 경로는 argv로 전달.
run_admin() {
  /usr/bin/osascript -e 'on run argv' \
    -e 'do shell script "/bin/sh " & quoted form of (item 1 of argv) with administrator privileges without altering line endings' \
    -e 'end run' "$1"
}

# 계획 Task 7의 root 스크립트 머리말과 동일.
header() {
  cat <<'EOF'
#!/bin/sh
set -u
step() { idx=$1; shift; if out=$("$@" 2>&1); then printf 'RESULT\t%s\tok\n' "$idx"; else printf 'RESULT\t%s\tfail\t%s\n' "$idx" "$(printf '%s' "$out" | /usr/bin/tr '\t\n' '  ')"; fi; }
killexact() { /usr/sbin/lsof -a -p "$1" -d txt -Fn 2>/dev/null | /usr/bin/grep -qxF "n$2" || return 0; /bin/kill -TERM "$1" 2>/dev/null; /bin/sleep 1; /bin/kill -0 "$1" 2>/dev/null && /bin/kill -KILL "$1" 2>/dev/null; return 0; }
bootout() { out=$(/bin/launchctl bootout "$1" 2>&1) && return 0; case "$out" in *"No such process"*|*"Could not find"*|*"not find specified service"*) return 0;; esac; printf '%s' "$out"; return 1; }
untrust() { out=$(/usr/bin/security remove-trusted-cert "$@" 2>&1) && return 0; case "$out" in *"could not be found"*) return 0;; esac; printf '%s' "$out"; return 1; }
EOF
}

sha1() { openssl x509 -in "$W/ca.pem" -noout -fingerprint -sha1 | sed 's/.*=//; s/://g' | tr 'a-f' 'A-F'; }

case "${1:-}" in
setup)
  mkdir -p "$W"
  openssl req -x509 -newkey rsa:2048 -nodes -keyout "$W/ca.key" -out "$W/ca.pem" -days 30 \
    -subj "/C=KR/O=GuraCleaner Spike/CN=$CN" 2>/dev/null
  echo "spike CA SHA-1: $(sha1)"
  {
    echo '#!/bin/sh'
    echo 'set -eu'
    echo "cat > $(q "$PLIST") <<'PL'"
    cat <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>/bin/sleep</string><string>600</string></array>
  <key>RunAtLoad</key><true/>
</dict>
</plist>
PL
    echo 'PL'
    echo "/usr/sbin/chown root:wheel $(q "$PLIST")"
    echo "/bin/chmod 644 $(q "$PLIST")"
    echo "/bin/launchctl bootstrap system $(q "$PLIST")"
    echo "/usr/bin/security add-trusted-cert -d -r trustRoot -k $(q "$SYSKC") $(q "$W/ca.pem")"
    echo 'echo SETUP_OK'
  } > "$W/setup-root.sh"
  run_admin "$W/setup-root.sh"
  ;;
observe)
  echo "== BTM 기록 수 (R4)"
  sfltool dumpbtm 2>&1 | grep -c "$LABEL" || true
  echo "== launchctl print system/$LABEL"
  /bin/launchctl print "system/$LABEL" >/dev/null 2>&1 && echo loaded || echo "not loaded"
  echo "== System 키체인의 spike CA"
  security find-certificate -c "$CN" "$SYSKC" >/dev/null 2>&1 && echo present || echo absent
  echo "== trust-settings-export -d (관리자 영역)"
  rm -f "$W/admin-trust.plist"
  if security trust-settings-export -d "$W/admin-trust.plist"; then
    echo "exit 0"
    grep -c "$(sha1)" "$W/admin-trust.plist" | sed 's/^/spike CA SHA-1 출현 수: /' || true
  else
    echo "exit $?"
  fi
  echo "== trust-settings-export (사용자 영역)"
  rm -f "$W/user-trust.plist"
  if out=$(security trust-settings-export "$W/user-trust.plist" 2>&1); then echo "exit 0"; else echo "exit $? : $out"; fi
  ;;
teardown)
  {
    header
    echo "step 0 bootout $(q "system/$LABEL")"
    echo "step 1 /bin/rm -f -- $(q "$PLIST")"
    echo "step 2 untrust -d $(q "$W/ca.pem")"
    echo "step 3 /usr/bin/security delete-certificate -Z $(q "$(sha1)") $(q "$SYSKC")"
    # 이미 내려간 서비스에 root로 bootout을 한 번 더: 오류 메시지 원문 기록용
    echo "printf 'REBOOTOUT\\t%s\\n' \"\$(/bin/launchctl bootout $(q "system/$LABEL") 2>&1; echo \" exit=\$?\")\""
    echo 'exit 0'
  } > "$W/teardown-root.sh"
  run_admin "$W/teardown-root.sh" > "$W/teardown-out.txt"
  cat "$W/teardown-out.txt"
  echo "== od -c (\\r 확인, R3)"
  od -c "$W/teardown-out.txt" | head -20
  ;;
rebootout)
  echo "== 없는 사용자 영역 서비스에 bootout (메시지 원문)"
  /bin/launchctl bootout "gui/$(id -u)/$LABEL" 2>&1 || echo "exit $?"
  ;;
cancel-test)
  mkdir -p "$W"
  printf '#!/bin/sh\necho hi\n' > "$W/cancel-root.sh"
  set +e
  err=$(run_admin "$W/cancel-root.sh" 2>&1 >/dev/null); status=$?
  set -e
  echo "osascript exit: $status"
  echo "stderr: $err"
  ;;
*)
  echo "사용법: $0 setup | observe | teardown | rebootout | cancel-test" >&2
  exit 2
  ;;
esac
