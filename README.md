# terminal-settings

Zsh configuration and setup scripts. The repository is the source of truth; setup symlinks its files into your home directory so changes here take effect directly.

## Setup

Install the setup skill for the coding agent you use. Run the commands from the repository root; on Windows, run them inside WSL.

For Claude Code:

```sh
mkdir -p "$HOME/.claude/skills"
ln -s "$(pwd -P)/skills/setup" "$HOME/.claude/skills/terminal-settings-setup"
```

For Codex:

```sh
mkdir -p "$HOME/.codex/skills"
ln -s "$(pwd -P)/skills/setup" "$HOME/.codex/skills/terminal-settings-setup"
```

Then run the `terminal-settings-setup` skill. In Claude Code, start a new session and type `/terminal-settings-setup`. It asks which supported terminal to configure, detects the operating system, runs the installer, and walks through any remaining terminal settings. macOS and Ubuntu are currently supported, including Ubuntu in WSL on Windows. To run the installer directly:

```zsh
./scripts/setup.sh
```

The installer is safe to re-run, and also links the setup skill for Claude Code and Codex if they are present. On Windows, run it inside WSL; it also installs the Meslo font on Windows, which asks for permission, and selects it for your Ubuntu profile in Windows Terminal.

The shared setup script enables the repository's pre-push hook after platform-specific setup succeeds. The hook requires Oh My Posh to render the preview. When the Amro theme changes, regenerate its preview with `./scripts/update-theme-preview.sh` and stage both files. The hook checks the generated and staged SVG and stops the push if either is out of date.

## Amro prompt

![Amro Oh My Posh prompt preview](assets/amro-preview.svg)

For setup instructions and manual terminal steps, use the [setup skill](skills/setup/SKILL.md) or run `./scripts/setup.sh`. The prompt is configured in [themes/amro.omp.json](themes/amro.omp.json).
