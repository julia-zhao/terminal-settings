# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# The Linux installer puts oh-my-posh and the bat link here.
typeset -U path
[[ -d "$HOME/.local/bin" ]] && path=("$HOME/.local/bin" $path)

# Path to your oh-my-zsh installation.
export ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# Oh My Posh provides the prompt; keep Oh My Zsh for its framework and plugins.
unset ZSH_THEME

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to automatically update without prompting.
# DISABLE_UPDATE_PROMPT="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_ZSH_DAYS=13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# Caution: this setting can cause issues with multiline prompts (zsh 5.7.1 and newer seem to work)
# See https://github.com/ohmyzsh/ohmyzsh/issues/5765
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git zsh-autosuggestions)

# Older Oh My Zsh versions do not search custom/completions themselves.
typeset -U fpath
[[ -d "$ZSH/custom/completions" ]] && fpath=("$ZSH/custom/completions" $fpath)

if [[ -z "${_TERMINAL_SETTINGS_OMZ_LOADED:-}" ]]; then
  source "$ZSH/oh-my-zsh.sh"
  typeset -g _TERMINAL_SETTINGS_OMZ_LOADED=1
fi

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

alias l='ls -l'
alias lrt='ls -lrt'
alias ls='ls --color=always'
alias ll='ls -al'
alias grep='grep --color=auto'
alias bat='bat --theme=ansi'
command -v colordiff > /dev/null && alias diff='colordiff'
alias mount='mount |column -t'
alias top='atop'
alias h='history'
alias j='jobs -l'
alias ping='ping -c 5'
alias catrc='cat ~/.zshrc'
alias vimrc='vim ~/.zshrc'
alias srcrc='source ~/.zshrc'
alias cd..='cd ..'
alias ..='cd ..'
alias ..2='cd ../..'
alias ..3='cd ../../..'
alias ..4='cd ../../../..'

# safety net aliases
alias rm='rm -I'
alias mv='mv -i'
alias cp='cp -i'
alias ln='ln -i'
# prevent changing perms on / (GNU only; the macOS versions lack this option)
if [[ "$OSTYPE" == linux* ]]; then
  alias rm='rm -I --preserve-root'
  alias chown='chown --preserve-root'
  alias chmod='chmod --preserve-root'
  alias chgrp='chgrp --preserve-root'
fi

# package installation
alias apt-get="sudo apt-get"
alias install='sudo apt-get install'
alias uninstall='sudo apt purge'
alias updatey="sudo apt-get --yes"
alias update='sudo apt-get update && sudo apt-get upgrade'

# ssh keys
detect_environment() {
  case "$(uname -s 2>/dev/null)" in
    Darwin) printf '%s\n' macos ;;
    Linux) printf '%s\n' linux ;;
    MINGW*|MSYS*|CYGWIN*) printf '%s\n' windows ;;
    *) printf '%s\n' unknown ;;
  esac
}

sshkey() {
  local public_key="$HOME/.ssh/id_ed25519.pub"
  if [[ ! -r "$public_key" ]]; then
    print -u2 "SSH public key not found: $public_key"
    return 1
  fi

  case "$(detect_environment)" in
    macos)
      if command -v pbcopy >/dev/null 2>&1; then
        pbcopy < "$public_key"
      else
        print -u2 "pbcopy is not available on this macOS system."
        return 1
      fi
      ;;
    linux)
      if [[ -n "${WSL_DISTRO_NAME:-}" ]] && command -v clip.exe >/dev/null 2>&1; then
        clip.exe < "$public_key"
      elif command -v wl-copy >/dev/null 2>&1; then
        wl-copy < "$public_key"
      elif command -v xclip >/dev/null 2>&1; then
        xclip -selection clipboard < "$public_key"
      elif command -v xsel >/dev/null 2>&1; then
        xsel --clipboard --input < "$public_key"
      else
        print -u2 "No Linux clipboard tool found (clip.exe, wl-copy, xclip, or xsel)."
        return 1
      fi
      ;;
    *)
      print -u2 "Clipboard copy is not configured for $(detect_environment)."
      return 1
      ;;
  esac
}

