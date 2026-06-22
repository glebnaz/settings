# settings

A one-command macOS (Apple Silicon) setup for Go development.
Installs CLI tooling, fonts, Ghostty, Zed, Oh My Zsh + Powerlevel10k, and
symlinks all configs from this repo to `~`.

## Quick start

```bash
git clone git@github.com:glebnaz/settings.git ~/settings
cd ~/settings
make install
```

The script is **idempotent** — rerunning it is safe. Existing configs are
backed up to `~/.dotfiles-backup/<timestamp>/` before being replaced.

## What gets installed

**CLI tools (via Homebrew)**

- `git`, `zsh`, `neovim`
- `zoxide` (smarter `cd` via `z`)
- `fzf` (fuzzy finder + key bindings)
- `eza` (modern `ls`)
- `bat` (syntax-highlighted `cat`)
- `thefuck` (correct the previous command)
- `go`
- `zellij` (terminal multiplexer for `dev` workflow)

**Apps & fonts (Homebrew Casks)**

- Ghostty
- Zed
- FiraCode Nerd Font

**Shell**

- Oh My Zsh
- Powerlevel10k theme
- `zsh-autosuggestions`, `zsh-syntax-highlighting`

**Configs (symlinked from this repo)**

- `~/.zshrc`
- `~/.config/ghostty/config` + Catppuccin Mocha theme
- `~/.config/zed/settings.json`, `keymap.json`, `tasks.json`
- `~/.config/zsh/dev.zsh`
- `~/.config/zellij/layouts/dev.kdl`

**macOS defaults**

- Finder shows hidden files
- Default shell switched to Homebrew zsh

## Make targets

| Target           | What it does                                                    |
|------------------|-----------------------------------------------------------------|
| `make install`   | Full setup from scratch (idempotent, safe to rerun)             |
| `make link`      | Recreate symlinks only (no package install)                     |
| `make update`    | `git pull` + `brew update && brew upgrade && brew bundle`       |
| `make reinstall` | Force reinstall: backs up existing configs, then runs install   |

## After install

1. Set the Ghostty font in its UI: **FiraCode Nerd Font**
2. Reload your shell: `exec zsh`
3. Configure Powerlevel10k: `p10k configure`
4. Install the Zed CLI: open Zed → `Cmd+Shift+P` → `install cli`

## Updating

Because configs are **symlinks**, edits in this repo apply immediately:

```bash
cd ~/settings
git pull        # new configs are picked up automatically
make update     # also upgrades brew packages
```

## Reinstalling on a machine that already has zsh / configs

```bash
cd ~/settings
make reinstall
```

`make reinstall` backs up any existing `~/.zshrc`, `~/.oh-my-zsh`, Ghostty,
and Zed configs to `~/.dotfiles-backup/<timestamp>/` before replacing them.
Nothing is deleted — you can always restore the backup.

## Repository layout

```
settings/
├── Makefile                  # entry point
├── install.sh                # main installer
├── Brewfile                  # all brew deps
├── config/
│   ├── zsh/
│   │   ├── .zshrc
│   │   └── dev.zsh
│   ├── ghostty/
│   │   └── config
│   ├── zellij/
│   │   └── layouts/
│   │       └── dev.kdl
│   └── zed/
│       ├── settings.json
│       ├── keymap.json
│       └── tasks.json
├── CLAUDE.md                 # context for Claude Code
└── README.md
```

## Dev workflow (`dev` / `devw` / `devw-rm`)

Three shell functions for project switching via zellij + fzf:

| Command   | What it does                                                         |
|-----------|----------------------------------------------------------------------|
| `dev`     | Pick a project from `$DEV_ROOT`, open a zellij session with `dev` layout |
| `devw`    | Same, but in a git worktree (`<repo>.worktrees/<branch>/`)           |
| `devw-rm` | Remove a worktree and its zellij session                             |

The `dev` layout: Claude 60% (left) | terminal 65% + scratch 35% (right).
Detach from a session with `Ctrl-o d`.

`$DEV_ROOT` defaults to `~/Documents/work`; override in your environment if
your projects live elsewhere.

## Notes

- Targets macOS on Apple Silicon (`/opt/homebrew`). Intel Macs are detected
  but not the primary target.
- Designed to run on a fresh machine **and** on a machine that already has
  zsh / a partial setup. Existing files are always backed up, never deleted.
