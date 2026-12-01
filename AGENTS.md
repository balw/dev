# AGENTS.md

Personal macOS dev-environment dotfiles. The repo lives at `~/dev` (`.zshrc` hardcodes `~/dev/zinit` for the zinit install).

## Layout

- `balw` — my CLI for the repo: `balw [--dry] package add|remove|list|update|check` (edits `packages/bundle`, runs brew) `balw skills link|add|update|remove|list`, and `balw doctor` (read-only: packages, skills, config drift; exit 1 on failure). Subcommands are functions in the one script; keep side effects behind `execute`.
- `packages/bundle` — Brewfile (taps, formulas, casks) managed by `balw package`. It's rewritten sorted on every change, so don't add comments beyond the header.
- `install-pkgs` — installs Homebrew if missing, runs `brew bundle` on `packages/bundle`, then runs every executable file in `installs/`.
  - `./install-pkgs [--dry] [filter]` — `filter` is a grep pattern matched against script paths (e.g. `./install-pkgs plannotator`). Setting a filter skips the Brewfile.
- `installs/<tool>` — executable bash scripts for tools that aren't plain brew packages (curl installers etc., e.g. `plannotator`, which installs a binary as well as skills).
- `update-configs` — copies configs from this repo onto the machine (`./update-configs [--dry]`):
  - `.config/.zshrc` → `~/.zshrc`
  - `.config/starship.toml` → `$XDG_CONFIG_HOME/starship.toml`
  - every directory in `.config/` → `$XDG_CONFIG_HOME/<dir>`, **replacing** the existing directory (`rm -rf` then `cp -r`)
  - `claude/settings.json` → `~/.claude/settings.json`
  - `claude/CLAUDE.md` → `~/.claude/CLAUDE.md`, `agents/AGENTS.md` → `~/.claude/AGENTS.md`, `claude/agents/*.md` → `~/.claude/agents/`
  - each folder in `skills/` → symlink at `~/.claude/skills/<name>` via `balw skills link`; only links into this repo are touched, real directories and foreign links are skipped with a warning
  - `opencode/opencode.json`, `agents/AGENTS.md` and `opencode/agents/*.md` → `$XDG_CONFIG_HOME/opencode/`
  - `herdr/config.toml` → `$XDG_CONFIG_HOME/herdr/config.toml`, then `herdr integration install claude` and `opencode` (if herdr is installed)
  - `rtk init -g --auto-patch` and `rtk init -g --opencode --auto-patch` (if rtk is installed): adds rtk's Bash hook to `~/.claude/settings.json`, writes `~/.claude/RTK.md`, and installs rtk's opencode plugin
- `.config/` — the configs themselves: zsh, starship, tmux, ghostty, aerospace.
- `claude/` — Claude Code user config. Kept outside `.config/` because Claude Code reads `~/.claude`, and `update-configs` would otherwise copy it to `~/.config/claude`. Only copy specific files into `~/.claude` — never replace the whole directory, it holds sessions, history and credentials.
- `agents/AGENTS.md` — my **global** instructions for coding agents, shared by Claude Code and opencode. Not to be confused with this file, which only describes this repo. Keep it tool-neutral; tool-specific setup belongs in `claude/` or `opencode/`.
- `claude/CLAUDE.md` — just `@AGENTS.md` and `@RTK.md`. Claude Code only reads `~/.claude/CLAUDE.md` globally, so this imports the shared file. Keep the `@RTK.md` line.
- `claude/agents/`, `opencode/agents/` — subagents per tool (different frontmatter formats). Keep the instruction body of agents that exist in both identical.
- `opencode/` — opencode config. Only specific files are copied; `~/.config/opencode` also holds plugins and node_modules.
- `herdr/` — herdr (terminal agent multiplexer) config. Kept outside `.config/` because `~/.config/herdr` also holds sockets, logs and session snapshots that a directory replace would wipe.
- `skills/` — my agent skills, one folder per skill with a `SKILL.md`. Symlinked into `~/.claude/skills`, so edit them here.
- `zinit/` — zinit plugin manager clone, created by `.zshrc` on first shell start. Gitignored; don't edit.

## Conventions

- The repo is the source of truth. Edit files here and run `update-configs`; never edit `~/.config` directly.
- Claude Code rewrites `~/.claude/settings.json` itself when settings change in-app (e.g. `/config`). Copy those changes back into `claude/settings.json` before running `update-configs`, or they get overwritten.
- Third-party skill: `./balw skills add <source> <skill>`, which records it in `skills/.skill-lock.json`; `balw skills update` refreshes them. The skills CLI runs in a scratch `$HOME` on purpose, since it replaces `~/.claude/skills/<name>` symlinks with its own. Commit the resulting diff in `skills/`.
- New skill of my own: add `skills/<name>/SKILL.md`, then run `./balw skills link` (or `update-configs`). Third-party skills with their own installer (binary plus skill) go in `installs/` instead.
- New brew package: `./balw package add <name> [cask]`. New non-brew tool: add `installs/<name>` with `#!/usr/bin/env bash` and `chmod +x` it, or `install-pkgs` will skip it.
- New config directory: put it in `.config/<name>/` and `update-configs` picks it up automatically. A single top-level file needs its own `copy_file` line.
- Scripts must work on a fresh machine (no `~/.config`, Homebrew not on `PATH` yet). Create directories before copying into them and quote every path.
- Don't commit herdr's Claude hook to `claude/settings.json` — it contains an absolute path to `~/.claude/hooks/herdr-agent-state.sh` (a herdr-managed script). `update-configs` re-adds it via `herdr integration install claude`, which is idempotent.
- Same for rtk's hook: don't commit it to `claude/settings.json` or commit `RTK.md`; `rtk init -g --auto-patch` regenerates both and is idempotent.
- Run `install-pkgs` before `update-configs` on a new machine so herdr exists when the integration step runs.
- Keep shell scripts in bash and route side effects through `execute` so `--dry` stays accurate.
- Theme is Catppuccin Mocha everywhere (tmux, ghostty). Font is BlexMono Nerd Font.

## Checking changes

- `bash -n balw install-pkgs update-configs` for syntax.
- `./balw --dry package add <name>` previews a package change.
- `./install-pkgs --dry` / `./update-configs --dry` to preview.
- To test `update-configs` without touching your real home: `HOME=$(mktemp -d) XDG_CONFIG_HOME= ./update-configs`
