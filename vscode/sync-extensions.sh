#!/usr/bin/env bash
set -euo pipefail

export PATH="$PATH:/opt/homebrew/bin"

wanted=$(sort "$(dirname "$0")/extensions.txt")
installed=$(code --list-extensions | tr '[:upper:]' '[:lower:]' | sort)

comm -23 <(echo "$wanted") <(echo "$installed") | while read -r extension; do
  code --install-extension "$extension" </dev/null
done
comm -13 <(echo "$wanted") <(echo "$installed") | while read -r extension; do
  if [ -n "$extension" ]; then
    code --uninstall-extension "$extension" </dev/null
  fi
done
