# AGENTS.md

Personal macOS dotfiles. The repo must live at `~/dev` (`.zshrc` hardcodes `~/dev/zinit`).

## Layout

- `balw` — repo CLI: `package` (edits `packages/bundle`, runs brew), `skills` (manages `skills/`), `doctor` (read-only health check). All subcommands are functions in the one script.
- `packages/bundle` — Brewfile. `balw package` rewrites it sorted on every change, so only the header can hold comments.
- `install-pkgs [--dry] [filter]` — installs Homebrew, runs `brew bundle`, then every executable in `installs/`. A filter (grep on script paths) skips the Brewfile.
- `installs/<tool>` — install scripts for tools that aren't plain brew packages (e.g. `node` via fnm, `plannotator`).
- `update-configs [--dry]` — deploys configs:
  - symlinks: `.config/.zshrc` → `~/.zshrc`; the rest of `.config/` is stowed into `$XDG_CONFIG_HOME` (whole-dir links, so app writes land in the repo).
  - copies: specific files from `claude/` and `agents/AGENTS.md` into `~/.claude`, `herdr/config.toml` into `~/.config/herdr/`.
  - then `balw skills link`, `herdr integration install claude` and `rtk init -g --auto-patch`. The last two patch hooks into the copied `settings.json`, so they must stay after the copy.
- `agents/AGENTS.md` — my **global** agent instructions (not this file). Keep it tool-neutral; Claude-specific setup goes in `claude/`.
- `claude/CLAUDE.md` — only `@AGENTS.md` and `@RTK.md`; keep both lines.
- `skills/` — agent skills, symlinked into `~/.claude/skills`. Third-party ones are tracked in `skills/.skill-lock.json`.
- `zinit/` — created by `.zshrc`, gitignored. Don't edit.

## Rules

- The repo is the source of truth. Symlinked configs edit the repo directly (check `git diff`); copied ones get overwritten by `update-configs`.
- Never replace `~/.claude` or `~/.config/herdr` wholesale — they hold sessions, credentials, sockets and logs. Copy individual files only. That's why `claude/` and `herdr/` live outside `.config/`.
- Claude Code rewrites `~/.claude/settings.json` when settings change in-app. Copy those changes into `claude/settings.json` before running `update-configs` (`balw doctor` shows the diff).
- Don't commit the herdr or rtk hooks to `claude/settings.json`, or commit `RTK.md`. Both contain machine-generated content that `update-configs` regenerates.
- Third-party skills: `./balw skills add <source> <skill>` / `balw skills update`, then commit the `skills/` diff. Don't run the `skills` CLI directly; it replaces the symlinks in `~/.claude/skills`. Skills with their own installer go in `installs/`.
- New tool: `./balw package add <name> [cask]`, or an `installs/<name>` bash script that is `chmod +x` (otherwise it's skipped).
- New config: put it under `.config/` and it's stowed automatically.
- Scripts must work on a fresh machine: no `~/.config`, Homebrew not on `PATH`. Create directories before writing to them and quote every path. `install-pkgs` runs before `update-configs`.
- Bash only. Route every side effect through `execute` so `--dry` stays accurate.
- Theme is Catppuccin Mocha, font is BlexMono Nerd Font.

## Checking changes

- `bash -n balw install-pkgs update-configs`
- `./balw doctor` — packages, skills, and whether deployed configs match or link to the repo
- `--dry` on `balw`, `install-pkgs` and `update-configs` to preview
- Test `update-configs` in isolation: `HOME=$(mktemp -d) XDG_CONFIG_HOME= ./update-configs`
