# shellcheck shell=bash

step() { printf '\n● %s\n' "$1"; }

setup_common() {
  export PATH="$HOME/.local/bin:$PATH"

  step "mise"
  # Checks the path, not PATH, so an apt-installed /usr/bin/mise does not block the move to $HOME.
  if [ ! -x "$HOME/.local/bin/mise" ]; then
    curl --proto '=https' --tlsv1.2 -fsSL https://mise.run | sh
  fi
  # An older mise rewrites mise.lock into its own format on every install
  mise self-update --yes
  mise install

  step "Claude Code"
  if ! command -v claude >/dev/null 2>&1; then
    curl --proto '=https' --tlsv1.2 -fsSL https://claude.ai/install.sh | bash
  fi

  step "Login shell"
  if zsh_path=$(command -v zsh) && [ "$SHELL" != "$zsh_path" ]; then
    sudo chsh -s "$zsh_path" "$(whoami)"
  fi
}
