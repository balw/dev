# dev

My macOS dev environment: dotfiles plus `balw`, a CLI that installs and manages them.

## Commands

| Command | What it does |
| --- | --- |
| `balw install` | Install Homebrew if needed, `brew bundle` from `packages/bundle`, then run every script in `installs/` |
| `balw install <filter>` | Only run `installs/` scripts matching `<filter>` (skips the Brewfile) |
| `balw configs` | Symlink `.zshrc` and `.config/*`, copy Claude Code, OpenCode and herdr configs, link skills, install plugins, set up herdr and rtk hooks |
| `balw package add <name> [brew\|cask]` | Install and add to `packages/bundle` (default: `brew`) |
| `balw package remove <name>` | Remove from `packages/bundle`; asks before uninstalling |
| `balw package list` | Every listed package with install status |
| `balw package update` | `brew update`, then install and upgrade everything listed |
| `balw package check` | Listed packages that aren't installed |
| `balw skills link` | Symlink each `skills/<name>` into `~/.claude/skills/<name>` |
| `balw skills add <source> <skill>...` | Fetch third-party skills into `skills/` and lock them |
| `balw skills update [name...]` | Refresh locked skills |
| `balw skills remove <name>` | Delete a skill from `skills/` and the lockfile |
| `balw skills list` | Locked skills with their source, plus local ones |
| `balw plugins add <source> <plugin>` | Add a Claude Code marketplace, install the plugin, and record both in `claude/settings.json` |
| `balw plugins remove <plugin>` | Uninstall and remove from `claude/settings.json` |
| `balw plugins list` | Plugins in `claude/settings.json` with install status |
| `balw plugins sync` | Add missing marketplaces and install missing plugins, and deploy the OpenCode config (run by `balw configs`) |
| `balw plugins add --opencode <package>` | Add an OpenCode plugin to `opencode/opencode.json` and deploy it (`remove`, `list` and `sync` take `--opencode` too) |
| `balw doctor` | Read-only check of packages, skills, plugins and deployed configs |

Every command takes `--dry` to show what it would do without doing it.

`balw` lives in `bin/`, which `.zshrc` puts on `PATH`, so it runs from any directory. It follows symlinks to find the repo, so you can also link it somewhere else on your `PATH`.

## Setup on a new Mac

Clone into `~/dev` (the zsh config expects zinit at `~/dev/zinit`):

```sh
git clone git@github.com:balw/dev.git ~/dev
~/dev/bin/balw install
~/dev/bin/balw configs
```

`balw` isn't on `PATH` until the new `.zshrc` is loaded, hence the full path. Run `install` first so everything (including Stow, herdr and Node) is installed before configs are deployed. Then open a new terminal.

## Packages

Brew formulas and casks live in `packages/bundle`, a Brewfile that `balw package` keeps sorted:

```sh
balw package add ripgrep          # brew install + add to packages/bundle
balw package add docker cask      # a cask
balw package remove docker        # remove from the list; asks before uninstalling
balw package list                 # every package with install status
balw package update               # brew update, install and upgrade everything listed
balw package check                # what's listed but not installed
```

`--dry` works on all of them. `installs/` is for anything that isn't a plain brew package (curl installers etc.).

## What's included

| Tool | Install | Config |
| --- | --- | --- |
| zsh + zinit | — | `.config/.zshrc` → `~/.zshrc` (symlink) |
| Starship | `packages/bundle` | `.config/starship.toml` |
| tmux | `packages/bundle` | `.config/tmux/` |
| Ghostty | `packages/bundle` | `.config/ghostty/` |
| AeroSpace | `packages/bundle` | `.config/aerospace/` |
| Claude Code | `packages/bundle` | `claude/` → `~/.claude/` (see below) |
| herdr | `packages/bundle` | `herdr/config.toml` → `~/.config/herdr/config.toml` |
| rtk | `packages/bundle` | — (set up by `balw configs`) |
| Plannotator | `installs/plannotator` (binary), `balw plugins` (Claude Code plugin) | — |
| Node (LTS, via fnm; needed by `balw skills`) | `installs/node` | — |
| fnm, Stow, Composer, Obsidian, Raycast, Nerd Font | `packages/bundle` | — |

## Checking the setup

