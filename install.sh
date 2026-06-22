#!/usr/bin/env bash
# dotfiles installer for macOS (Apple Silicon).
# Usage:
#   bash install.sh                # full install (idempotent)
#   bash install.sh --link-only    # only recreate symlinks
#   bash install.sh --force        # backup existing configs and reinstall everything

set -euo pipefail

# ----------------------------------------------------------------------------
# Globals
# ----------------------------------------------------------------------------
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
LINK_ONLY=false
FORCE=false

for arg in "$@"; do
  case "$arg" in
    --link-only) LINK_ONLY=true ;;
    --force)     FORCE=true ;;
    *) echo "Unknown argument: $arg" >&2; exit 1 ;;
  esac
done

# ----------------------------------------------------------------------------
# Pretty output
# ----------------------------------------------------------------------------
RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
BLUE=$'\033[0;34m'
BOLD=$'\033[1m'
RESET=$'\033[0m'

step()  { printf "\n${BOLD}${BLUE}==>${RESET} ${BOLD}%s${RESET}\n" "$1"; }
ok()    { printf "  ${GREEN}\xE2\x9C\x93${RESET} %s\n" "$1"; }
warn()  { printf "  ${YELLOW}!${RESET} %s\n" "$1"; }
fail()  { printf "  ${RED}\xE2\x9C\x97${RESET} %s\n" "$1" >&2; }
die()   { fail "$1"; exit 1; }

# Backup a file or symlink before overwriting.
backup_if_exists() {
  local target="$1"
  if [ -e "$target" ] || [ -L "$target" ]; then
    mkdir -p "$BACKUP_DIR"
    local dest="$BACKUP_DIR/$(basename "$target")"
    # Avoid clobber inside backup dir
    if [ -e "$dest" ]; then
      dest="$dest.$(date +%s)"
    fi
    mv "$target" "$dest"
    warn "Backed up existing $(basename "$target") -> $dest"
  fi
}

# Create a symlink, backing up an existing real file/symlink that is not ours.
make_link() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ] && [ "$FORCE" = false ]; then
    ok "Symlink already in place: $dst"
    return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    backup_if_exists "$dst"
  fi
  ln -s "$src" "$dst"
  ok "Linked $dst -> $src"
}

# ----------------------------------------------------------------------------
# Sanity
# ----------------------------------------------------------------------------
if [ "$(uname)" != "Darwin" ]; then
  die "This installer targets macOS only."
fi

