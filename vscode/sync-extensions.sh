#!/usr/bin/env bash
set -euo pipefail

export PATH="$PATH:/opt/homebrew/bin"

normalize() { tr '[:upper:]' '[:lower:]' | sort; }

wanted=$(normalize <"$(dirname "$0")/extensions.txt")
installed=$(code --list-extensions | normalize)

comm -23 <(echo "$wanted") <(echo "$installed") | xargs -n 1 code --install-extension
comm -13 <(echo "$wanted") <(echo "$installed") | xargs -n 1 code --uninstall-extension
