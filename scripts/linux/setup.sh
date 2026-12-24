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

is_package_installed() {
  dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q 'ok installed'
}

install_packages() {
  local package
  local required=() optional=() available=()

  for package in zsh git curl ca-certificates xz-utils; do
    is_package_installed "$package" || required+=("$package")
  done
  # .zshrc skips the optional tools that are missing.
  # The Fuck is left out because Ubuntu 24.04's package crashes on Python 3.12.
  for package in lsd bat colordiff htop; do
    is_package_installed "$package" || optional+=("$package")
  done

  # Ask for sudo only when there is something to install.
  if [[ ${#required[@]} -eq 0 && ${#optional[@]} -eq 0 ]]; then
    echo "Already installed: apt packages"
  else
    "${SUDO[@]}" apt-get update
    for package in "${optional[@]}"; do
      if apt-cache show "$package" >/dev/null 2>&1; then
        available+=("$package")
      else
        echo "Not available from apt on this release; skipping: $package"
      fi
    done
    if [[ ${#required[@]} -gt 0 || ${#available[@]} -gt 0 ]]; then
      "${SUDO[@]}" apt-get install -y "${required[@]}" "${available[@]}"
    fi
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

# zoxide's interactive selection needs fzf 0.51 or newer, which is newer than
# apt's version on Ubuntu 24.04 and earlier.
download_fzf() {
  local temp_dir="$1" arch latest_url version asset base_url

  case "$(uname -m)" in
    x86_64) arch=amd64 ;;
    aarch64 | arm64) arch=arm64 ;;
    *)
      echo "No fzf download configured for $(uname -m)." >&2
      return 1
      ;;
  esac

  # Asset names include the version, so read it from the latest-release redirect.
  latest_url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/junegunn/fzf/releases/latest)" || return 1
  version="${latest_url##*/v}"
  asset="fzf-${version}-linux_${arch}.tar.gz"
  base_url="https://github.com/junegunn/fzf/releases/download/v${version}"

  curl -fsSL "$base_url/$asset" -o "$temp_dir/$asset" &&
    curl -fsSL "$base_url/fzf_${version}_checksums.txt" -o "$temp_dir/checksums.txt" &&
    (cd "$temp_dir" && grep -E " \*?${asset}\$" checksums.txt | sha256sum -c -) &&
    tar -xzf "$temp_dir/$asset" -C "$temp_dir" fzf &&
    install -m 755 "$temp_dir/fzf" "$LOCAL_BIN/fzf"
}

install_fzf() {
  local min_version=0.51.0 current="" temp_dir

  if command -v fzf >/dev/null 2>&1; then
    current="$(fzf --version | cut -d' ' -f1)"
    if printf '%s\n' "$min_version" "$current" | sort -CV; then
      echo "Already installed: fzf $current ($(command -v fzf))"
      return 0
    fi
  fi

  echo "Installing: fzf"
  temp_dir="$(mktemp -d)"
  # Optional tool: .zshrc skips it when it is missing.
  if ! download_fzf "$temp_dir"; then
    echo "Could not install fzf; continuing with ${current:-none}." >&2
  fi
  rm -rf "$temp_dir"
}

# apt's zoxide is missing or outdated on many releases, so use the install
# script that zoxide recommends for Linux and WSL. It needs no sudo.
install_zoxide() {
  local installer

  if command -v zoxide >/dev/null 2>&1; then
    echo "Already installed: zoxide ($(command -v zoxide))"
    return 0
  fi

  echo "Installing: zoxide"
  installer="$(mktemp)"
  # Optional tool: .zshrc skips it when it is missing.
  if ! curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh -o "$installer" ||
    ! sh "$installer" --bin-dir "$LOCAL_BIN"; then
    echo "Could not install zoxide; continuing without it." >&2
  fi
  rm -f "$installer"
}

# apt has no tealdeer on Ubuntu 20.04, so use the static release binary.
download_tealdeer() {
  local temp_dir="$1" arch asset
  local base_url="https://github.com/tealdeer-rs/tealdeer/releases/latest/download"
  local completions_dir="$HOME/.oh-my-zsh/custom/completions"

  case "$(uname -m)" in
    x86_64) arch=x86_64 ;;
    aarch64 | arm64) arch=aarch64 ;;
    *)
      echo "No tealdeer download configured for $(uname -m)." >&2
      return 1
      ;;
  esac
  asset="tealdeer-linux-${arch}-musl"

  curl -fsSL "$base_url/$asset" -o "$temp_dir/$asset" &&
    curl -fsSL "$base_url/$asset.sha256" -o "$temp_dir/$asset.sha256" &&
    curl -fsSL "$base_url/completions_zsh" -o "$temp_dir/_tldr" &&
    (cd "$temp_dir" && sha256sum -c "$asset.sha256") &&
    mkdir -p "$completions_dir" &&
    install -m 644 "$temp_dir/_tldr" "$completions_dir/_tldr" &&
    install -m 755 "$temp_dir/$asset" "$LOCAL_BIN/tldr"
}

