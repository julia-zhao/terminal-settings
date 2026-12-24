#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"

PLATFORM="$(uname -s)"

case "$PLATFORM" in
  Darwin)
    "$SCRIPT_DIR/macos/setup.sh" "$@"
    ;;
  Linux)
    "$SCRIPT_DIR/linux/setup.sh" "$@"
    ;;
  MINGW*|MSYS*|CYGWIN*)
    echo "Native Windows setup is not available. Run this script inside WSL (Ubuntu) instead." >&2
    exit 1
    ;;
  *)
    echo "Unsupported operating system: $PLATFORM" >&2
    exit 1
    ;;
esac

# The hook needs Oh My Posh, so enable it only after the platform installer succeeds.
git -C "$REPO_DIR" config --local core.hooksPath .githooks
echo "Enabled repository Git hooks: $REPO_DIR/.githooks"
