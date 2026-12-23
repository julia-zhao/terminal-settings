#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"

git -C "$REPO_DIR" config --local core.hooksPath .githooks
echo "Enabled repository Git hooks: $REPO_DIR/.githooks"

PLATFORM="$(uname -s)"

case "$PLATFORM" in
  Darwin)
    exec "$SCRIPT_DIR/macos/setup.sh" "$@"
    ;;
  Linux)
    echo "Linux setup is not available yet. No Linux-specific installer has been added." >&2
    exit 1
    ;;
  MINGW*|MSYS*|CYGWIN*)
    echo "Windows setup is not available yet. No Windows-specific installer has been added." >&2
    exit 1
    ;;
  *)
    echo "Unsupported operating system: $PLATFORM" >&2
    exit 1
    ;;
esac
