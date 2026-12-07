# shellcheck shell=bash

sudo -v

step "apt"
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
  echo "warning: apt-get failed; continuing" >&2
fi

setup_common
