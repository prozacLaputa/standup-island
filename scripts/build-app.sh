#!/bin/zsh
set -euo pipefail

PROJECT_ROOT="${0:A:h:h}"
MODULE_CACHE="$PROJECT_ROOT/.build/swiftpm-module-cache"
CLANG_CACHE="$PROJECT_ROOT/.build/clang-module-cache"
APP_PATH="$PROJECT_ROOT/dist/起身岛.app"
CONTENTS_PATH="$APP_PATH/Contents"
MACOS_PATH="$CONTENTS_PATH/MacOS"
RESOURCES_PATH="$CONTENTS_PATH/Resources"

mkdir -p "$MODULE_CACHE" "$CLANG_CACHE"

env \
  CLANG_MODULE_CACHE_PATH="$CLANG_CACHE" \
  SWIFTPM_MODULECACHE_OVERRIDE="$MODULE_CACHE" \
  swift build \
    --package-path "$PROJECT_ROOT" \
    --configuration release \
    --disable-sandbox \
    --product StandUpIsland

rm -rf "$APP_PATH"
mkdir -p "$MACOS_PATH" "$RESOURCES_PATH"
cp "$PROJECT_ROOT/.build/release/StandUpIsland" "$MACOS_PATH/StandUpIsland"
cp "$PROJECT_ROOT/Resources/Info.plist" "$CONTENTS_PATH/Info.plist"
cp "$PROJECT_ROOT/Resources/Mascot.png" "$RESOURCES_PATH/Mascot.png"
cp "$PROJECT_ROOT/Resources/AppIcon.png" "$RESOURCES_PATH/AppIcon.png"

codesign --force --deep --sign - "$APP_PATH"
codesign --verify --deep --strict "$APP_PATH"

echo "$APP_PATH"