`balw doctor` is read-only. It checks that everything in `packages/bundle` is installed, that skills are linked and the lockfile matches `skills/`, that plugins in `claude/settings.json` are installed (and flags installed ones that aren't listed), that `.zshrc` and `.config/*` are symlinks into the repo, and that copied configs match it (`settings.json` is compared ignoring hooks, since herdr and rtk add those). It exits 1 on a failure and prints warnings for drift. Run it before `balw configs` to see what would be overwritten.

## Making changes

`~/.zshrc` and everything from `.config/` are symlinks into this repo, so editing either side is the same edit. The Claude Code and herdr configs are copies: edit them here and run `balw configs`.

- **New brew package:** `balw package add <name> [cask]`.
- **New non-brew tool:** add an executable script to `installs/` (`chmod +x`).
- **New config folder:** add it under `.config/` and `balw configs` stows it automatically.

`balw configs` replaces any real file or folder in `~/.config` that has a match in `.config/` with a symlink, so anything in that copy that isn't in the repo is lost. Run `balw doctor` first to spot copies.

## Agent instructions and subagents

`agents/AGENTS.md` holds my global instructions for coding agents, kept tool-neutral. Claude Code only reads `~/.claude/CLAUDE.md` globally, so `claude/CLAUDE.md` imports it with `@AGENTS.md` (plus `@RTK.md` for rtk).

(The `AGENTS.md` in the repo root is different: it describes this repo for agents working on it.)

Subagents live in `claude/agents/`. `verify` runs tests, builds and lint checks without editing code, using Haiku 5.5.

## Claude Code and rtk

[rtk](https://github.com/rtk-ai/rtk) cuts the tokens Claude spends on Bash commands by rewriting them (e.g. `git status` → `rtk git status`) to return shorter output.

`balw configs` runs `rtk init -g --auto-patch`, which adds a hook to `~/.claude/settings.json` and writes `~/.claude/RTK.md` (referenced from `~/.claude/CLAUDE.md`). Restart Claude Code afterwards. `rtk gain` shows how many tokens it has saved.

It only affects Bash commands, not Claude's built-in Read, Grep and Glob tools.

## Claude Code skills

My own skills live in `skills/<name>/SKILL.md`, one folder each. `balw skills link` (run by `balw configs`) symlinks each one into `~/.claude/skills/<name>`, so edits are live without rerunning anything.

It only manages links that point into this repo. If `~/.claude/skills/<name>` is already a real directory or links somewhere else, it's reported and left alone. Links whose skill folder was deleted from the repo are removed.

Third-party skills are fetched with the [skills CLI](https://github.com/vercel-labs/skills) (`npx skills`) and tracked in `skills/.skill-lock.json`:

```sh
balw skills add mattpocock/skills handoff   # fetch into skills/, lock, and link
balw skills update [name...]                # refresh locked skills, then review and commit the diff
balw skills remove handoff                  # delete from skills/ and the lockfile
balw skills list                            # locked skills with their source, plus local ones
```

The CLI runs in a scratch `$HOME` and only the results are copied into `skills/`. Left alone it would replace the symlinks in `~/.claude/skills` with its own. This needs `npx` and `jq`; `installs/node` sets up Node via fnm during `balw install`.

## Claude Code plugins

Plugins are listed in `claude/settings.json`, using Claude Code's own settings: `extraKnownMarketplaces` says where they come from and `enabledPlugins` (`"plugin@marketplace": true`) says which to install. Claude Code doesn't install plugins from those settings by itself, so `balw plugins sync` (run by `balw configs`) adds any missing marketplace and installs any missing plugin with the `claude` CLI. It skips what's already there, so it's safe to rerun.

```sh
balw plugins add backnotprop/plannotator plannotator   # add the marketplace, install, record in claude/settings.json
balw plugins add claude-plugins-official hookify       # from a marketplace Claude Code already knows
balw plugins remove plannotator                        # uninstall; also drops the marketplace if nothing else uses it
balw plugins list                                      # ✓ installed, ✗ missing, ! installed but not listed
```

`add` and `remove` edit `claude/settings.json`, so commit it afterwards. If you install a plugin from inside Claude Code instead, `balw doctor` flags it; add it with `balw plugins add` or it's turned off by the next `balw configs`.

Plannotator has two parts. Its binary comes from `installs/plannotator` (rerun `balw install plannotator` to update it; the installer also updates the plugin). The Claude Code plugin is in `claude/settings.json` like any other.

## Claude Code and herdr

`balw configs` copies `claude/settings.json`, `claude/statusline-command.sh` (the status line script it points to), `claude/CLAUDE.md`, `agents/AGENTS.md` and `claude/agents/*.md` into `~/.claude/`, then runs `herdr integration install claude`, which lets herdr track Claude sessions running in its panes.

The hook isn't stored in `claude/settings.json` because it contains a path specific to the machine. It's added back every time `balw configs` runs, along with rtk's hook, so your live `settings.json` will have more entries than the repo copy.

If you change a setting inside Claude Code (e.g. with `/config`), copy it into `claude/settings.json` too, or the next `balw configs` will undo it.

## OpenCode

OpenCode is the backup harness for non-Anthropic models, so it mirrors Claude Code only where that is cheap. `opencode/` is copied into `~/.config/opencode/` by `balw configs` (files only, since the directory also holds `service.json`):

| Repo | Deployed |
| --- | --- |
| `opencode/opencode.json` | `opencode.json` (its `plugins` array is managed by `balw plugins ... --opencode`) |
| `opencode/cli.json` | `cli.json` (theme) |
| `agents/AGENTS.md` | `AGENTS.md` (the same global instructions Claude imports) |
| `opencode/agents/` | `agents/` (`verify`) |
| `opencode/plugins/` | `plugins/` (`rtk.ts`) |

Skills need nothing extra: OpenCode reads `~/.claude/skills`, so everything `balw skills link` links is shared. Claude plugins and OpenCode plugins are separate formats, hence the separate list. OpenCode installs packages from `opencode.json` itself on its next start.

`opencode/plugins/rtk.ts` is the rtk hook for OpenCode V2. `rtk init --opencode` writes a V1 plugin that does not run in V2, so this one calls `rtk rewrite` from a shell hook instead.