install_tealdeer() {
  local temp_dir

  if command -v tldr >/dev/null 2>&1; then
    echo "Already installed: tldr ($(command -v tldr))"
    return 0
  fi

  echo "Installing: tealdeer"
  temp_dir="$(mktemp -d)"
  if ! download_tealdeer "$temp_dir"; then
    echo "Could not install tealdeer; continuing without it." >&2
  # tldr shows no pages until its cache has been downloaded.
  elif ! "$LOCAL_BIN/tldr" --update; then
    echo "Could not download tldr pages; run 'tldr --update' later." >&2
  fi
  rm -rf "$temp_dir"
}

# Downloads, verifies, and unpacks Neovim from one GitHub repository.
# Fails if the build does not run here, as when the system glibc is too old.
download_neovim() {
  local temp_dir="$1" repo="$2" arch asset checksum

  case "$(uname -m)" in
    x86_64) arch=x86_64 ;;
    aarch64 | arm64) arch=arm64 ;;
    *)
      echo "No Neovim download configured for $(uname -m)." >&2
      return 1
      ;;
  esac
  asset="nvim-linux-${arch}.tar.gz"

  # Neovim publishes no checksum file, so read the digest from GitHub's API.
  curl -fsSL "https://api.github.com/repos/$repo/releases/latest" -o "$temp_dir/release.json" || return 1
  checksum="$(awk -F'"' -v asset="$asset" '
    $2 == "name" { name = $4 }
    $2 == "digest" && name == asset { sub(/^sha256:/, "", $4); print $4 }
  ' "$temp_dir/release.json")"
  if [[ -z "$checksum" ]]; then
    echo "No checksum found for $asset in $repo." >&2
    return 1
  fi

  rm -rf "$temp_dir/nvim"
  mkdir "$temp_dir/nvim" &&
    curl -fsSL "https://github.com/$repo/releases/latest/download/$asset" -o "$temp_dir/$asset" &&
    (cd "$temp_dir" && echo "$checksum  $asset" | sha256sum -c -) &&
    tar -xzf "$temp_dir/$asset" -C "$temp_dir/nvim" --strip-components=1 &&
    "$temp_dir/nvim/bin/nvim" --version >/dev/null 2>&1
}

# apt's Neovim is too old for most plugins, so use the release build.
install_neovim() {
  local install_dir="$HOME/.local/opt/nvim" temp_dir

  if command -v nvim >/dev/null 2>&1; then
    echo "Already installed: nvim ($(command -v nvim))"
    return 0
  fi

  echo "Installing: Neovim"
  temp_dir="$(mktemp -d)"
  # neovim-releases has builds for older glibc, which Ubuntu 20.04 needs.
  if download_neovim "$temp_dir" neovim/neovim ||
    { echo "The standard Neovim build is unavailable here; trying the one for older systems."
      download_neovim "$temp_dir" neovim/neovim-releases; }; then
    rm -rf "$install_dir"
    mkdir -p "$(dirname "$install_dir")"
    mv "$temp_dir/nvim" "$install_dir"
    ln -sfn "$install_dir/bin/nvim" "$LOCAL_BIN/nvim"
    echo "Linked: $LOCAL_BIN/nvim -> $install_dir/bin/nvim"
  else
    echo "Could not install Neovim; continuing without it." >&2
  fi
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

install_packages
install_oh_my_zsh
install_omz_plugin zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions.git
install_oh_my_posh
install_fzf
install_zoxide
install_tealdeer
install_neovim

link_config "$REPO_DIR/.zshrc" "$HOME/.zshrc"
theme_target="$HOME/.config/oh-my-posh/terminal-settings.omp.json"
if [[ -L "$theme_target" && -e "$theme_target" ]]; then
  echo "Keeping selected Oh My Posh theme: $(basename "$(readlink "$theme_target")" .omp.json)"
else
  "$REPO_DIR/scripts/set-theme.sh" amro
fi

set_login_shell

echo
echo "Dependencies installed, ~/.zshrc linked, and Zsh set as your login shell."
if [[ -n "${WSL_DISTRO_NAME:-}" ]] && ! "$REPO_DIR/scripts/wsl/setup.sh"; then
  cat >&2 <<'MSG'

The Windows side could not be set up automatically. To finish it by hand:
  1. Download Meslo.zip from https://github.com/ryanoasis/nerd-fonts/releases/latest
  2. Extract it, select the MesloLGLNerdFont-*.ttf files, right-click, and choose
     Install for all users.
  3. In Windows Terminal, open Settings > your Ubuntu profile > Appearance and set
     Font face to "MesloLGL Nerd Font".
MSG
fi
if [[ -n "${WSL_DISTRO_NAME:-}" ]]; then
  echo "Close every Windows Terminal window and open it again to start using it."
else
  echo "Open a new terminal to start using it."
fi
