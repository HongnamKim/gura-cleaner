#!/usr/bin/env bash
# Apple 실리콘(arm64) 앱 번들과 zip, DMG를 만든다. 인텔 맥은 지원하지 않는다(2026-12-08 결정). 어느 위치에서 실행해도 된다.
# 앱과 DMG는 Developer ID로 서명하고 공증한다(2026-12-13). 인증서와 공증 자격은 docs/notes/apple-signing.md.
set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/app.env
# 시험 빌드만 다른 저장소를 가리킨다. 빌드할 때만 바뀌고, 앱에는 실행 중에 바꾸는 장치가 없다.
UPDATE_REPO="${UPDATE_REPO_OVERRIDE:-$UPDATE_REPO}"

ROOT="$(pwd -P)"
APP="build/$APP_NAME.app"
ZIP="build/GuraCleaner-$VERSION.zip"
DMG="build/GuraCleaner-$VERSION.dmg"
ICONSET="build/AppIcon.iconset"
DMG_STAGE="build/dmg-stage"
DMG_RW="build/dmg-rw.dmg"
NOTARY_ZIP="build/notary-upload.zip"
ARCHS=(--arch arm64)

# 이 스크립트가 붙인 쓰기용 이미지만 떼어 낸다(이전 실행이 남긴 것 포함). 다른 이미지는 건드리지 않는다.
detach_rw() {
  local dev
  while read -r dev; do
    hdiutil detach "$dev" -quiet || hdiutil detach "$dev" -force -quiet
  done < <(hdiutil info | awk -v img="$ROOT/$DMG_RW" '
    /^=+$/ { hit = 0; next }
    /^image-path[ \t]*:/ { path = $0; sub(/^image-path[ \t]*:[ \t]*/, "", path); hit = (path == img); next }
    hit && /^\/dev\/disk[0-9]+[ \t]/ { print $1; hit = 0 }')
}

# 공증에 내고 결과를 기다린다. 통과하지 못하면(거절, 네트워크, 시간 초과) 공증 기록을 보여 주고 멈춘다.
notarize() {
  local out status id
  out="$(xcrun notarytool submit "$1" --keychain-profile "$NOTARY_PROFILE" --wait --timeout 30m --output-format json)" || true
  status="$(plutil -extract status raw -o - - <<<"$out" 2>/dev/null)" || status=""
  if [[ "$status" == "Accepted" ]]; then
    return
  fi
  echo "오류: 공증을 통과하지 못했습니다(${status:-응답 없음}): $1" >&2
  id="$(plutil -extract id raw -o - - <<<"$out" 2>/dev/null)" || id=""
  if [[ -n "$id" ]]; then
    xcrun notarytool log "$id" --keychain-profile "$NOTARY_PROFILE" >&2 || true
  else
    printf '%s\n' "$out" >&2
  fi
  exit 1
}

detach_rw
trap 'detach_rw || true' EXIT

# Finder는 볼륨을 이름으로 가리키므로 같은 이름의 볼륨이 이미 있으면 창 설정이 엉뚱한 곳에 갈 수 있다.
if [[ -e "/Volumes/$APP_NAME" ]]; then
  echo "오류: '$APP_NAME' 볼륨이 이미 연결되어 있습니다. Finder에서 꺼낸 뒤 다시 실행하세요." >&2
  exit 1
fi

# 서명 인증서가 없으면 빌드 전에 멈춘다. ad-hoc 서명으로 넘어가지 않는다.
IDENTITIES="$(security find-identity -v -p codesigning)"
if ! grep -qF "\"$SIGN_IDENTITY\"" <<<"$IDENTITIES"; then
  echo "오류: 서명 인증서($SIGN_IDENTITY)가 키체인에 없습니다. docs/notes/apple-signing.md를 보세요." >&2
  exit 1
fi

swift build -c release "${ARCHS[@]}" --product "$EXECUTABLE"
BIN_PATH="$(swift build -c release "${ARCHS[@]}" --show-bin-path)"

rm -rf "$APP" "$ZIP" "$DMG" "$ICONSET" "$DMG_STAGE" "$DMG_RW" "$NOTARY_ZIP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_PATH/$EXECUTABLE" "$APP/Contents/MacOS/$EXECUTABLE"

# 아이콘: assets/AppIcon.png 하나에서 .icns를 만든다.
mkdir -p "$ICONSET"
for size in 16 32 128 256 512; do
  sips -z "$size" "$size" assets/AppIcon.png --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
  sips -z "$((size * 2))" "$((size * 2))" assets/AppIcon.png --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf "$ICONSET"

PLIST="$APP/Contents/Info.plist"
plutil -create xml1 "$PLIST"
plutil -insert CFBundleName -string "$APP_NAME" "$PLIST"
plutil -insert CFBundleDisplayName -string "$APP_NAME" "$PLIST"
plutil -insert CFBundleExecutable -string "$EXECUTABLE" "$PLIST"
plutil -insert CFBundleIdentifier -string "$BUNDLE_ID" "$PLIST"
plutil -insert CFBundleShortVersionString -string "$VERSION" "$PLIST"
plutil -insert CFBundleVersion -string "$VERSION" "$PLIST"
plutil -insert LSMinimumSystemVersion -string "$MIN_MACOS" "$PLIST"
plutil -insert CFBundlePackageType -string "APPL" "$PLIST"
plutil -insert CFBundleIconFile -string "AppIcon" "$PLIST"
plutil -insert NSHighResolutionCapable -bool true "$PLIST"
plutil -insert NSHumanReadableCopyright -string "구라제거기에 대한 오마주이며 원작자(BLUEnLIVE)와 무관합니다." "$PLIST"
plutil -insert GuraUpdateRepository -string "$UPDATE_REPO" "$PLIST"
plutil -lint "$PLIST"

codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP"
ditto -c -k --keepParent "$APP" "$NOTARY_ZIP"
notarize "$NOTARY_ZIP"
xcrun stapler staple "$APP"
rm -f "$NOTARY_ZIP"
ditto -c -k --keepParent "$APP" "$ZIP"

# DMG: 앱과 응용 프로그램 폴더 링크를 배경 그림 위에 놓은 끌어다 놓기 창.
mkdir -p "$DMG_STAGE/.background"
ditto "$APP" "$DMG_STAGE/$APP_NAME.app"
ln -s /Applications "$DMG_STAGE/Applications"
tiffutil -cathidpicheck scripts/dmg/background.png scripts/dmg/background@2x.png -out "$DMG_STAGE/.background/background.tiff"
hdiutil create -srcfolder "$DMG_STAGE" -volname "$APP_NAME" -fs HFS+ -format UDRW "$DMG_RW"

ATTACH_OUT="$(hdiutil attach -readwrite -noverify -noautoopen "$DMG_RW")"
MOUNT="$(printf '%s\n' "$ATTACH_OUT" | awk -F'\t' '$NF ~ /^\// { print $NF; exit }')"
if [[ -z "$MOUNT" ]]; then
  echo "오류: DMG를 연결한 위치를 찾지 못했습니다." >&2
  exit 1
fi
# hdiutil create가 만든 .DS_Store를 지워 두고, 아래에서 Finder가 새로 쓴 것만 확인한다.
rm -f "$MOUNT/.DS_Store"

# 값은 인자로만 넘기고 스크립트 글자에 끼워 넣지 않는다. 처음 실행하면 macOS가 Finder 제어 권한을 묻는다.
rc=0
/usr/bin/timeout 120 osascript - "$MOUNT" "$APP_NAME.app" <<'APPLESCRIPT' || rc=$?
on run argv
	set mountPoint to item 1 of argv
	set volumeRef to (POSIX file mountPoint) as alias
	set appRef to (POSIX file (mountPoint & "/" & (item 2 of argv))) as alias
	set backgroundRef to (POSIX file (mountPoint & "/.background/background.tiff")) as alias
	tell application "Finder"
		open volumeRef
		set theWindow to container window of volumeRef
		set current view of theWindow to icon view
		set toolbar visible of theWindow to false
		set statusbar visible of theWindow to false
		set bounds of theWindow to {200, 120, 840, 520}
		set viewOptions to icon view options of theWindow
		set arrangement of viewOptions to not arranged
		set icon size of viewOptions to 128
		set background picture of viewOptions to backgroundRef
		set position of appRef to {160, 190}
		set position of item "Applications" of volumeRef to {480, 190}
		update volumeRef without registering applications
		delay 1
		close theWindow
	end tell
end run
APPLESCRIPT
if ((rc != 0)); then
  if ((rc == 124)); then
    echo "오류: Finder로 DMG 창을 설정하는 데 120초가 넘게 걸려 멈췄습니다." >&2
  else
    echo "오류: Finder로 DMG 창을 설정하지 못했습니다(종료 코드 $rc)." >&2
  fi
  echo "처음 실행하면 macOS가 'Finder를 제어하려고 합니다' 권한을 묻습니다. 허용한 뒤 다시 실행하세요." >&2
  echo "오류 -1743은 이 권한이 없다는 뜻입니다. 시스템 설정 → 개인정보 보호 및 보안 → 자동화에서 Finder를 켜 주세요." >&2
  exit 1
fi

# Finder가 창 설정(.DS_Store)을 디스크에 쓸 때까지 기다린다.
for _ in {1..20}; do
  [[ -f "$MOUNT/.DS_Store" ]] && break
  sleep 0.5
done
if [[ ! -f "$MOUNT/.DS_Store" ]]; then
  echo "오류: Finder가 DMG 창 설정을 저장하지 않았습니다." >&2
  exit 1
fi

sync
detach_rw
hdiutil convert "$DMG_RW" -format UDZO -o "$DMG"
rm -rf "$DMG_STAGE" "$DMG_RW"

codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DMG"
notarize "$DMG"
xcrun stapler staple "$DMG"

echo "앱: $APP"
echo "zip: $ZIP"
echo "DMG: $DMG"
