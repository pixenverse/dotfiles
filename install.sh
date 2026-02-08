#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[+]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[x]${NC} $1"; }

link_file() {
  local src="$1" dst="$2"
  if [ -L "$dst" ]; then
    rm "$dst"
  elif [ -f "$dst" ] || [ -d "$dst" ]; then
    warn "Backing up existing $dst -> ${dst}.backup"
    mv "$dst" "${dst}.backup"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  info "Linked $dst -> $src"
}

echo ""
echo "================================================"
echo "  Isen's Dotfiles Installer"
echo "================================================"
echo ""

# -----------------------------------------------------------
# 1. Homebrew
# -----------------------------------------------------------
if ! command -v brew &>/dev/null; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  info "Homebrew already installed"
fi

# -----------------------------------------------------------
# 2. Brew packages
# -----------------------------------------------------------
info "Installing Homebrew packages from Brewfile..."
brew bundle --file="$DOTFILES_DIR/Brewfile" --no-lock || warn "Some brew packages failed (check output above)"

# -----------------------------------------------------------
# 3. Oh My Zsh
# -----------------------------------------------------------
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  info "Installing Oh My Zsh..."
  RUNZSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
  info "Oh My Zsh already installed"
fi

# -----------------------------------------------------------
# 4. Shell config
# -----------------------------------------------------------
info "Linking shell configs..."
link_file "$DOTFILES_DIR/zsh/.zshrc"    "$HOME/.zshrc"
link_file "$DOTFILES_DIR/zsh/.zprofile" "$HOME/.zprofile"

# -----------------------------------------------------------
# 5. Git config
# -----------------------------------------------------------
info "Linking git configs..."
link_file "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"
link_file "$DOTFILES_DIR/git/.gitignore" "$HOME/.gitignore"

# -----------------------------------------------------------
# 6. Neovim
# -----------------------------------------------------------
info "Linking Neovim config..."
link_file "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"

# -----------------------------------------------------------
# 7. GitHub CLI
# -----------------------------------------------------------
info "Linking GitHub CLI config..."
mkdir -p "$HOME/.config/gh"
link_file "$DOTFILES_DIR/gh/config.yml" "$HOME/.config/gh/config.yml"

# -----------------------------------------------------------
# 8. iTerm2 preferences
# -----------------------------------------------------------
if [ -d "/Applications/iTerm.app" ]; then
  info "Importing iTerm2 preferences..."
  # Replace CHANGEME placeholder with current user's home directory
  sed "s|/Users/CHANGEME|$HOME|g" "$DOTFILES_DIR/iterm/com.googlecode.iterm2.plist" \
    > /tmp/iterm2-prefs.plist
  defaults import com.googlecode.iterm2 /tmp/iterm2-prefs.plist
  rm /tmp/iterm2-prefs.plist
  info "iTerm2 preferences imported (restart iTerm2 to apply)"
else
  warn "iTerm2 not found - skipping preferences import"
fi

# -----------------------------------------------------------
# 9. iTerm2 layout script
# -----------------------------------------------------------
ITERM_SCRIPTS_DIR="$HOME/Library/Application Support/iTerm2/Scripts/AutoLaunch"
if [ -d "$HOME/Library/Application Support/iTerm2" ] || [ -d "/Applications/iTerm.app" ]; then
  info "Linking iTerm2 layout script..."
  mkdir -p "$ITERM_SCRIPTS_DIR"
  link_file "$DOTFILES_DIR/iterm/layout.py" "$ITERM_SCRIPTS_DIR/layout.py"
else
  warn "iTerm2 not found - skipping layout script (install iTerm2 first, then re-run)"
fi

# -----------------------------------------------------------
# 10. iTerm2 themes
# -----------------------------------------------------------
if [ -d "/Applications/iTerm.app" ]; then
  info "Installing iTerm2 color themes..."
  for theme in "$DOTFILES_DIR"/iterm/themes/*.itermcolors; do
    if [ -f "$theme" ]; then
      open "$theme"
      info "  Imported $(basename "$theme")"
      sleep 1
    fi
  done
  warn "Theme files opened in iTerm2 - accept the import prompts"
else
  warn "iTerm2 not installed - skipping theme import"
fi

# -----------------------------------------------------------
# 11. Neovim plugins (first launch)
# -----------------------------------------------------------
info "Installing Neovim plugins (this may take a moment)..."
nvim --headless "+Lazy! sync" +qa 2>/dev/null || warn "Neovim plugin sync had issues (will resolve on first open)"

# -----------------------------------------------------------
# Done
# -----------------------------------------------------------
echo ""
echo "================================================"
info "All done! Restart your terminal or run: source ~/.zshrc"
echo "================================================"
echo ""
echo "Post-install notes:"
echo "  - Open Neovim to let Mason install LSP servers: nvim"
echo "  - iTerm2: Set your preferred Nordic Dusk theme in"
echo "    Preferences > Profiles > Colors > Color Presets"
echo "  - Run 'gh auth login' to authenticate GitHub CLI"
echo "  - Set your git identity:"
echo "      git config --global user.name \"Your Name\""
echo "      git config --global user.email \"your@email.com\""
echo ""
