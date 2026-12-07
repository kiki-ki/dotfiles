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

[claude-settings.json](.chezmoitemplates/claude-settings.json) holds only the settings every machine shares. `chezmoi apply` merges it into `~/.claude/settings.json`:

- Each key in it replaces the same key in `~/.claude/settings.json`, including everything nested under it.
- `enabledPlugins` and `extraKnownMarketplaces` are the exceptions: they are merged, so plugins and marketplaces added with `/plugin` on one machine stay.
- Top-level keys that are not in claude-settings.json stay. A key deleted from claude-settings.json therefore stays in `~/.claude/settings.json` until you remove it there.

To add a plugin to every machine, list it in `enabledPlugins` of claude-settings.json, then on each machine:

1. If the plugin comes from a marketplace in `extraKnownMarketplaces`, such as [kikit](https://github.com/kiki-ki/kikit), run `claude plugin marketplace add <owner>/<repo>`. The `claude plugin` CLI does not see the marketplace until then.
2. Run `chezmoi apply ~/.claude/settings.json`.
3. Run `/plugin install <plugin>@<marketplace>`.
