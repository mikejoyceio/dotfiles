# Public baseline shared by work and personal computers.
# Homebrew Bundle, formulae, casks, and services are built into Homebrew.

tap "y3owk1n/tap"

# Required by this dotfiles repository.
brew "chezmoi"
brew "cliclick"

brew "mas"
brew "git"
brew "gh"
brew "node"
brew "nvm"

brew "tmux"
brew "ripgrep"
brew "tlrc"
brew "tree"
brew "ollama"

cask "tailscale-app"
cask "termius"
cask "ghostty"
cask "herdr-app"
cask "neru"
cask "docker-desktop"
cask "stats"
cask "keyclu"
cask "choosy"
cask "ngrok"
cask "proxyman"
cask "excalidrawz"
cask "firefox"
cask "google-chrome"
cask "gimp"

# Homebrew disabled VIA after it failed Gatekeeper. Skip it until re-enabled.
require "json"
via_info = `#{HOMEBREW_BREW_FILE} info --cask --json=v2 via 2>/dev/null`
cask "via" if $?.success? && JSON.parse(via_info).dig("casks", 0, "disabled") == false
