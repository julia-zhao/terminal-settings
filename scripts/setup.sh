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

# Link the setup skill for each coding agent that is present.
link_skill() {
  local agent_dir="$1"
  local source_dir="$REPO_DIR/skills/setup"
  local target="$agent_dir/skills/terminal-settings-setup"

  [[ -d "$agent_dir" ]] || return 0
  if [[ -L "$target" && "$(readlink "$target")" == "$source_dir" ]]; then
    echo "Already linked: $target"
  elif [[ -e "$target" && ! -L "$target" ]]; then
    echo "Setup skill destination is not a link; leaving it untouched: $target" >&2
  else
    mkdir -p "$agent_dir/skills"
    ln -sfn "$source_dir" "$target"
    echo "Linked: $target -> $source_dir"
  fi
}

link_skill "$HOME/.claude"
link_skill "$HOME/.codex"

# The hook needs Oh My Posh, so enable it only after the platform installer succeeds.
git -C "$REPO_DIR" config --local core.hooksPath .githooks
echo "Enabled repository Git hooks: $REPO_DIR/.githooks"
