# dotfiles

kiki-ki's dotfiles for macOS and Ubuntu, managed with [mise](https://mise.jdx.dev/).

## Bootstrap

On a new Mac, run `xcode-select --install` first, because cloning needs git.

```sh
curl -fsSL https://mise.run | sh
~/.local/bin/mise bootstrap --from https://github.com/kiki-ki/dotfiles.git --from-dir ~/.dotfiles --config-dir home/.config/mise
```

If it stops because files already exist, back them up and add `--force-dotfiles`.

## Updating a machine

```sh
mise -C ~ bootstrap --update --self-update
```

This updates mise, pulls this repository, then applies dotfiles, packages, and settings. In zsh, `dotup` does the same.

## Changing dotfiles

`home/` mirrors `$HOME`. Change files here, not in `$HOME`: `mise bootstrap` copies them there. These work differently:

- `~/.config/mise` is a symlink into this repository, because `--update` finds the repository through it. [.gitignore](.gitignore) lists the only files to commit from it.
- `~/.claude/settings.json` gets only the keys in this repository, because Claude Code writes to it too.
- `lazy-lock.json` is not copied. `:Lazy update` writes to the one in `~/.dotfiles`, so commit it there.

## Adding tools and packages

Add them to the file for the OS that needs them, then run `mise bootstrap`:

- Both: [config.toml](home/.config/mise/config.toml)
- macOS: [config.macos.toml](home/.config/mise/config.macos.toml)
- Linux: [config.linux.toml](home/.config/mise/config.linux.toml)

Prefer `[tools]`. Use `[bootstrap.packages]` for apps and for what mise cannot install as a tool. VS Code extensions go in [extensions.txt](vscode/extensions.txt).

## Machine-local settings

- zsh: put them in `~/.zshrc.local`.
- Claude Code: add plugins with `/plugin`.
- ghtkn: on a work machine, add the work app at the top of `~/.config/ghtkn/ghtkn.yaml`. mise never overwrites this file. For personal repositories there, run `gha kiki-ki/write` and set `GHTKN_APP=kiki-ki/write`.

## GitHub authentication

git and `gh` use [ghtkn](https://github.com/suzuki-shunsuke/ghtkn) tokens, which expire after 8 hours. Run `gha` to renew them.

## Adding a Claude Code plugin to every machine

List it in `enabledPlugins` of [settings.json](home/.claude/settings.json), then on each machine:

1. If its marketplace is new to the machine, run `claude plugin marketplace add <owner>/<repo>`.
2. Run `mise dot apply`.
3. Run `/plugin install <plugin>@<marketplace>`.
