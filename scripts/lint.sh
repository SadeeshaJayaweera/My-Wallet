#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ -z "${DEVELOPER_DIR:-}" ]] && [[ -d "/Library/Developer/CommandLineTools" ]]; then
  if ! xcodebuild -version >/dev/null 2>&1; then
    export DEVELOPER_DIR="/Library/Developer/CommandLineTools"
  fi
fi

if [[ "${DEVELOPER_DIR:-}" == "/Library/Developer/CommandLineTools" ]] && [[ -d "/Library/Developer/CommandLineTools/usr/lib" ]]; then
  export DYLD_FRAMEWORK_PATH="/Library/Developer/CommandLineTools/usr/lib${DYLD_FRAMEWORK_PATH:+:$DYLD_FRAMEWORK_PATH}"
fi

MODE="lint"
if [[ "${1:-}" == "--fix" ]]; then
  MODE="fix"
fi

if [[ "$MODE" == "fix" ]]; then
  swiftformat .
else
  swiftformat --lint .
fi

SWIFT_DIRS=()
for dir in WalletTrack WalletTrackTests WalletTrackUITests Packages; do
  if [[ -d "$dir" ]]; then
    SWIFT_DIRS+=("$dir")
  fi
done

if [[ ${#SWIFT_DIRS[@]} -gt 0 ]] && find "${SWIFT_DIRS[@]}" -name '*.swift' | grep -q .; then
  swiftlint lint --strict
else
  echo "No Swift source files yet; skipping swiftlint."
fi
