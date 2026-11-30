#!/bin/bash
# shellcheck shell=bash

# local bin setting
LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN"
export PATH="$LOCAL_BIN:$PATH"

if ! sudo -v; then
  echo "sudo access required."
  exit 1
else
  echo "🚀 start: setup for ubuntu..."

  ARCH=$(uname -m)

  if ! { sudo apt-get update && sudo apt-get install -y \
    build-essential \
    curl \
    file \
    git \
    gpg \
    grep \
    less \
    lsof \
    procps \
    unzip \
    vim \
    zsh; }; then
    echo "⚠️ apt-get failed; continuing with the rest of the setup" >&2
  fi

  # mise
  # Checks the path, not PATH, so an apt-installed /usr/bin/mise does not block the move to $HOME.
  if [ ! -x "$LOCAL_BIN/mise" ]; then
    curl --proto '=https' --tlsv1.2 -fsSL https://mise.run | MISE_INSTALL_PATH="$LOCAL_BIN/mise" sh
  fi
  export PATH="$HOME/.local/share/mise/shims:$PATH"
  mise install

  # shell
  if command -v zsh >/dev/null 2>&1; then
    if [ "$SHELL" != "$(command -v zsh)" ]; then
       sudo chsh -s "$(command -v zsh)" "$(whoami)"
    fi
  fi

  # eza
  if ! command -v eza >/dev/null 2>&1; then
    curl --proto '=https' --tlsv1.2 -fL "https://github.com/eza-community/eza/releases/latest/download/eza_$ARCH-unknown-linux-gnu.tar.gz" | tar xz -C "$LOCAL_BIN"
    chmod +x "$LOCAL_BIN/eza"
  fi

  # claude code
  if ! command -v claude >/dev/null 2>&1; then
    curl --proto '=https' --tlsv1.2 -fsSL https://claude.ai/install.sh | env DOWNLOAD_DIR="$LOCAL_BIN" bash
  fi

  echo "✅ completed: setup for ubuntu"
fi
