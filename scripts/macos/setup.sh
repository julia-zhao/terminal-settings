#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/../.." && pwd -P)"
source "$REPO_DIR/scripts/lib/common.sh"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This installer currently supports macOS with Homebrew only." >&2
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is required. Install it from https://brew.sh, then run this script again." >&2
  exit 1
fi

if ! command -v git >/dev/null 2>&1; then
  echo "Git is required to install Oh My Zsh." >&2
  exit 1
fi

install_formula() {
  local formula="$1"
  if brew list --formula "$formula" >/dev/null 2>&1; then
    echo "Already installed: $formula"
  else
    echo "Installing: $formula"
    brew install "$formula"
  fi
}

install_cask() {
  local cask="$1"
  if brew list --cask "$cask" >/dev/null 2>&1; then
    echo "Already installed: $cask"
  else
    echo "Installing: $cask"
    brew install --cask "$cask"
  fi
}

# Utilities referenced by the current shell configuration.
for formula in lsd bat bat-extras colordiff htop thefuck fzf zoxide neovim; do
  install_formula "$formula"
done

if command -v tldr >/dev/null 2>&1; then
  echo "Already installed: tldr ($(command -v tldr))"
else
  install_formula tlrc
fi

install_oh_my_zsh
install_omz_plugin zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions.git

# Oh My Posh supplies the prompt while Oh My Zsh remains the framework.
install_formula oh-my-posh

install_cask font-meslo-lg-nerd-font

echo "Selecting MesloLGL Nerd Font Mono for Terminal's Basic profile"
osascript -e 'tell application "Terminal" to set font of settings set "Basic" to "MesloLGL Nerd Font Mono"'

link_config "$REPO_DIR/.zshrc" "$HOME/.zshrc"
theme_target="$HOME/.config/oh-my-posh/terminal-settings.omp.json"
if [[ -L "$theme_target" && -e "$theme_target" ]]; then
  echo "Keeping selected Oh My Posh theme: $(basename "$(readlink "$theme_target")" .omp.json)"
else
  "$REPO_DIR/scripts/set-theme.sh" amro
fi

install_iterm2_profile() {
  local profile_source="$REPO_DIR/terminal-apps/iterm2/meslo.json"
  local profile_dir="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
  local profile_target="$profile_dir/terminal-settings-meslo.json"

  if ! open -Ra "iTerm" >/dev/null 2>&1; then
    echo "iTerm2 not found; skipping its Meslo profile"
    return 0
  fi

  mkdir -p "$profile_dir"
  if [[ -L "$profile_target" && "$(readlink "$profile_target")" == "$profile_source" ]]; then
    echo "Already linked: iTerm2 Meslo profile"
  elif [[ -e "$profile_target" || -L "$profile_target" ]]; then
    echo "iTerm2 profile destination already exists; leaving it untouched: $profile_target" >&2
    return 1
  else
    ln -s "$profile_source" "$profile_target"
    echo "Linked iTerm2 Meslo profile: $profile_target"
  fi
}

install_iterm2_profile

cat <<'EOF'

Dependencies installed and ~/.zshrc linked. Oh My Zsh provides the framework
and plugins; Oh My Posh uses the selected repo-managed theme. Meslo Nerd Font was installed and
selected for Terminal's Basic profile. If iTerm2 is installed, a selectable
Meslo profile was added; choose it under Settings > Profiles. The sshkey
function chooses an available clipboard utility for the current environment.
EOF
