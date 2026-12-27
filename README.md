# zsh-config

My zsh setup: Oh My Zsh, five plugins and an oh-my-posh prompt. Starts in under 0.1 s, so new tmux panes open instantly.

## Install

```sh
bash -c "$(curl -fsSL https://raw.githubusercontent.com/HazemElmahy/zsh-config/main/install.sh)"
```

Then open a new terminal. The script:

1. installs `zsh`, `git`, `curl` and `bat` if they are missing (asks for sudo only then)
2. clones this repo to `~/.config/zsh-config`
3. installs Oh My Zsh, the plugins and oh-my-posh
4. moves your current `~/.zshrc` and `~/.zshenv` to `~/.zsh-config-backup/` and symlinks the ones from this repo

Run the same command again at any time to update everything. Nothing is overwritten without a backup.

The prompt uses icons, so set your terminal to a [Nerd Font](https://www.nerdfonts.com/).

## What's inside

| File | Becomes | Purpose |
|---|---|---|
| `zshenv` | `~/.zshenv` | PATH and environment variables. Read by every zsh, so it stays tiny. |
| `zshrc` | `~/.zshrc` | Plugins, history, prompt. Interactive shells only. |
| `prompt.omp.json` | | The prompt theme (oh-my-posh). Edit it to change colours or segments. |
| `zshrc.local.example` | `~/.zshrc.local` | Template for settings that belong to one machine. |
| `install.sh` | | The installer above. |

Plugins:

- `git`: short git aliases (`gst`, `gco`, `gaa`, ...)
- `zsh-autosuggestions`: suggests the rest of a command from history; accept with the right arrow
- `zsh-syntax-highlighting`: colours the command line as you type
- `you-should-use`: reminds you when you type a command you have an alias for
- `zsh-bat`: makes `cat` use `bat`

## Changing things

- **On every machine:** edit the files in `~/.config/zsh-config`, commit and push. On the other machines run `git -C ~/.config/zsh-config pull`. The files in `$HOME` are symlinks, so there is nothing to copy.
- **On one machine only** (private aliases, host names, keys): put it in `~/.zshrc.local`. That file is never committed and is loaded last, so it can override anything.

## Uninstall

```sh
rm ~/.zshrc ~/.zshenv
cp ~/.zsh-config-backup/<newest folder>/.zsh* ~/   # your old files
rm -rf ~/.config/zsh-config ~/.oh-my-zsh
```
