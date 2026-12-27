# ~/.zshrc -- interactive shells only.
# Managed by https://github.com/HazemElmahy/zsh-config (this file is a symlink).
# Private or machine-specific settings go in ~/.zshrc.local, not here.

# --- Oh My Zsh ---------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""                         # the prompt comes from oh-my-posh (below)
zstyle ':omz:update' mode disabled   # no "update?" question at startup (it would
                                     # block new tmux panes); re-run install.sh instead

# Keep the completion cache out of $HOME.
ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-$ZSH_VERSION"
[[ -d ${ZSH_COMPDUMP:h} ]] || mkdir -p ${ZSH_COMPDUMP:h}

plugins=(
  git                       # git aliases: gst, gco, gaa, ...
  you-should-use            # reminds you when an alias exists for what you typed
  zsh-bat                   # cat -> bat (syntax-highlighted)
  zsh-autosuggestions       # grey suggestion from history, accept with ->
  zsh-syntax-highlighting   # colours the command line; must be last
)

[[ -r "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# --- History -----------------------------------------------------------------
# Oh My Zsh already shares history between shells (handy in tmux) and skips
# duplicates; it only keeps 10k lines on disk, so raise that.
HISTSIZE=50000
SAVEHIST=50000

# --- Prompt ------------------------------------------------------------------
# The theme is pinned in prompt.omp.json so every machine looks the same.
# ${${(%):-%x}:A:h} = the folder this file really lives in (follows the symlink).
(( $+commands[oh-my-posh] )) &&
  eval "$(oh-my-posh init zsh --config ${${(%):-%x}:A:h}/prompt.omp.json)"

# --- This machine only -------------------------------------------------------
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
