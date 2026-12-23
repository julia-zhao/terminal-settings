# terminal-settings
Settings for zsh terminal

## Setup

The setup skill is the first step. Install it with a symlink so it always reads the latest version from this checkout. From the repository root, run:

```zsh
mkdir -p "$HOME/.codex/skills"
ln -s "$(pwd -P)/skills/setup" "$HOME/.codex/skills/terminal-settings-setup"
```

If that symlink already exists and points to this repo's `skills/setup` directory, it is already installed. If the destination exists but points somewhere else, inspect it before replacing it.

Then invoke the `terminal-settings-setup` skill and follow its prompts. It asks which supported terminal app to configure, detects the operating system, and runs the setup script when the platform is supported. macOS is currently supported:

```zsh
./scripts/setup.sh
```

The macOS script installs Homebrew dependencies, Oh My Zsh, the `zsh-autosuggestions` Oh My Zsh plugin, Oh My Posh, and Meslo Nerd Font; links `.zshrc` and the repo-managed `powerlevel10k-rainbow` Oh My Posh theme; configures macOS Terminal's Basic profile; and adds the selectable Meslo profile for iTerm2 when installed. The theme automatically checks weekly and applies non-major Oh My Posh updates from the CDN. It shows Git and Kubernetes context in tooltips when typing `git`/`g` or `kubectl`, and sets the console title to user, host, shell, and working directory. In iTerm2, select **Meslo** under **Settings → Profiles**. Setup does not make it the default profile. To let commands such as `sshkey` use the clipboard from iTerm2, enable **Settings → General → Access → Applications in terminal may access clipboard**.

Requirements: macOS, Zsh, and Homebrew. The script installs the other required tools.

### Colour Scheme:
#### Black
- ![#1F2229](https://via.placeholder.com/15/1F2229/000000?text=+) `#1F2229`
- ![#8C42AB](https://via.placeholder.com/15/8C42AB/000000?text=+) `#8C42AB`
#### Red
- ![#D41919](https://via.placeholder.com/15/D41919/000000?text=+) `#D41919`
- ![#EC0101](https://via.placeholder.com/15/EC0101/000000?text=+) `#EC0101`
#### Green
- ![#5EBDAB](https://via.placeholder.com/15/5EBDAB/000000?text=+) `#5EBDAB`
- ![#47D4B9](https://via.placeholder.com/15/47D4B9/000000?text=+) `#47D4B9`
#### Yellow
- ![#FEA44C](https://via.placeholder.com/15/FEA44C/000000?text=+) `#FEA44C`
- ![#FF8A18](https://via.placeholder.com/15/FF8A18/000000?text=+) `#FF8A18`
#### Blue
- ![#367BF0](https://via.placeholder.com/15/367BF0/000000?text=+) `#367BF0`
- ![#277FFF](https://via.placeholder.com/15/277FFF/000000?text=+) `#277FFF`
#### Purple
- ![#BF2E5D](https://via.placeholder.com/15/BF2E5D/000000?text=+) `#BF2E5D`
- ![#D71655](https://via.placeholder.com/15/D71655/000000?text=+) `#D71655`
#### Cyan
- ![#49AEE6](https://via.placeholder.com/15/49AEE6/000000?text=+) `#49AEE6`
- ![#05A1F7](https://via.placeholder.com/15/05A1F7/000000?text=+) `#05A1F7`
#### White
- ![#E6E6E6](https://via.placeholder.com/15/E6E6E6/000000?text=+) `#E6E6E6`
- ![#FFFFFF](https://via.placeholder.com/15/FFFFFF/000000?text=+) `#FFFFFF`

#### Foreground
- ![#FFFFFF](https://via.placeholder.com/15/FFFFFF/000000?text=+) `#FFFFFF`

#### Background
- ![#1F2229](https://via.placeholder.com/15/1F2229/000000?text=+) `#1F2229`

#### Cursor Colour
- ![#D3FF00](https://via.placeholder.com/15/D3FF00/000000?text=+) `#D3FF00`

#### Selection Background
- ![#FF6F6F](https://via.placeholder.com/15/FF6F6F/000000?text=+) `#FF6F6F`
