# AGENTS.md

Personal macOS dotfiles. The repo must live at `~/dev` (`.zshrc` hardcodes `~/dev/zinit`).

## Layout

- `bin/balw` — the repo CLI, and the only thing in `bin/` (`.zshrc` puts `~/dev/bin` on `PATH`). It follows symlinks to find the repo, so it runs from anywhere. All subcommands are functions in this one script:
  - `install [filter]` — installs Homebrew, runs `brew bundle`, then every executable in `installs/`. A filter (substring of the script path) skips the Brewfile.
  - `configs` — deploys configs:
    - symlinks: `.config/.zshrc` → `~/.zshrc`; the rest of `.config/` is stowed into `$XDG_CONFIG_HOME` (whole-dir links, so app writes land in the repo).
    - copies: specific files from `claude/` and `agents/AGENTS.md` into `~/.claude`, `herdr/config.toml` into `~/.config/herdr/`.
    - then links skills, installs plugins (`plugins sync`), runs `herdr integration install claude` and `rtk init -g --auto-patch`. The last two patch hooks into the copied `settings.json`, so they must stay after the copy.
  - `package` (edits `packages/bundle`, runs brew), `skills` (manages `skills/`), `plugins` (Claude Code plugins listed in `claude/settings.json`), `doctor` (read-only health check).
- `packages/bundle` — Brewfile. `balw package` rewrites it sorted on every change, so only the header can hold comments.
- `installs/<tool>` — install scripts for tools that aren't plain brew packages (e.g. `node` via fnm, `plannotator`).
- `agents/AGENTS.md` — my **global** agent instructions (not this file). Keep it tool-neutral; Claude-specific setup goes in `claude/`.
- `claude/CLAUDE.md` — only `@AGENTS.md` and `@RTK.md`; keep both lines.
- `skills/` — agent skills, symlinked into `~/.claude/skills`. Third-party ones are tracked in `skills/.skill-lock.json`.
- `zinit/` — created by `.zshrc`, gitignored. Don't edit.

## Rules

- The repo is the source of truth. Symlinked configs edit the repo directly (check `git diff`); copied ones get overwritten by `balw configs`.
- Never replace `~/.claude` or `~/.config/herdr` wholesale — they hold sessions, credentials, sockets and logs. Copy individual files only. That's why `claude/` and `herdr/` live outside `.config/`.
- Claude Code rewrites `~/.claude/settings.json` when settings change in-app. Copy those changes into `claude/settings.json` before running `balw configs` (`balw doctor` shows the diff). Settings for one machine only (e.g. work env vars) go in `~/.claude/settings.machine.json`, never the repo; `balw configs` merges it over the copied `settings.json` and `doctor` expects it.
- Don't commit the herdr or rtk hooks to `claude/settings.json`, or commit `RTK.md`. Both contain machine-generated content that `balw configs` regenerates.
- Third-party skills: `balw skills add <source> <skill>` / `balw skills update`, then commit the `skills/` diff. Don't run the `skills` CLI directly; it replaces the symlinks in `~/.claude/skills`. Skills with their own installer go in `installs/`.
- Claude Code plugins: `balw plugins add <source> <plugin>` / `balw plugins remove <plugin>`, then commit `claude/settings.json`. The list is its `extraKnownMarketplaces` and `enabledPlugins` keys; don't keep a separate list.
- New tool: `balw package add <name> [cask]`, or an `installs/<name>` bash script that is `chmod +x` (otherwise it's skipped).
- New config: put it under `.config/` and it's stowed automatically.
- Scripts must work on a fresh machine: no `~/.config`, Homebrew not on `PATH`. Create directories before writing to them and quote every path. `balw install` runs before `balw configs`. On a fresh machine `balw` isn't on `PATH` yet, so it's run as `~/dev/bin/balw`.
- Bash only. Route every side effect through `execute` so `--dry` stays accurate.
- Theme is Catppuccin Mocha, font is BlexMono Nerd Font.

## Checking changes

- `bash -n bin/balw`
- `balw doctor` — packages, skills, and whether deployed configs match or link to the repo
- `--dry` on any `balw` command to preview
- Test `configs` in isolation: `HOME=$(mktemp -d) XDG_CONFIG_HOME= bin/balw configs`