# colors for ls command
export LS_COLORS='rs=0:no=00:mi=00:mh=00:ln=01;36:or=01;31:di=01;34:ow=04;01;34:st=34:tw=04;34:pi=01;33:so=01;33:do=01;33:bd=01;33:cd=01;33:su=01;35:sg=01;35:ca=01;35:ex=01;32:'
export LESS_TERMCAP_mb=$'\e[1;32m'
export LESS_TERMCAP_md=$'\e[1;32m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[01;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;4;31m'

command -v lsd > /dev/null && alias ls='lsd --group-dirs first'
command -v lsd > /dev/null && alias tree='lsd --tree'
command -v htop > /dev/null && alias top='htop'
command -v bat > /dev/null && alias cat='bat --paging=never'
command -v bat > /dev/null && alias less='bat'

# Use bat's highlighted pager for man pages when bat-extras is installed.
if [[ -z "${_TERMINAL_SETTINGS_BATMAN_LOADED:-}" ]] && command -v batman >/dev/null 2>&1; then
  eval "$(batman --export-env)"
  typeset -g _TERMINAL_SETTINGS_BATMAN_LOADED=1
fi

# Load The Fuck's command correction alias once per shell.
if [[ -z "${_TERMINAL_SETTINGS_THEFUCK_LOADED:-}" ]] && command -v thefuck >/dev/null 2>&1; then
  # Stay quiet if it is installed but broken, as with Ubuntu 24.04's package.
  eval "$(thefuck --alias 2>/dev/null)"
  typeset -g _TERMINAL_SETTINGS_THEFUCK_LOADED=1
fi

# Load nvm once per shell when it is installed.
if [[ -z "${_TERMINAL_SETTINGS_NVM_LOADED:-}" ]]; then
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  if [[ -s "$NVM_DIR/nvm.sh" ]]; then
    source "$NVM_DIR/nvm.sh"
    [[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
    typeset -g _TERMINAL_SETTINGS_NVM_LOADED=1
  fi
fi

# Set up fzf key bindings and fuzzy completion once per shell.
if [[ -z "${_TERMINAL_SETTINGS_FZF_LOADED:-}" ]] && command -v fzf >/dev/null 2>&1; then
  if fzf --zsh >/dev/null 2>&1; then
    source <(fzf --zsh)
  else
    # Ubuntu 24.04 ships an fzf older than 0.48, which has no --zsh option.
    for _fzf_file in /usr/share/doc/fzf/examples/{key-bindings,completion}.zsh; do
      [[ -r "$_fzf_file" ]] && source "$_fzf_file"
    done
    unset _fzf_file
  fi
  typeset -g _TERMINAL_SETTINGS_FZF_LOADED=1
fi

if [[ -z "${_TERMINAL_SETTINGS_ZOXIDE_LOADED:-}" ]] && command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
  typeset -g _TERMINAL_SETTINGS_ZOXIDE_LOADED=1
fi

# Use a thin blinking bar cursor. Set it at every prompt because programs such
# as Neovim can leave a different shape behind.
_terminal_settings_cursor() {
  [[ -t 1 && "$TERM" != dumb ]] && printf '\e[5 q'
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _terminal_settings_cursor

# Apple Terminal may not render Oh My Posh ANSI sequences correctly.
if [[ -z "${_TERMINAL_SETTINGS_OMP_LOADED:-}" && "$TERM_PROGRAM" != "Apple_Terminal" ]] && command -v oh-my-posh >/dev/null 2>&1; then
  eval "$(oh-my-posh init zsh --strict --config "$HOME/.config/oh-my-posh/terminal-settings.omp.json")"
  typeset -g _TERMINAL_SETTINGS_OMP_LOADED=1
fi
