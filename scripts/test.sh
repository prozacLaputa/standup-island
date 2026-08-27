#!/bin/zsh
set -euo pipefail

PROJECT_ROOT="${0:A:h:h}"
MODULE_CACHE="$PROJECT_ROOT/.build/swiftpm-module-cache"
CLANG_CACHE="$PROJECT_ROOT/.build/clang-module-cache"

mkdir -p "$MODULE_CACHE" "$CLANG_CACHE"

env \
  CLANG_MODULE_CACHE_PATH="$CLANG_CACHE" \
  SWIFTPM_MODULECACHE_OVERRIDE="$MODULE_CACHE" \
  swift test --package-path "$PROJECT_ROOT" --disable-sandbox
