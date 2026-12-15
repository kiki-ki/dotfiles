# dotfiles

kiki-ki's dotfiles for macOS and Ubuntu, managed with [chezmoi](https://www.chezmoi.io/).

## Bootstrap

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b $HOME/.local/bin init --apply kiki-ki
```

## Adding tools

Add CLI tools to [mise](dot_config/mise/config.toml), limited with `os` when only one OS needs them. Use the [Brewfile](dot_config/Brewfile) only for apps and for tools mise cannot install on macOS.

## Machine-local settings

`.zshrc` sources `~/.zshrc.local` at the end if it exists. It is not tracked here.

## GitHub authentication

git and `gh` use tokens from [ghtkn](https://github.com/suzuki-shunsuke/ghtkn), which expire after 8 hours. Run `gha` to authenticate again. `gh` is wrapped by [a script](dot_local/bin/executable_gh) on `PATH`, not a shell function, so that programs outside the shell, such as Claude Code, get the token too.

chezmoi creates `~/.config/ghtkn/ghtkn.yaml` only when it is missing. On a work machine, add the work app at the top of the file by hand, so that it stays out of this public repository. `gha` and `gh` then use the work app, so run `gha kiki-ki/write` and set `GHTKN_APP=kiki-ki/write` to work on personal repositories there.

## Claude Code settings

`chezmoi apply` writes each top-level key of [claude-settings.json](.chezmoitemplates/claude-settings.json) into `~/.claude/settings.json` and replaces its whole value. `enabledPlugins` and `extraKnownMarketplaces` are merged instead, so plugins added with `/plugin` on one machine stay. Other keys in `~/.claude/settings.json` are left alone, so a key deleted from claude-settings.json stays there until you remove it by hand.

To add a plugin to every machine, list it in `enabledPlugins` of claude-settings.json, then on each machine:

1. For a plugin from a marketplace in `extraKnownMarketplaces`, such as [kikit](https://github.com/kiki-ki/kikit), run `claude plugin marketplace add <owner>/<repo>` first. The `claude plugin` CLI does not see the marketplace until then.
2. Run `chezmoi apply ~/.claude/settings.json`.
3. Run `/plugin install <plugin>@<marketplace>`.
