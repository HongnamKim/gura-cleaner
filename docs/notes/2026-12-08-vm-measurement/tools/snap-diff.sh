#!/bin/sh
# 메인 맥에서 실행. 가상 맥 기록 두 개를 비교해 요약한다.
# 사용법: snap-diff.sh <이전 기록 폴더> <이후 기록 폴더>
set -u
a="$1"; b="$2"
section() { printf '\n## %s\n' "$1"; }
setdiff() { # 파일 두 개의 줄 집합 차이: + 추가, - 삭제
  LC_ALL=C comm -13 "$1" "$2" | sed 's/^/+ /'
  LC_ALL=C comm -23 "$1" "$2" | sed 's/^/- /'
}
certs() { # SHA-1 목록
  awk '/^SHA-1 hash:/{print $3}' "$1" | LC_ALL=C sort -u
}
gui_labels() {
  awk '/^\tservices = \{/{f=1;next} f&&/^\t\}/{f=0} f{print $NF}' "$1" | LC_ALL=C sort -u
}
tmp=$(mktemp -d)
section "파일 추가/삭제 (경로)"
setdiff "$a/files.txt" "$b/files.txt"
section "이전 기록 이후 생기거나 바뀐 파일 (ctime)"
[ -f "$b/changed-stat.txt" ] && cat "$b/changed-stat.txt"
section "launchd system 레이블"
setdiff "$a/launchd-system.txt" "$b/launchd-system.txt"
section "launchd gui 레이블"
gui_labels "$a/launchd-gui-raw.txt" > "$tmp/ga"; gui_labels "$b/launchd-gui-raw.txt" > "$tmp/gb"
setdiff "$tmp/ga" "$tmp/gb"
section "pkg 영수증"
setdiff "$a/pkgutil.txt" "$b/pkgutil.txt"
for kc in system login; do
  section "인증서 ($kc 키체인, SHA-1)"
  certs "$a/certs-$kc.txt" > "$tmp/ca"; certs "$b/certs-$kc.txt" > "$tmp/cb"
  setdiff "$tmp/ca" "$tmp/cb"
done
for d in admin user; do
  section "신뢰 설정 ($d)"
  for x in a b; do eval dir=\$$x; f="$dir/trust-$d.plist"; if [ -f "$f" ]; then plutil -p "$f" > "$tmp/t$x" 2>&1; else cat "$dir/trust-$d.log" > "$tmp/t$x"; fi; done
  diff "$tmp/ta" "$tmp/tb"
done
for f in proxy.txt firewall.txt sysext.txt kexts-loaded.txt listen.txt profiles.txt hosts.txt system.txt; do
  section "$f"
  diff "$a/$f" "$b/$f"
done
section "백그라운드 항목 (sfltool, 줄 단위 차이)"
diff "$a/btm.txt" "$b/btm.txt" | grep -E '^[<>]' | grep -E 'Identifier|URL|Executable|Developer|Team|Type|Disposition|Name' 
section "프로세스 (명령 경로, 새로 생긴 것)"
awk 'NR>1{print $4}' "$a/ps.txt" | LC_ALL=C sort -u > "$tmp/pa"; awk 'NR>1{print $4}' "$b/ps.txt" | LC_ALL=C sort -u > "$tmp/pb"
LC_ALL=C comm -13 "$tmp/pa" "$tmp/pb" | sed 's/^/+ /'
rm -rf "$tmp"
