#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

HAS_FULL_XCODE=false
if xcodebuild -version >/dev/null 2>&1; then
  HAS_FULL_XCODE=true
fi

if [[ "$HAS_FULL_XCODE" == "false" ]] && [[ -d "/Library/Developer/CommandLineTools" ]]; then
  export DEVELOPER_DIR="/Library/Developer/CommandLineTools"
fi

for PACKAGE_NAME in WalletCore WalletParser WalletIntelligence WalletForecasting WalletAI; do
  if [[ -d "$ROOT_DIR/Packages/$PACKAGE_NAME" ]]; then
    echo "Running $PACKAGE_NAME Swift package tests..."
    if [[ "$HAS_FULL_XCODE" == "true" ]]; then
      swift test --package-path "$ROOT_DIR/Packages/$PACKAGE_NAME"
    else
      CLT_FRAMEWORKS="/Library/Developer/CommandLineTools/Library/Developer/Frameworks"
      TMPDIR="${TMPDIR:-/tmp}" \
      CLANG_MODULE_CACHE_PATH="${CLANG_MODULE_CACHE_PATH:-/tmp/clang-module-cache}" \
      swift test \
        --package-path "$ROOT_DIR/Packages/$PACKAGE_NAME" \
        --disable-sandbox \
        --enable-swift-testing \
        --disable-xctest \
        -Xswiftc -F -Xswiftc "$CLT_FRAMEWORKS" \
        -Xlinker -F -Xlinker "$CLT_FRAMEWORKS" \
        -Xlinker -rpath -Xlinker "$CLT_FRAMEWORKS"
    fi
  fi
done

if [[ -d "$ROOT_DIR/WalletTrack.xcodeproj" ]] && [[ "$HAS_FULL_XCODE" == "true" ]]; then
  DESTINATION="${IOS_DESTINATION:-platform=iOS Simulator,name=iPhone 16}"
  echo "Running WalletTrack Xcode tests ($DESTINATION)..."
  xcodebuild test \
    -project "$ROOT_DIR/WalletTrack.xcodeproj" \
    -scheme WalletTrack \
    -destination "$DESTINATION"
else
  echo "Full Xcode not detected; skipping iOS xcodebuild test target."
fi
