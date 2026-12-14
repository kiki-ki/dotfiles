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

git and `gh` get tokens from [ghtkn](https://github.com/suzuki-shunsuke/ghtkn). git rewrites GitHub SSH URLs to HTTPS, so every push goes through ghtkn. A token expires after 8 hours, and git and `gh` fail until you run `gha`, which authenticates every app in `~/.config/ghtkn/ghtkn.yaml`.

chezmoi creates `ghtkn.yaml` with the personal app only and does not overwrite it later. On a work machine, add the work org's app at the top of the file by hand. The first app is the default, and `gh` uses it unless `GHTKN_APP` names another app. Keep work settings out of this repository, because it is public.

On a personal machine, remove the credentials that ghtkn replaces, because they can reach the work org:

1. Run `gh auth logout`.
2. Run `printf 'protocol=https\nhost=github.com\n\n' | git credential-osxkeychain erase` on macOS.
3. Delete the machine's SSH key in the GitHub settings under SSH and GPG keys.

## Claude Code settings

`chezmoi apply` writes each top-level key of [claude-settings.json](.chezmoitemplates/claude-settings.json) into `~/.claude/settings.json` and replaces its whole value. `enabledPlugins` and `extraKnownMarketplaces` are merged instead, so plugins added with `/plugin` on one machine stay. Other keys in `~/.claude/settings.json` are left alone, so a key deleted from claude-settings.json stays there until you remove it by hand.

To add a plugin to every machine, list it in `enabledPlugins` of claude-settings.json, then on each machine:

1. For a plugin from a marketplace in `extraKnownMarketplaces`, such as [kikit](https://github.com/kiki-ki/kikit), run `claude plugin marketplace add <owner>/<repo>` first. The `claude plugin` CLI does not see the marketplace until then.
2. Run `chezmoi apply ~/.claude/settings.json`.
3. Run `/plugin install <plugin>@<marketplace>`.
