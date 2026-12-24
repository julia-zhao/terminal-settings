#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd -P)"
CONFIG="$REPO_DIR/themes/amro.omp.json"
DATA="$REPO_DIR/assets/amro-preview.data.json"
OUTPUT="$REPO_DIR/assets/amro-preview.svg"

# The preview shows a clock, so render in a fixed time zone on every machine.
export TZ=America/New_York

if ! command -v oh-my-posh >/dev/null 2>&1; then
  echo "oh-my-posh is required to render the Amro preview." >&2
  exit 1
fi

if [[ "${1:-}" == "--check" ]]; then
  temp_base="$(mktemp "${TMPDIR:-/tmp}/amro-preview.XXXXXX")"
  temp_output="${temp_base}.svg"
  mv "$temp_base" "$temp_output"
  trap 'rm -f "$temp_output"' EXIT

  oh-my-posh config export image \
    --config "$CONFIG" \
    --data "$DATA" \
    --data-only \
    --output "$temp_output" \
    --terminal-width 120 \
    --background-color '#1F2229'

  if ! cmp -s "$temp_output" "$OUTPUT"; then
    echo "Amro preview is out of date. Run ./scripts/update-theme-preview.sh and commit the updated SVG." >&2
    exit 1
  fi

  if git -C "$REPO_DIR" ls-files --error-unmatch -- "assets/amro-preview.svg" >/dev/null 2>&1; then
    temp_index="${temp_output}.index"
    trap 'rm -f "$temp_output" "$temp_index"' EXIT
    git -C "$REPO_DIR" show ":assets/amro-preview.svg" > "$temp_index"
    if ! cmp -s "$temp_output" "$temp_index"; then
      echo "The staged Amro preview is missing or out of date. Run ./scripts/update-theme-preview.sh, then git add assets/amro-preview.svg." >&2
      exit 1
    fi
  fi
  echo "Amro preview is up to date."
  exit 0
fi

if [[ $# -gt 0 ]]; then
  echo "Usage: $0 [--check]" >&2
  exit 2
fi

oh-my-posh config export image \
  --config "$CONFIG" \
  --data "$DATA" \
  --data-only \
  --output "$OUTPUT" \
  --terminal-width 120 \
  --background-color '#1F2229'
echo "Updated $OUTPUT"
