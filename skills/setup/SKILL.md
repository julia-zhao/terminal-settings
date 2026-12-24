---
name: terminal-settings-setup
description: Set up or repair the user's terminal configuration from the terminal-settings repository.
---

# Terminal settings setup

Use this skill when the user wants to install or repair this repository's terminal configuration.

## Source files

- `.zshrc` is the Zsh startup configuration.
- `themes/amro.omp.json` is the repo-managed Oh My Posh theme. The setup script selects Amro when no valid theme link exists; `./scripts/set-theme.sh amro` restores it. Re-running setup preserves a valid selected theme link.
- `terminal-apps/iterm2/meslo.json` defines the iTerm2 Meslo profile.

## Setup

1. Ask which terminal app the user wants to set up. The supported choices currently in this repo are **macOS Terminal**, **iTerm2**, and **Windows Terminal running Ubuntu in WSL**. If the user names another app, explain it is not supported by the current repo setup yet.
2. Detect the operating system where setup is running before choosing an installer. On macOS/Linux, use `uname -s`; on Windows, inspect the environment (for example, PowerShell `$PSVersionTable` or `OS`) rather than assuming the shell is Unix. Current platform support is macOS and apt-based Linux (tested on Ubuntu 24.04; the shell config is also checked on 20.04), including WSL. If the detected platform is native Windows (PowerShell or Git Bash), have the user open their WSL Ubuntu shell, clone the repo there, and run setup inside WSL.
3. Find the repository's actual location. Do not assume it is `$HOME/personal/terminal-settings`.
4. The master installer enables the repository's pre-push hook after the platform setup succeeds. This setting is local to each clone. To enable it by hand, run this from the repository root:

   ```sh
   git config --local core.hooksPath .githooks
   ```

   The hook requires Oh My Posh to be installed so it can render and check the Amro preview.
5. Run the master installer from the repository:

   ```zsh
   ./scripts/setup.sh
   ```

   The installer detects the operating system and dispatches to its platform setup, then links this skill into `~/.claude/skills` and `~/.codex/skills` for the agents that are present. On macOS it installs dependencies including bat-extras, The Fuck, fzf, zoxide, and Neovim, loads their Zsh integrations from `.zshrc`, installs the Oh My Zsh `zsh-autosuggestions` plugin, links `.zshrc` and the local Oh My Posh theme, and adds the iTerm2 Meslo Dynamic Profile when iTerm2 is installed. `batman` provides highlighted man pages, including through the `man` command. To restore Amro later, run `./scripts/set-theme.sh amro` from the repo and open a new shell with `exec zsh`. Amro uses a transient prompt, weekly automatic non-major Oh My Posh updates from the CDN, and a console title showing user, host, shell, and working directory.
   On Ubuntu it uses `sudo apt-get` for Zsh and the command-line tools, links `batcat` as `~/.local/bin/bat`, downloads Oh My Posh to `~/.local/bin` after checking its checksum, links `.zshrc` and the theme, and makes Zsh the login shell. It does not install bat-extras (not in apt) or The Fuck (Ubuntu 24.04's package crashes on Python 3.12). It installs zoxide to `~/.local/bin` with zoxide's own install script, because apt's version is missing or outdated. zoxide's interactive `zi` needs fzf 0.51 or newer, so when fzf is missing or older the installer puts the latest fzf release in `~/.local/bin` after checking its checksum. That copy takes precedence over apt's. It installs tealdeer (`tldr`) to `~/.local/bin` from its static release binary after checking its checksum, adds its Zsh completions to `~/.oh-my-zsh/custom/completions`, and downloads the pages; `tldr --update` refreshes them. It installs Neovim to `~/.local/opt/nvim`, linked from `~/.local/bin/nvim`, after checking its checksum; when the standard build needs a newer glibc, as on Ubuntu 20.04, it uses the build from `neovim/neovim-releases`. An `nvim` that is already installed is kept. Setup does not add a Neovim configuration or change the default editor on either platform. The installer asks for a sudo password only when apt packages are missing or the login shell must change; if you cannot enter one, have the user run it in their own terminal.
   On both platforms `.zshrc` loads nvm when it is installed in `~/.nvm` (or `$NVM_DIR`); the installer does not install nvm.
6. Verify that `~/.zshrc` and `~/.config/oh-my-posh/terminal-settings.omp.json` resolve to files in this repository (`readlink -e` on Linux). The links use absolute paths, so moving the repo breaks them. Re-run the installer from the new location to repair them, including the skill link.
7. For iTerm2 users, explain that setup adds a selectable profile named **Meslo** but does not make it the default. Direct the user to **iTerm2 → Settings → Profiles**, select **Meslo**, then open **Text** and confirm the font is **MesloLGL Nerd Font** at 11 pt. Open a new tab or window with that profile. If the profile still shows Menlo, have the user fully quit iTerm2 with **⌘Q** and reopen it so Dynamic Profiles reloads. If the font is still wrong after restarting, verify that the Dynamic Profiles link points to this repo's `terminal-apps/iterm2/meslo.json` and inspect its `Normal Font` field. If clipboard commands such as `sshkey` should work from iTerm2, direct the user to **Settings → General → Access** and enable **Applications in terminal may access clipboard**. If the user wants Meslo for new windows by default, show them where to choose it as the default profile in iTerm2 settings.
8. For macOS Terminal users, the installer selects MesloLGL Nerd Font Mono for the Basic profile. The `.zshrc` initializes Oh My Posh with `--strict` so Homebrew upgrades don't leave Zsh pointing at a removed executable, and skips Oh My Posh when `TERM_PROGRAM` is `Apple_Terminal` because Apple Terminal can have ANSI rendering issues. Tell the user to open a new terminal or run `source ~/.zshrc` to load shell settings.
9. For Windows Terminal users, the Linux installer runs `scripts/wsl/setup.sh`, which installs the MesloLGL Nerd Font on Windows and sets it on the Windows Terminal profile named after the WSL distribution. It backs up `settings.json` next to the original before changing it. Tell the user to expect a Windows permission prompt: allowing it installs the font for all users, and declining it installs for their account only, which Windows Terminal can lose after a restart. If this fails (for example, the profile was renamed or the settings contain comments), the installer prints the manual steps and continues. Have the user close Windows Terminal completely and reopen it. In WSL, `sshkey` copies through `clip.exe`.

If setup reports that the iTerm2 profile destination already exists, inspect it before taking action; the installer intentionally leaves it untouched. If an existing home config was backed up, tell the user its backup path.

## Keep the skill current

- Do not install or configure anything by hand. Add the step to the installer, keep it safe to re-run, and apply it by running `./scripts/setup.sh`.
- Whenever an installer, configuration file, supported terminal, or required post-install step changes, update this skill in the same change so its workflow matches the repo.
- Include manual steps that the installer cannot perform, such as choosing the iTerm2 profile or making it the default.
- After changing this skill, refresh or reinstall the installed copy before relying on it in a future session. Use the consuming agent's supported skill installation/update mechanism and confirm it points to this repo's `skills/setup` directory. If that mechanism is unavailable, say the installed copy may be stale and give the user the changed skill path; do not claim it was refreshed.
- At the start of a setup run, when an installed copy path is available, compare it with this repo's `skills/setup/SKILL.md`; refresh it if they differ before proceeding.
