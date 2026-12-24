#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/../.." && pwd -P)"
source "$REPO_DIR/scripts/lib/common.sh"

if [[ "$(uname -s)" != "Linux" ]] || ! command -v apt-get >/dev/null 2>&1; then
  echo "This installer supports Ubuntu and other apt-based Linux systems only." >&2
  exit 1
fi

SUDO=()
if [[ "$(id -u)" -ne 0 ]]; then
  SUDO=(sudo)
fi

LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN"
export PATH="$LOCAL_BIN:$PATH"

install_packages() {
  local package
  local available=()

  "${SUDO[@]}" apt-get update
  "${SUDO[@]}" apt-get install -y zsh git curl ca-certificates xz-utils

  # Optional tools: .zshrc skips the ones that are missing.
  # The Fuck is left out because Ubuntu 24.04's package crashes on Python 3.12.
  for package in lsd bat colordiff htop fzf zoxide tealdeer; do
    if apt-cache show "$package" >/dev/null 2>&1; then
      available+=("$package")
    else
      echo "Not available from apt on this release; skipping: $package"
    fi
  done
  if [[ ${#available[@]} -gt 0 ]]; then
    "${SUDO[@]}" apt-get install -y "${available[@]}"
  fi

  # Ubuntu installs bat as batcat.
  if ! command -v bat >/dev/null 2>&1 && command -v batcat >/dev/null 2>&1; then
    ln -s "$(command -v batcat)" "$LOCAL_BIN/bat"
    echo "Linked: $LOCAL_BIN/bat -> $(command -v batcat)"
  fi
}

install_oh_my_posh() {
  local arch asset base_url temp_dir

  if command -v oh-my-posh >/dev/null 2>&1; then
    echo "Already installed: oh-my-posh ($(command -v oh-my-posh))"
    return 0
  fi

  case "$(uname -m)" in
    x86_64) arch=amd64 ;;
    aarch64 | arm64) arch=arm64 ;;
    *)
      echo "No Oh My Posh download configured for $(uname -m)." >&2
      return 1
      ;;
  esac

  asset="posh-linux-$arch"
  base_url="https://github.com/JanDeDobbeleer/oh-my-posh/releases/latest/download"
  temp_dir="$(mktemp -d)"

  echo "Installing: oh-my-posh"
  curl -fsSL "$base_url/$asset" -o "$temp_dir/$asset"
  curl -fsSL "$base_url/checksums.txt" -o "$temp_dir/checksums.txt"
  (cd "$temp_dir" && grep -E " \*?${asset}\$" checksums.txt | sha256sum -c -)
  install -m 755 "$temp_dir/$asset" "$LOCAL_BIN/oh-my-posh"
  rm -rf "$temp_dir"
}

set_login_shell() {
  local user zsh_path
  user="$(id -un)"
  zsh_path="$(command -v zsh)"

  if [[ "$(getent passwd "$user" | cut -d: -f7)" == "$zsh_path" ]]; then
    echo "Already the login shell: $zsh_path"
  else
    "${SUDO[@]}" chsh -s "$zsh_path" "$user"
    echo "Login shell changed to: $zsh_path"
  fi
}

print_font_steps() {
  cat <<'MSG'
To install the font by hand:
  1. Download Meslo.zip from https://github.com/ryanoasis/nerd-fonts/releases/latest
  2. Extract it, select the MesloLGLNerdFont-*.ttf files, right-click, and choose
     Install for all users.
MSG
}

# Fonts for Windows Terminal live on Windows, so install them through PowerShell.
install_windows_font() {
  local powershell script source_dir=""
  local temp_dir="$1"
  local base_url="https://github.com/ryanoasis/nerd-fonts/releases/latest/download"

  powershell="$(command -v powershell.exe || true)"
  if [[ -z "$powershell" ]]; then
    powershell=/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
  fi
  [[ -x "$powershell" ]] || return 1
  script="$(wslpath -w "$SCRIPT_DIR/install-windows-font.ps1")" || return 1

  run_font_script() {
    "$powershell" -NoProfile -ExecutionPolicy Bypass -File "$script" "$@" </dev/null
  }

  if ! run_font_script -CheckOnly >/dev/null 2>&1; then
    echo "Downloading: Meslo Nerd Font"
    curl -fsSL "$base_url/Meslo.tar.xz" -o "$temp_dir/Meslo.tar.xz" || return 1
    curl -fsSL "$base_url/SHA-256.txt" -o "$temp_dir/SHA-256.txt" || return 1
    (cd "$temp_dir" && grep -E ' \*?Meslo\.tar\.xz$' SHA-256.txt | sha256sum -c -) || return 1
    tar -xJf "$temp_dir/Meslo.tar.xz" -C "$temp_dir" \
      MesloLGLNerdFont-{Regular,Bold,Italic,BoldItalic}.ttf || return 1
    source_dir="$(wslpath -w "$temp_dir")" || return 1
  fi

  run_font_script -SourceDir "$source_dir" -ProfileId "${WT_PROFILE_ID:-}"
}

install_packages
install_oh_my_zsh
install_omz_plugin zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions.git
install_oh_my_posh

link_config "$REPO_DIR/.zshrc" "$HOME/.zshrc"
theme_target="$HOME/.config/oh-my-posh/terminal-settings.omp.json"
if [[ -L "$theme_target" && -e "$theme_target" ]]; then
  echo "Keeping selected Oh My Posh theme: $(basename "$(readlink "$theme_target")" .omp.json)"
else
  "$REPO_DIR/scripts/set-theme.sh" amro
fi

set_login_shell

if [[ -n "${WSL_DISTRO_NAME:-}" ]]; then
  font_dir="$(mktemp -d)"
  if ! install_windows_font "$font_dir"; then
    echo "Could not install the Meslo font on Windows from here." >&2
    print_font_steps
  fi
  rm -rf "$font_dir"
fi

echo
echo "Dependencies installed, ~/.zshrc linked, and Zsh set as your login shell."
if [[ -n "${WSL_DISTRO_NAME:-}" ]]; then
  echo "Close every Windows Terminal window and open it again. If the icons look wrong, set"
  echo "Settings > your Ubuntu profile > Appearance > Font face to \"MesloLGL Nerd Font\"."
else
  echo "Open a new terminal to start using it."
fi
