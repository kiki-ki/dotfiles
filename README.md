# dotfiles

kiki-ki's dotfiles for macOS and Ubuntu, managed with [mise](https://mise.jdx.dev/).

## Bootstrap

```sh
curl -fsSL https://mise.run | sh
~/.local/bin/mise bootstrap --from https://github.com/kiki-ki/dotfiles.git --from-dir ~/.dotfiles --config-dir home/.config/mise
```

If it stops because files already exist, back them up and add `--force-dotfiles`.

## Changing dotfiles

`home/` mirrors `$HOME`. Edit files there, then copy them into place:

```sh
mise dot diff
mise dot apply           # --prune also removes files deleted from home/
```

`~/.config/mise` and `~/.config/nvim` are symlinks instead, so that what `mise use -g` and `:Lazy update` write lands in this repository.

## Adding tools and packages

Add them to the file for the OS that needs them, then run `mise bootstrap`:

- Both: [config.toml](home/.config/mise/config.toml)
- macOS: [config.macos.toml](home/.config/mise/config.macos.toml)
- Linux: [config.linux.toml](home/.config/mise/config.linux.toml)

Prefer `[tools]`. Use `[bootstrap.packages]` for apps and for what mise cannot install as a tool. VS Code extensions go in [extensions.txt](vscode/extensions.txt).

## Machine-local settings

- zsh: put them in `~/.zshrc.local`.
- Claude Code: add plugins with `/plugin`. `mise dot apply` overwrites only the keys in [settings.json](home/.claude/settings.json).
- ghtkn: on a work machine, add the work app at the top of `~/.config/ghtkn/ghtkn.yaml`. mise never overwrites this file. For personal repositories there, run `gha kiki-ki/write` and set `GHTKN_APP=kiki-ki/write`.

## GitHub authentication

git and `gh` use [ghtkn](https://github.com/suzuki-shunsuke/ghtkn) tokens, which expire after 8 hours. Run `gha` to renew them.

## Adding a Claude Code plugin to every machine

List it in `enabledPlugins` of [settings.json](home/.claude/settings.json), then on each machine:

1. If its marketplace is new to the machine, run `claude plugin marketplace add <owner>/<repo>`.
2. Run `mise dot apply`.
3. Run `/plugin install <plugin>@<marketplace>`.
