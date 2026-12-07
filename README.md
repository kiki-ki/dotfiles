# dotfiles

kiki-ki's dotfiles for macOS and Ubuntu, managed with [chezmoi](https://www.chezmoi.io/).

## Bootstrap

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b $HOME/.local/bin init --apply kiki-ki
```

## Adding tools

Add CLI tools to [mise](dot_config/mise/config.toml), limited with `os` when only one OS needs them. Use the [Brewfile](dot_config/Brewfile) only for apps and for tools mise cannot install on macOS.

## Machine-local settings

Read if present and not tracked here:

- `~/.zshrc.local`: sourced at the end of `.zshrc`
- `~/.gitconfig_shared`: included from `.gitconfig`

## Claude Code settings

`chezmoi apply` writes each top-level key of [claude-settings.json](.chezmoitemplates/claude-settings.json) into `~/.claude/settings.json`, replacing its whole value, except `enabledPlugins` and `extraKnownMarketplaces`, which are merged so plugins added with `/plugin` on one machine stay. Other keys in `~/.claude/settings.json` are left alone, so a key deleted from claude-settings.json stays there until you remove it by hand.

To add a plugin to every machine, list it in `enabledPlugins` of claude-settings.json, then on each machine:

1. For a plugin from a marketplace in `extraKnownMarketplaces`, such as [kikit](https://github.com/kiki-ki/kikit), run `claude plugin marketplace add <owner>/<repo>` first. The `claude plugin` CLI does not see the marketplace until then.
2. Run `chezmoi apply ~/.claude/settings.json`.
3. Run `/plugin install <plugin>@<marketplace>`.
