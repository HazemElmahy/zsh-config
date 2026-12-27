# ~/.zshenv -- read by EVERY zsh (interactive, scripts, tmux panes).
# Keep it tiny: environment variables and PATH only. No output, no slow commands.
# Everything is guarded, so a tool that is not installed is simply skipped.

# PATH: `path` is the array form of $PATH; -U drops duplicates, so nested
# shells (tmux, subshells) never make it grow.
typeset -U path PATH
path=("$HOME/.local/bin" $path)
[[ -d "$HOME/.opencode/bin" ]] && path=("$HOME/.opencode/bin" $path)

# Rust
[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

# Android SDK
if [[ -d "$HOME/Android/Sdk" ]]; then
  export ANDROID_HOME="$HOME/Android/Sdk"
  export ANDROID_AVD_HOME="$HOME/.android/avd"
  path+=("$ANDROID_HOME/emulator" "$ANDROID_HOME/platform-tools")
fi

# Editor
if (( $+commands[nvim] )); then
  export EDITOR=nvim VISUAL=nvim SUDO_EDITOR=nvim
fi
