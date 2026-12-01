# dev

My macOS dev environment: install scripts and dotfiles.

## Setup on a new Mac

Clone into `~/dev` (the zsh config expects zinit at `~/dev/zinit`):

```sh
git clone git@github.com:balw/dev.git ~/dev
cd ~/dev
./install-pkgs
./update-configs
```

Run `install-pkgs` first so everything (including herdr) is installed before configs are copied. Then open a new terminal.

## Scripts

- `./install-pkgs` installs Homebrew if needed, runs `brew bundle` on `packages/bundle`, then runs every script in `installs/`.
  - `./install-pkgs plannotator` only runs scripts matching `plannotator` (and skips the Brewfile).
- `./balw package ...` manages the Brewfile (see below).
- `./update-configs` copies the configs in this repo onto the machine.

Both take `--dry` to show what they would do without doing it.

## Packages

Brew formulas and casks live in `packages/bundle`, a Brewfile that `balw package` keeps sorted:

```sh
./balw package add ripgrep          # brew install + add to packages/bundle
./balw package add docker cask      # a cask
./balw package remove docker        # remove from the list; asks before uninstalling
./balw package list                 # every package with install status
./balw package update               # brew update, install and upgrade everything listed
./balw package check                # what's listed but not installed
```

`--dry` works on all of them. `installs/` is for anything that isn't a plain brew package (curl installers etc.).

## What's included

| Tool | Install | Config |
| --- | --- | --- |
| zsh + zinit | — | `.config/.zshrc` → `~/.zshrc` |
| Starship | `packages/bundle` | `.config/starship.toml` |
| tmux | `packages/bundle` | `.config/tmux/` |
| Ghostty | `packages/bundle` | `.config/ghostty/` |
| AeroSpace | `packages/bundle` | `.config/aerospace/` |
| Claude Code | `packages/bundle` | `claude/` → `~/.claude/` (see below) |
| opencode | `installs/opencode` | `opencode/` → `~/.config/opencode/` |
| herdr | `packages/bundle` | `herdr/config.toml` → `~/.config/herdr/config.toml` |
| rtk | `packages/bundle` | — (set up by `update-configs`) |
| Plannotator | `installs/plannotator` | — |
| fnm, Composer, Obsidian, Raycast, Nerd Font | `packages/bundle` | — |

## Checking the setup

`./balw doctor` is read-only. It checks that everything in `packages/bundle` is installed, that skills are linked and the lockfile matches `skills/`, and that deployed configs match the repo (`settings.json` is compared ignoring hooks, since herdr and rtk add those). It exits 1 on a failure and prints warnings for drift. Run it before `update-configs` to see what would be overwritten.

## Making changes

Edit files in this repo, then run `./update-configs`. Don't edit the copies in `~/.config` directly — they get overwritten.

- **New brew package:** `./balw package add <name> [cask]`.
- **New non-brew tool:** add an executable script to `installs/` (`chmod +x`).
- **New config folder:** add it under `.config/` and it gets copied automatically.

`update-configs` replaces each folder in `~/.config` that has a matching folder in `.config/`, so anything not in the repo is lost.

## Agent instructions and subagents

`agents/AGENTS.md` holds my global instructions for coding agents. Claude Code and opencode both use it:

- opencode reads it directly as `~/.config/opencode/AGENTS.md`.
- Claude Code only reads `~/.claude/CLAUDE.md` globally, so `claude/CLAUDE.md` imports it with `@AGENTS.md` (plus `@RTK.md` for rtk).

(The `AGENTS.md` in the repo root is different: it describes this repo for agents working on it.)

Subagents live in `claude/agents/` and `opencode/agents/`. The two tools use different file formats, so each agent has a copy per tool with the same instructions. `verify` runs tests, builds and lint checks without editing code; Claude's copy uses Haiku 5.5.

## Claude Code and rtk

[rtk](https://github.com/rtk-ai/rtk) cuts the tokens Claude spends on Bash commands by rewriting them (e.g. `git status` → `rtk git status`) to return shorter output.

`update-configs` runs `rtk init -g --auto-patch`, which adds a hook to `~/.claude/settings.json` and writes `~/.claude/RTK.md` (referenced from `~/.claude/CLAUDE.md`). Restart Claude Code afterwards. `rtk gain` shows how many tokens it has saved.

It only affects Bash commands, not Claude's built-in Read, Grep and Glob tools.

opencode gets rtk's plugin (`rtk init -g --opencode`) and reads the same `RTK.md` through `instructions` in `opencode/opencode.json`.

## Claude Code skills

My own skills live in `skills/<name>/SKILL.md`, one folder each. `./balw skills link` (run by `update-configs`) symlinks each one into `~/.claude/skills/<name>`, so edits are live without rerunning anything.

It only manages links that point into this repo. If `~/.claude/skills/<name>` is already a real directory or links somewhere else, it's reported and left alone. Links whose skill folder was deleted from the repo are removed.

Third-party skills are fetched with the [skills CLI](https://github.com/vercel-labs/skills) (`npx skills`) and tracked in `skills/.skill-lock.json`:

```sh
./balw skills add mattpocock/skills handoff   # fetch into skills/, lock, and link
./balw skills update [name...]                # refresh locked skills, then review and commit the diff
./balw skills remove handoff                  # delete from skills/ and the lockfile
./balw skills list                            # locked skills with their source, plus local ones
```

The CLI runs in a scratch `$HOME` and only the results are copied into `skills/`. Left alone it would replace the symlinks in `~/.claude/skills` with its own. This needs `npx`, so on a new machine run `fnm install --lts` first.

Plannotator isn't a plain skill (its installer also puts a binary in `~/.local/bin`), so it's an install script, `installs/plannotator`. Rerun `./install-pkgs plannotator` to update it.

## Claude Code, opencode and herdr

`update-configs` copies `claude/settings.json` to `~/.claude/settings.json`, then runs `herdr integration install claude` and `herdr integration install opencode`. These let herdr track Claude and opencode sessions running in its panes.

The hook isn't stored in `claude/settings.json` because it contains a path specific to the machine. It's added back every time `update-configs` runs, along with rtk's hook, so your live `settings.json` will have more entries than the repo copy.

If you change a setting inside Claude Code (e.g. with `/config`), copy it into `claude/settings.json` too, or the next `update-configs` will undo it.
