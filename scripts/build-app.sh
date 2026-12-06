#!/usr/bin/env bash
# 유니버설(arm64 + x86_64) 앱 번들과 zip을 만든다. 어느 위치에서 실행해도 된다.
set -euo pipefail

cd "$(dirname "$0")/.."
source scripts/app.env

APP="build/$APP_NAME.app"
ZIP="build/GuraCleaner-$VERSION.zip"
ARCHS=(--arch arm64 --arch x86_64)

swift build -c release "${ARCHS[@]}" --product "$EXECUTABLE"
BIN_PATH="$(swift build -c release "${ARCHS[@]}" --show-bin-path)"

rm -rf "$APP" "$ZIP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_PATH/$EXECUTABLE" "$APP/Contents/MacOS/$EXECUTABLE"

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
plutil -insert NSHighResolutionCapable -bool true "$PLIST"
plutil -insert NSHumanReadableCopyright -string "구라제거기에 대한 오마주이며 원작자(BLUEnLIVE)와 무관합니다." "$PLIST"
plutil -lint "$PLIST"

codesign --force --sign - --timestamp=none "$APP"
ditto -c -k --keepParent "$APP" "$ZIP"

echo "앱: $APP"
echo "zip: $ZIP"
