#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ -z "${DEVELOPER_DIR:-}" ]] && [[ -d "/Library/Developer/CommandLineTools" ]]; then
  if ! xcode-select -p >/dev/null 2>&1; then
    export DEVELOPER_DIR="/Library/Developer/CommandLineTools"
  fi
fi

if [[ -d "$ROOT_DIR/Packages/WalletCore" ]]; then
  echo "Running WalletCore Swift package tests..."
  swift test --package-path "$ROOT_DIR/Packages/WalletCore"
fi

if [[ -d "$ROOT_DIR/WalletTrack.xcodeproj" ]] && xcodebuild -version >/dev/null 2>&1; then
  DESTINATION="${IOS_DESTINATION:-platform=iOS Simulator,name=iPhone 16}"
  echo "Running WalletTrack Xcode tests ($DESTINATION)..."
  xcodebuild test \
    -project "$ROOT_DIR/WalletTrack.xcodeproj" \
    -scheme WalletTrack \
    -destination "$DESTINATION"
else
  echo "Full Xcode not detected; skipping iOS xcodebuild test target."
fi
