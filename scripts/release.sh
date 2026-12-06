#!/usr/bin/env bash
# 정식 릴리스: 빌드 → zip 서명 → 서명 확인 → GitHub 릴리스(dmg, zip, zip.sig).
# 사용법: scripts/release.sh <버전> <노트 파일>
set -euo pipefail

fail() {
  echo "오류: $*" >&2
  exit 1
}

if [[ $# -ne 2 ]]; then
  echo "사용법: scripts/release.sh <버전> <노트 파일>" >&2
  exit 2
fi
NEW_VERSION="$1"
[[ -f "$2" ]] || fail "노트 파일이 없습니다: $2"
# 저장소 루트로 옮기기 전에 노트 파일 경로를 절대 경로로 바꾼다.
NOTES="$(cd "$(dirname "$2")" && pwd -P)/$(basename "$2")"

cd "$(dirname "$0")/.."
source scripts/app.env

[[ "$VERSION" == "$NEW_VERSION" ]] || fail "scripts/app.env의 VERSION($VERSION)이 인자($NEW_VERSION)와 다릅니다"
[[ "$(git rev-parse --abbrev-ref HEAD)" == "main" ]] || fail "main 브랜치에서만 릴리스합니다"
[[ -z "$(git status --porcelain)" ]] || fail "작업 트리가 깨끗하지 않습니다"
if git rev-parse -q --verify "refs/tags/v$NEW_VERSION" >/dev/null; then
  fail "태그 v$NEW_VERSION이 이미 있습니다"
fi
[[ -z "${UPDATE_REPO_OVERRIDE:-}" ]] || fail "UPDATE_REPO_OVERRIDE가 설정되어 있습니다. 정식 릴리스는 기본 저장소로만 만듭니다"

# 태그가 빌드한 커밋을 가리키도록 GitHub 쪽 상태도 확인한다.
ORIGIN_URL="$(git remote get-url origin)" || fail "origin 원격을 찾지 못했습니다"
case "$ORIGIN_URL" in
  "https://github.com/$UPDATE_REPO" | "https://github.com/$UPDATE_REPO.git" | \
    "git@github.com:$UPDATE_REPO" | "git@github.com:$UPDATE_REPO.git" | \
    "ssh://git@github.com/$UPDATE_REPO" | "ssh://git@github.com/$UPDATE_REPO.git") ;;
  *) fail "origin($ORIGIN_URL)이 업데이트 저장소($UPDATE_REPO)가 아닙니다" ;;
esac
git fetch origin main --tags || fail "GitHub에서 main과 태그를 가져오지 못했습니다"
HEAD_COMMIT="$(git rev-parse HEAD)"
[[ "$HEAD_COMMIT" == "$(git rev-parse origin/main)" ]] ||
  fail "로컬 main과 GitHub의 main이 다릅니다. 밀어 올리거나 받아 온 뒤 다시 실행하세요"
# --exit-code: 있으면 0, 없으면 2. 그 밖의 값(연결 실패 등)도 멈춘다.
rc=0
git ls-remote --exit-code --tags origin "refs/tags/v$NEW_VERSION" >/dev/null || rc=$?
if ((rc == 0)); then
  fail "GitHub에 태그 v$NEW_VERSION이 이미 있습니다"
elif ((rc != 2)); then
  fail "GitHub의 태그를 확인하지 못했습니다(종료 코드 $rc)"
fi

# 설치된 앱이 믿는 공개 키(코드 상수)와 서명할 키체인의 키가 같아야 한다.
APP_KEY="$(sed -n 's/^[[:space:]]*public static let publicKey = "\([^"]*\)"[[:space:]]*$/\1/p' \
  Sources/GuraCleanerCore/Update/UpdateSignature.swift)"
[[ -n "$APP_KEY" ]] || fail "앱의 공개 키(UpdateKeys.publicKey)가 비어 있습니다. 실제 공개 키를 넣은 뒤 릴리스하세요"
KEYCHAIN_KEY="$(swift scripts/update-key.swift public-key)" || fail "키체인에서 공개 키를 읽지 못했습니다"
[[ "$APP_KEY" == "$KEYCHAIN_KEY" ]] ||
  fail "앱의 공개 키(UpdateKeys.publicKey)와 키체인 서명 키의 공개 키가 다릅니다"

ZIP="build/GuraCleaner-$NEW_VERSION.zip"
DMG="build/GuraCleaner-$NEW_VERSION.dmg"

scripts/build-app.sh
swift scripts/update-key.swift sign "$ZIP"
swift scripts/update-key.swift verify "$ZIP"
gh release create "v$NEW_VERSION" "$DMG" "$ZIP" "$ZIP.sig" \
  --repo "$UPDATE_REPO" --target "$HEAD_COMMIT" --title "구라청소기 $NEW_VERSION" --notes-file "$NOTES"
