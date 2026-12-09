#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "Configuring git commit template..."
git config commit.template .gitmessage

if [[ -f "$ROOT_DIR/scripts/pre-commit" ]]; then
  echo "Installing git pre-commit hook..."
  cp "$ROOT_DIR/scripts/pre-commit" "$ROOT_DIR/.git/hooks/pre-commit"
  chmod +x "$ROOT_DIR/.git/hooks/pre-commit"
fi

echo "Checking required developer tools..."
for tool in swiftformat swiftlint swift; do
  if command -v "$tool" >/dev/null 2>&1; then
    echo "  [ok] $tool"
  else
    echo "  [missing] $tool" >&2
    exit 1
  fi
done

echo "Bootstrap complete."
