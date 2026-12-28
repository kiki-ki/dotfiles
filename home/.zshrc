# shellcheck shell=zsh

export PATH="$HOME/.local/bin:$PATH"
# macOS has no XDG default, so tools like pnpm otherwise read ~/Library instead of ~/.config
export XDG_CONFIG_HOME="$HOME/.config"

### Init ###

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -d /opt/homebrew/bin ]; then
  # mise installs formulae here without installing Homebrew itself
  export PATH="/opt/homebrew/bin:$PATH"
fi

if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

eval "$(starship init zsh)"

if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook zsh)"
fi

# sheldon
eval "$(sheldon source)"
autoload -U compinit; compinit

# fzf
export FZF_DEFAULT_OPTS=$(cat <<'EOF'
--height '80%'
--reverse
--border=rounded
--preview '
  if [ -d {} ]; then
    eza --tree --level=2 --git --color=always {}
  else
    bat --color=always --style=numbers,grid --line-range=:500 {}
  fi
'
EOF
)
export FZF_CTRL_R_OPTS="--no-preview"

if command -v fzf >/dev/null 2>&1; then
  . <(fzf --zsh)
fi

# go
if command -v go >/dev/null 2>&1; then
  export PATH="$PATH":"$(go env GOPATH)"/bin
fi

### History ###

export HISTFILE="$HOME/.zsh_history"
export HISTSIZE=100000
export SAVEHIST=100000

setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS

### Functions ###

function _gum_commit() {
  TYPE=$(gum choose "feat" "fix" "chore") || return
  SCOPE=$(gum input --placeholder "scope") || return

  if [ -n "$SCOPE" ]; then
    SCOPE="($SCOPE)"
  fi

  SUMMARY=$(gum input --placeholder "Summary of this change") || return

  if [ -z "$SUMMARY" ]; then
    return 1
  fi

  git commit -m "$TYPE$SCOPE: $SUMMARY"
}

### Aliases ###

# cd
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias .....="cd ../../../.."

if command -v bat >/dev/null 2>&1; then
  alias cat="bat --style=plain --paging=never"
fi

# ls
alias l='eza --git'
alias ll='eza --git --long --header --all'
alias lt='eza --git --tree --level=2'

# git
alias g="git"
alias gc="_gum_commit"
alias gb="git branch"
alias gd="git diff"
alias ga="git add"
alias gf="git fetch"
alias gst="git status"
alias gs="git switch"
alias gco="git checkout"
alias gcp="git cherry-pick"

# ghtkn
alias gha="ghtkn auth"

# docker
alias d="docker"
alias dc="docker compose"

# terraform
alias tf="terraform"

# bundler
alias be="bundle exec"
alias bi="bundle install"
alias bu="bundle update"

# k8s
alias k="kubectl"

### Envs ###

export EDITOR=nvim
export VISUAL=nvim
export PAGER=less
export GHTKN_CLIPBOARD=true

### Final ###

[ -f ~/.zshrc.local ] && . ~/.zshrc.local

