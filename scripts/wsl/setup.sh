#!/usr/bin/env bash
# Sets up the Windows side of a WSL install: the Meslo font and the Windows
# Terminal profile that uses it. Run by scripts/linux/setup.sh inside WSL.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
FONT_FACE="MesloLGL Nerd Font"
PROFILE_NAME="${WSL_DISTRO_NAME:?This script must run inside WSL}"

for tool in powershell.exe wslpath python3; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Windows setup needs $tool, which was not found." >&2
    exit 1
  fi
done

FONT_SCRIPT="$(wslpath -w "$SCRIPT_DIR/install-font.ps1")"

run_powershell() {
  # Windows programs warn when started from a Linux directory.
  (cd /mnt/c 2>/dev/null || cd /; powershell.exe -NoProfile -ExecutionPolicy Bypass "$@" </dev/null)
}

install_font() {
  local base_url="https://github.com/ryanoasis/nerd-fonts/releases/latest/download"

  if run_powershell -File "$FONT_SCRIPT" -CheckOnly; then
    echo "Already installed on Windows: $FONT_FACE"
    return 0
  fi

  echo "Installing on Windows: $FONT_FACE"
  temp_dir="$(mktemp -d)"
  trap 'rm -rf "$temp_dir"' EXIT
  curl -fsSL "$base_url/Meslo.tar.xz" -o "$temp_dir/Meslo.tar.xz" &&
    curl -fsSL "$base_url/SHA-256.txt" -o "$temp_dir/checksums.txt" &&
    (cd "$temp_dir" && grep -E ' \*?Meslo\.tar\.xz$' checksums.txt | sha256sum -c -) &&
    tar -xJf "$temp_dir/Meslo.tar.xz" -C "$temp_dir" --wildcards '*MesloLGLNerdFont-*.ttf' &&
    run_powershell -File "$FONT_SCRIPT" -SourceDir "$(wslpath -w "$temp_dir")"
}

set_terminal_font() {
  local local_app_data settings status=1
  local_app_data="$(run_powershell -Command '[Console]::OutputEncoding = [Text.Encoding]::UTF8; $env:LOCALAPPDATA' | tr -d '\r')"
  local_app_data="$(wslpath -u "$local_app_data")"

  # Store, Preview, and unpackaged installs keep separate settings.
  for settings in \
    "$local_app_data"/Packages/Microsoft.WindowsTerminal*_8wekyb3d8bbwe/LocalState/settings.json \
    "$local_app_data/Microsoft/Windows Terminal/settings.json"; do
    [[ -f "$settings" ]] || continue
    python3 "$SCRIPT_DIR/set-terminal-font.py" "$settings" "$PROFILE_NAME" "$FONT_FACE" || return 1
    status=0
  done
  if [[ $status -ne 0 ]]; then
    echo "Windows Terminal settings not found. Open Windows Terminal once, then run setup again." >&2
  fi
  return "$status"
}

install_font
set_terminal_font
