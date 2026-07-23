#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="Auto Hide Others"
EXECUTABLE_NAME="AutoHideOthers"
BUILD_DIR="$ROOT/.build"
DIST_DIR="$ROOT/dist"
STAGED_APP="$BUILD_DIR/$APP_NAME.app"
FINAL_APP="$DIST_DIR/$APP_NAME.app"
ARCH="$(uname -m)"
SDK="$(xcrun --sdk macosx --show-sdk-path)"

rm -rf "$STAGED_APP"
mkdir -p "$STAGED_APP/Contents/MacOS" "$STAGED_APP/Contents/Resources" "$DIST_DIR"

xcrun swiftc \
    -swift-version 6 \
    -parse-as-library \
    -O \
    -target "$ARCH-apple-macosx13.0" \
    -sdk "$SDK" \
    -framework AppKit \
    "$ROOT/Sources/AutoHideOthers/main.swift" \
    -o "$STAGED_APP/Contents/MacOS/$EXECUTABLE_NAME"

cp "$ROOT/Resources/Info.plist" "$STAGED_APP/Contents/Info.plist"
plutil -lint "$STAGED_APP/Contents/Info.plist" >/dev/null
codesign --force --sign - --timestamp=none "$STAGED_APP" >/dev/null

rm -rf "$FINAL_APP"
mv "$STAGED_APP" "$FINAL_APP"

echo "Built: $FINAL_APP"
