# shellcheck shell=bash

step "Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
brew update
# Reruns whenever the Brewfile or mise config changes, and upgrades can mean hours of source builds
brew bundle install --no-upgrade --file="$HOME/.config/Brewfile"

setup_common

step "VS Code"
vscode_dir="$HOME/Library/Application Support/Code/User"
mkdir -p "$vscode_dir"
cat "$HOME/.config/vscode/settings.json" > "$vscode_dir/settings.json"
cat "$HOME/.config/vscode/keybindings.json" > "$vscode_dir/keybindings.json"
# Extensions are declared in the Brewfile; --vscode leaves unlisted formulae and casks alone
brew bundle cleanup --vscode --force --file="$HOME/.config/Brewfile"

step "macOS defaults"
chflags nohidden ~/Library
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write -g ApplePressAndHoldEnabled -bool false
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder ShowPathbar -bool true
