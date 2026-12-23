#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
THEMES_DIR="$REPO_DIR/themes"
THEME_NAME="${1:-}"
TARGET="$HOME/.config/oh-my-posh/terminal-settings.omp.json"

if [[ -z "$THEME_NAME" || "$THEME_NAME" == */* ]]; then
  echo "Usage: $0 <theme-name>" >&2
  echo "Available themes:" >&2
  for theme_file in "$THEMES_DIR"/*.omp.json; do
    [[ -f "$theme_file" ]] || continue
    printf '  %s\n' "$(basename "$theme_file" .omp.json)" >&2
  done
  exit 2
fi

SOURCE="$THEMES_DIR/$THEME_NAME.omp.json"
if [[ ! -f "$SOURCE" ]]; then
  echo "Unknown theme: $THEME_NAME" >&2
  echo "Run '$0' without an argument to list available themes." >&2
  exit 2
fi

mkdir -p "$(dirname "$TARGET")"
if [[ -e "$TARGET" && ! -L "$TARGET" ]]; then
  BACKUP="$TARGET.backup.$(date +%Y%m%d%H%M%S)"
  mv "$TARGET" "$BACKUP"
  echo "Backed up existing config: $BACKUP"
fi

ln -sfn "$SOURCE" "$TARGET"
echo "Selected Oh My Posh theme: $THEME_NAME"
echo "Linked: $TARGET -> $SOURCE"
