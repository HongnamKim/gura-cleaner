#!/bin/sh
# 메인 맥에서 가상 맥을 다루는 도우미. known_hosts에 기록을 남기지 않는다.
# 사용법: vm.sh ssh <vm> <명령...> | vm.sh snap <vm> <이름> <메인 맥 저장 폴더>
set -eu
here=$(cd "$(dirname "$0")" && pwd)
askpass="$here/askpass.sh"
[ -x "$askpass" ] || { printf '#!/bin/sh\necho admin\n' > "$askpass"; chmod 700 "$askpass"; }
vmssh() {
  vm="$1"; shift
  ip=$(tart ip "$vm")
  SSH_ASKPASS="$askpass" SSH_ASKPASS_REQUIRE=force \
    ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -o LogLevel=ERROR \
        -o PreferredAuthentications=password,keyboard-interactive -o PubkeyAuthentication=no \
        "admin@$ip" "$@"
}
cmd="$1"; shift
case "$cmd" in
  ssh) vmssh "$@" ;;
  snap)
    vm="$1"; name="$2"; dest="$3"
    vmssh "$vm" "sudo sh -s -- '$name'" < "$here/guest-snapshot.sh"
    mkdir -p "$dest"
    vmssh "$vm" "sudo tar -C /private/var/tmp/gura-snap -czf - '$name'" | tar -C "$dest" -xzf -
    ls "$dest/$name" ;;
  *) echo "알 수 없는 명령: $cmd" >&2; exit 2 ;;
esac