# ----------------------------------------------------------------------------
# Step 1 — Homebrew
# ----------------------------------------------------------------------------
install_homebrew() {
  step "Step 1 — Homebrew"
  if command -v brew >/dev/null 2>&1; then
    ok "Homebrew already installed"
  else
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    ok "Homebrew installed"
  fi
  # Apple Silicon path
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

# ----------------------------------------------------------------------------
# Step 2 — brew bundle
# ----------------------------------------------------------------------------
install_brewfile() {
  step "Step 2 — Install packages from Brewfile"
  if brew bundle --file="$DOTFILES_DIR/Brewfile"; then
    ok "Brewfile applied"
  else
    warn "Some Brewfile dependencies failed (already installed or unavailable)"
  fi
}

# ----------------------------------------------------------------------------
# Step 3 — fzf key bindings
# ----------------------------------------------------------------------------
install_fzf() {
  step "Step 3 — fzf key bindings + completion"
  local fzf_install="$(brew --prefix)/opt/fzf/install"
  if [ -x "$fzf_install" ]; then
    "$fzf_install" --key-bindings --completion --no-update-rc --no-bash --no-fish >/dev/null
    ok "fzf shell integration installed"
  else
    warn "fzf install script not found at $fzf_install (skipped)"
  fi
}

# ----------------------------------------------------------------------------
# Step 4 — Oh My Zsh
# ----------------------------------------------------------------------------
install_omz() {
  step "Step 4 — Oh My Zsh"
  if [ "$FORCE" = true ] && [ -d "$HOME/.oh-my-zsh" ]; then
    backup_if_exists "$HOME/.oh-my-zsh"
  fi
  if [ -d "$HOME/.oh-my-zsh" ]; then
    ok "Oh My Zsh already installed"
  else
    RUNZSH=no CHSH=no sh -c \
      "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
      "" --unattended
    ok "Oh My Zsh installed"
  fi
}

# ----------------------------------------------------------------------------
# Step 5 — Powerlevel10k
# ----------------------------------------------------------------------------
install_p10k() {
  step "Step 5 — Powerlevel10k"
  local zsh_custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  local p10k_dir="$zsh_custom/themes/powerlevel10k"
  if [ -d "$p10k_dir" ]; then
    ok "Powerlevel10k already cloned"
  else
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
    ok "Powerlevel10k installed"
  fi
}

# ----------------------------------------------------------------------------
# Step 6 — zsh plugins
# ----------------------------------------------------------------------------
install_zsh_plugins() {
  step "Step 6 — zsh plugins"
  local zsh_custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

  for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    local dir="$zsh_custom/plugins/$plugin"
    if [ -d "$dir" ]; then
      ok "$plugin already cloned"
    else
      git clone "https://github.com/zsh-users/$plugin" "$dir"
      ok "$plugin installed"
    fi
  done
}

# ----------------------------------------------------------------------------
# Step 7 — Ghostty theme (catppuccin-mocha)
# ----------------------------------------------------------------------------
install_ghostty_theme() {
  step "Step 7 — Ghostty theme (catppuccin-mocha)"
  mkdir -p "$HOME/.config/ghostty/themes"
  local theme="$HOME/.config/ghostty/themes/catppuccin-mocha.conf"
  if [ -f "$theme" ] && [ "$FORCE" = false ]; then
    ok "catppuccin-mocha.conf already present"
  else
    curl -fsSL -o "$theme" \
      https://raw.githubusercontent.com/catppuccin/ghostty/main/themes/catppuccin-mocha.conf
    ok "Theme downloaded"
  fi
}

# ----------------------------------------------------------------------------
# Step 8 — Symlinks
# ----------------------------------------------------------------------------
link_configs() {
  step "Step 8 — Symlink configs"

  make_link "$DOTFILES_DIR/config/zsh/.zshrc" "$HOME/.zshrc"

  make_link "$DOTFILES_DIR/config/ghostty/config" "$HOME/.config/ghostty/config"

  make_link "$DOTFILES_DIR/config/zsh/dev.zsh"            "$HOME/.config/zsh/dev.zsh"

  make_link "$DOTFILES_DIR/config/zellij/layouts/dev.kdl" "$HOME/.config/zellij/layouts/dev.kdl"

  make_link "$DOTFILES_DIR/config/zed/settings.json" "$HOME/.config/zed/settings.json"
  make_link "$DOTFILES_DIR/config/zed/keymap.json"   "$HOME/.config/zed/keymap.json"
  make_link "$DOTFILES_DIR/config/zed/tasks.json"    "$HOME/.config/zed/tasks.json"
}

# ----------------------------------------------------------------------------
# Step 9 — macOS defaults
# ----------------------------------------------------------------------------
configure_macos() {
  step "Step 9 — macOS defaults"
  defaults write com.apple.finder AppleShowAllFiles -bool true
  killall Finder >/dev/null 2>&1 || true
  ok "Finder: show hidden files"
}

# ----------------------------------------------------------------------------
# Step 10 — Default shell
# ----------------------------------------------------------------------------
set_default_shell() {
  step "Step 10 — Default shell"
  local zsh_path
  zsh_path="$(command -v zsh)"
  if [ -z "$zsh_path" ]; then
    warn "zsh not found, skipping chsh"
    return
  fi
  # Make sure /etc/shells lists this zsh
  if ! grep -qx "$zsh_path" /etc/shells 2>/dev/null; then
    warn "Adding $zsh_path to /etc/shells (sudo may prompt)"
    echo "$zsh_path" | sudo tee -a /etc/shells >/dev/null || warn "Failed to update /etc/shells"
  fi
  if [ "${SHELL:-}" = "$zsh_path" ]; then
    ok "Default shell already $zsh_path"
  else
    chsh -s "$zsh_path" || warn "chsh failed (you can run it manually)"
    ok "Default shell set to $zsh_path"
  fi
}

# ----------------------------------------------------------------------------
# Final banner
# ----------------------------------------------------------------------------
print_final() {
  cat <<EOF

${BOLD}════════════════════════════════════════${RESET}
  ${GREEN}All done!${RESET} Next steps:

  1. Set the Ghostty font:
     ${BOLD}FiraCode Nerd Font${RESET}

  2. Reload your shell:
     ${BOLD}exec zsh${RESET}

  3. Configure Powerlevel10k:
     ${BOLD}p10k configure${RESET}

  4. Install the Zed CLI:
     Open Zed → Cmd+Shift+P → "install cli"
${BOLD}════════════════════════════════════════${RESET}

EOF
  if [ -d "$BACKUP_DIR" ]; then
    warn "Previous configs backed up to: $BACKUP_DIR"
  fi
}

# ----------------------------------------------------------------------------
# Main
# ----------------------------------------------------------------------------
main() {
  if [ "$LINK_ONLY" = true ]; then
    step "Link-only mode"
    link_configs
    print_final
    return
  fi

  install_homebrew
  install_brewfile
  install_fzf
  install_omz
  install_p10k
  install_zsh_plugins
  install_ghostty_theme
  link_configs
  configure_macos
  set_default_shell
  print_final
}

main "$@"
