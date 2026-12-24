# Helpers shared by the platform installers. Source this file; do not run it.

install_oh_my_zsh() {
  local omz_dir="$HOME/.oh-my-zsh"
  if [[ -f "$omz_dir/oh-my-zsh.sh" ]]; then
    echo "Already installed: Oh My Zsh ($omz_dir)"
  elif [[ -e "$omz_dir" ]]; then
    echo "Refusing to replace existing path without oh-my-zsh.sh: $omz_dir" >&2
    return 1
  else
    echo "Installing: Oh My Zsh"
    git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$omz_dir"
  fi
}

install_omz_plugin() {
  local plugin_name="$1"
  local plugin_repo="$2"
  local plugin_dir="$HOME/.oh-my-zsh/custom/plugins/$plugin_name"

  if [[ -f "$plugin_dir/${plugin_name}.plugin.zsh" ]]; then
    echo "Already installed: Oh My Zsh plugin $plugin_name"
  elif [[ -e "$plugin_dir" ]]; then
    echo "Refusing to replace existing plugin path without ${plugin_name}.plugin.zsh: $plugin_dir" >&2
    return 1
  else
    echo "Installing: Oh My Zsh plugin $plugin_name"
    git clone --depth=1 "$plugin_repo" "$plugin_dir"
  fi
}

link_config() {
  local source_file="$1"
  local target_file="$2"
  local backup_file="${target_file}.backup"

  if [[ ! -f "$source_file" ]]; then
    echo "Missing repository config: $source_file" >&2
    return 1
  fi

  if [[ -L "$target_file" ]]; then
    if [[ "$(readlink "$target_file")" == "$source_file" ]]; then
      echo "Already linked: $target_file"
      return 0
    fi
    echo "Replacing symlink: $target_file"
    rm "$target_file"
  elif [[ -e "$target_file" ]]; then
    if [[ -e "$backup_file" || -L "$backup_file" ]]; then
      echo "Cannot back up $target_file; backup path already exists: $backup_file" >&2
      return 1
    fi
    echo "Backing up existing file: $target_file -> $backup_file"
    mv "$target_file" "$backup_file"
  fi

  ln -s "$source_file" "$target_file"
  echo "Linked: $target_file -> $source_file"
}
