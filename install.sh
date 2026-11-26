#!/usr/bin/env bash
# Installs the Ghostty + zsh setup from this repo. Safe to re-run.
# Every file it replaces is backed up as <file>.bak-<timestamp> first.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
TS="$(date +%Y%m%d-%H%M%S)"

say()  { printf '\033[1;35m==>\033[0m %s\n' "$*"; }
backup_copy() {  # backup_copy <src> <dest>
  mkdir -p "$(dirname "$2")"
  if [[ -e $2 ]] && ! cmp -s "$1" "$2"; then
    cp "$2" "$2.bak-$TS"; echo "    backed up $2 -> $2.bak-$TS"
  fi
  cp "$1" "$2"
}

command -v brew >/dev/null || { echo "Homebrew is required: https://brew.sh"; exit 1; }

say "Installing CLI tools (starship fzf zoxide eza bat fastfetch)"
brew install starship fzf zoxide eza bat fastfetch

if [[ ! -d $HOME/.oh-my-zsh ]]; then
  say "Installing Oh My Zsh"
  RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

say "Installing zsh plugins"
P="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"
[[ -d $P/zsh-autosuggestions ]]     || git clone -q --depth 1 https://github.com/zsh-users/zsh-autosuggestions "$P/zsh-autosuggestions"
[[ -d $P/zsh-syntax-highlighting ]] || git clone -q --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting "$P/zsh-syntax-highlighting"

say "Installing Ghostty config + cursor trail shader"
backup_copy "$REPO/ghostty/config" "$HOME/.config/ghostty/config"
backup_copy "$REPO/ghostty/shaders/cursor_trail.glsl" "$HOME/.config/ghostty/shaders/cursor_trail.glsl"

say "Installing Starship config (Catppuccin Powerline)"
backup_copy "$REPO/starship/starship.toml" "$HOME/.config/starship.toml"

read -r -p "Replace ~/.zshrc with zsh/zshrc.example? (your current one is backed up) [y/N] " ans
if [[ $ans =~ ^[Yy]$ ]]; then
  backup_copy "$REPO/zsh/zshrc.example" "$HOME/.zshrc"
  echo "    Re-add any personal PATH lines from the backup."
else
  echo "    Skipped. See README.md > zsh for the pieces to copy in by hand."
fi

say "Done. Open a new Ghostty window (Cmd+N), or reload Ghostty with Cmd+Shift+,"
