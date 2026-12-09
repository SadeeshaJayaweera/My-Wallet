#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

MODE="lint"
if [[ "${1:-}" == "--fix" ]]; then
  MODE="fix"
fi

if [[ "$MODE" == "fix" ]]; then
  swiftformat .
else
  swiftformat --lint .
fi

if find WalletTrack WalletTrackTests WalletTrackUITests Packages -name '*.swift' 2>/dev/null | grep -q .; then
  swiftlint lint --strict
else
  echo "No Swift source files yet; skipping swiftlint."
fi
