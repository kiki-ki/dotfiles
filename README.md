# dotfiles

kiki-ki's dotfiles for macOS and Ubuntu, managed with [mise](https://mise.jdx.dev/).

## Bootstrap

```sh
curl -fsSL https://mise.run | sh
~/.local/bin/mise bootstrap --from https://github.com/kiki-ki/dotfiles.git --from-dir ~/.dotfiles --config-dir home/.config/mise
```

The checkout must be at `~/.dotfiles`. If files already exist where links go, bootstrap stops and lists them. Back them up, then add `--force-dotfiles`.

## Daily use

`home/` mirrors `$HOME`. Its files are copied into place, so a change takes effect only after an apply:

```sh
mise dot diff            # show what would change
mise dot apply           # copy the files
mise dot apply --prune   # also remove files deleted from this repository
mise bootstrap           # apply everything, including packages and macOS settings
```

`~/.config/mise` and `~/.config/nvim` are links into the checkout instead, because `mise use -g` and `:Lazy update` write files there that belong in this repository. Switching branches in `~/.dotfiles` therefore changes them at once.

`vscode/` is copied to VS Code's user directory on macOS.

## Adding tools

Choose the file by where the tool is needed:

- Both OSes: [config.toml](home/.config/mise/config.toml)
- macOS only: [config.macos.toml](home/.config/mise/config.macos.toml)
- Ubuntu only: [config.linux.toml](home/.config/mise/config.linux.toml)

Add CLI tools under `[tools]`. Use `[bootstrap.packages]` only for apps and for what mise cannot install as a tool on that OS, such as eza on macOS.

## Machine-local settings

`.zshrc` sources `~/.zshrc.local` at the end if it exists. It is not tracked here.

## GitHub authentication

git and `gh` use tokens from [ghtkn](https://github.com/suzuki-shunsuke/ghtkn), which expire after 8 hours. Run `gha` to authenticate again. `gh` runs through [a wrapper script](home/.local/bin/gh) on `PATH`, so that programs not started from zsh, such as Claude Code, get the token too.

mise creates `~/.config/ghtkn/ghtkn.yaml` only when it is missing. On a work machine, add the work app at the top of the file by hand, so that it stays out of this public repository. `gha` and `gh` then use the work app, so run `gha kiki-ki/write` and set `GHTKN_APP=kiki-ki/write` to work on personal repositories there.

## Claude Code settings

`mise dot apply` sets the keys in [settings.json](home/.claude/settings.json) in `~/.claude/settings.json`. Arrays such as `permissions.allow` are replaced as a whole. Keys that only the live file has are left alone, so plugins added with `/plugin` on one machine stay, and a key deleted from this repository stays there until you remove it by hand.

To add a plugin to every machine, list it in `enabledPlugins` of settings.json, then on each machine:

1. For a plugin from a marketplace in `extraKnownMarketplaces`, such as [kikit](https://github.com/kiki-ki/kikit), run `claude plugin marketplace add <owner>/<repo>` first. The `claude plugin` CLI does not see the marketplace until then.
2. Run `mise dot apply`.
3. Run `/plugin install <plugin>@<marketplace>`.
