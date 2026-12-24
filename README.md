# terminal-settings

Zsh configuration and setup scripts. The repository is the source of truth; setup symlinks its files into your home directory so changes here take effect directly.

## Setup

Install the setup skill from the repository root:

```zsh
mkdir -p "$HOME/.codex/skills"
ln -s "$(pwd -P)/skills/setup" "$HOME/.codex/skills/terminal-settings-setup"
```

Then run the `terminal-settings-setup` skill. It asks which supported terminal to configure, detects the operating system, runs the installer, and walks through any remaining terminal settings. macOS and Ubuntu are currently supported, including Ubuntu in WSL on Windows. To run the installer directly:

```zsh
./scripts/setup.sh
```

On Windows, run it inside WSL, then install the Meslo font on Windows and select it in Windows Terminal. The installer prints those steps.

The shared setup script enables the repository's pre-push hook after platform-specific setup succeeds. The hook requires Oh My Posh to render the preview. When the Amro theme changes, regenerate its preview with `./scripts/update-theme-preview.sh` and stage both files. The hook checks the generated and staged SVG and stops the push if either is out of date.

## Amro prompt

![Amro Oh My Posh prompt preview](assets/amro-preview.svg)

For setup instructions and manual terminal steps, use the [setup skill](skills/setup/SKILL.md) or run `./scripts/setup.sh`. The prompt is configured in [themes/amro.omp.json](themes/amro.omp.json).
