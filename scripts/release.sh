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

ZIP="build/GuraCleaner-$NEW_VERSION.zip"
DMG="build/GuraCleaner-$NEW_VERSION.dmg"

scripts/build-app.sh
swift scripts/update-key.swift sign "$ZIP"
swift scripts/update-key.swift verify "$ZIP"
gh release create "v$NEW_VERSION" "$DMG" "$ZIP" "$ZIP.sig" \
  --target main --title "구라청소기 $NEW_VERSION" --notes-file "$NOTES"
