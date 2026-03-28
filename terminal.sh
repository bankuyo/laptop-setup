#!/usr/bin/env zsh

# Exit script if any command fails
set -e

# Helper function to check and install brew formulas (CLI tools)
install_formula() {
  if brew list --formula | grep -q "^$1\$"; then
    echo "✅ $1 is already installed. Skipping."
  else
    echo "⬇️ Installing $1..."
    brew install "$1"
  fi
}

# Helper function to check and install brew casks (GUI apps and fonts)
install_cask() {
  if brew list --cask | grep -q "^$1\$"; then
    echo "✅ $1 is already installed. Skipping."
  else
    echo "⬇️ Installing $1..."
    brew install --cask "$1"
  fi
}

echo "🚀 Starting development environment setup..."

# 1. Verify Homebrew is installed
if ! command -v brew &> /dev/null; then
  echo "❌ Homebrew is not installed. Please install it first by running:"
  echo '   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
  exit 1
fi

echo "🔄 Updating Homebrew..."
brew update

# 2. Install Tools
echo "\n--- Installing Packages ---"

# Fonts require the specific font- cask prefix
install_cask "font-jetbrains-mono"
install_cask "ghostty"
install_formula "neovim"
install_formula "fzf"
install_formula "zoxide"
install_formula "lazygit"

# 3. Configure .zshrc
echo "\n--- Configuring ~/.zshrc ---"
ZSHRC_FILE="$HOME/.zshrc"

# Create .zshrc if it doesn't exist somehow
touch "$ZSHRC_FILE"

# Set up fzf
if ! grep -q 'fzf --zsh' "$ZSHRC_FILE"; then
  echo '\n# fzf integration' >> "$ZSHRC_FILE"
  echo 'eval "$(fzf --zsh)"' >> "$ZSHRC_FILE"
  echo "✅ Added fzf integration to $ZSHRC_FILE"
else
  echo "✅ fzf integration already exists in $ZSHRC_FILE. Skipping."
fi

# Set up zoxide to replace 'cd' with 'z' and 'cdi' with 'zi'
if ! grep -q 'zoxide init zsh --cmd cd' "$ZSHRC_FILE"; then
  echo '\n# zoxide integration (replaces cd and adds cdi)' >> "$ZSHRC_FILE"
  echo 'eval "$(zoxide init zsh --cmd cd)"' >> "$ZSHRC_FILE"
  echo "✅ Added zoxide integration to $ZSHRC_FILE"
else
  echo "✅ zoxide integration already exists in $ZSHRC_FILE. Skipping."
fi

echo "\n🎉 Setup complete! Please restart your terminal or run 'source ~/.zshrc' to apply changes."
