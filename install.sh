#!/usr/bin/env bash
# Installs (or updates) this zsh config. Safe to run as many times as you like.
#
#   1. installs missing packages (zsh, git, curl, bat)
#   2. clones this repo to ~/.config/zsh-config
#   3. installs Oh My Zsh, the plugins and oh-my-posh
#   4. backs up your current ~/.zshrc and ~/.zshenv, then symlinks the new ones
set -euo pipefail

REPO_URL="https://github.com/HazemElmahy/zsh-config.git"
REPO_DIR="${ZSH_CONFIG_DIR:-$HOME/.config/zsh-config}"
OMZ_DIR="$HOME/.oh-my-zsh"
BACKUP_DIR="$HOME/.zsh-config-backup/$(date +%Y%m%d-%H%M%S)"

PLUGINS=(
  "you-should-use          https://github.com/MichaelAquilina/zsh-you-should-use"
  "zsh-bat                 https://github.com/fdellwing/zsh-bat"
  "zsh-autosuggestions     https://github.com/zsh-users/zsh-autosuggestions"
  "zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting"
)

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
has()  { command -v "$1" >/dev/null 2>&1; }

# Clone a repo, or fast-forward it if it is already there.
sync_repo() { # url dir
  if [[ -d "$2/.git" ]]; then
    git -C "$2" pull --quiet --ff-only 2>/dev/null || warn "could not update $2 (left as is)"
  else
    git clone --quiet --depth=1 "$1" "$2"
  fi
}

# --- 1. packages -------------------------------------------------------------
missing=()
for cmd in zsh git curl; do has "$cmd" || missing+=("$cmd"); done
has bat || has batcat || missing+=(bat)

if (( ${#missing[@]} )); then
  info "Installing packages: ${missing[*]}"
  sudo=""; [[ $EUID -eq 0 ]] || sudo="sudo"
  if   has pacman;  then $sudo pacman -S --needed --noconfirm "${missing[@]}"
  elif has apt-get; then $sudo apt-get update -qq && $sudo apt-get install -y "${missing[@]}"
  elif has dnf;     then $sudo dnf install -y "${missing[@]}"
  elif has zypper;  then $sudo zypper install -y "${missing[@]}"
  elif has brew;    then brew install "${missing[@]}"
  else
    warn "no known package manager; install these yourself and re-run: ${missing[*]}"
    exit 1
  fi
fi

# --- 2. this repo ------------------------------------------------------------
# When run from a checkout, use that checkout; otherwise (curl | bash) clone it.
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [[ -n "$script_dir" && -f "$script_dir/zshrc" ]]; then
  REPO_DIR="$script_dir"
fi
info "Config repo: $REPO_DIR"
sync_repo "$REPO_URL" "$REPO_DIR"

# --- 3. Oh My Zsh, plugins, prompt -------------------------------------------
info "Oh My Zsh"
sync_repo "https://github.com/ohmyzsh/ohmyzsh" "$OMZ_DIR"

for entry in "${PLUGINS[@]}"; do
  read -r name url <<<"$entry"
  info "Plugin: $name"
  sync_repo "$url" "$OMZ_DIR/custom/plugins/$name"
done

if ! has oh-my-posh && [[ ! -x "$HOME/.local/bin/oh-my-posh" ]]; then
  info "oh-my-posh (prompt)"
  os="$(uname -s | tr '[:upper:]' '[:lower:]')"
  case "$(uname -m)" in
    x86_64|amd64)  arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *)             arch="" ;;
  esac
  if [[ -n "$arch" ]]; then
    mkdir -p "$HOME/.local/bin"
    curl -fsSL -o "$HOME/.local/bin/oh-my-posh" \
      "https://github.com/JanDeDobbeleer/oh-my-posh/releases/latest/download/posh-$os-$arch"
    chmod +x "$HOME/.local/bin/oh-my-posh"
  else
    warn "unknown CPU $(uname -m): install oh-my-posh yourself (https://ohmyposh.dev)"
  fi
fi

# --- 4. link the config ------------------------------------------------------
link() { # file-in-repo target
  local src="$REPO_DIR/$1" dst="$2"
  [[ "$(readlink "$dst" 2>/dev/null || true)" == "$src" ]] && return 0
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p "$BACKUP_DIR"
    mv "$dst" "$BACKUP_DIR/"
    info "Backed up $dst to $BACKUP_DIR/"
  fi
  ln -s "$src" "$dst"
  info "Linked $dst"
}
link zshenv "$HOME/.zshenv"
link zshrc  "$HOME/.zshrc"

if [[ ! -e "$HOME/.zshrc.local" ]]; then
  cp "$REPO_DIR/zshrc.local.example" "$HOME/.zshrc.local"
  chmod 600 "$HOME/.zshrc.local"
  info "Created ~/.zshrc.local for settings that belong to this machine only"
fi

# --- done --------------------------------------------------------------------
info "Done. Open a new terminal, or run: exec zsh"
if [[ "$(basename "${SHELL:-}")" != "zsh" ]]; then
  echo "    zsh is not your login shell yet. To make it the default:  chsh -s $(command -v zsh)"
fi
