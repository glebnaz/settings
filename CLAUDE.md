# CLAUDE.md

Context for Claude Code working in this repo.

## What this is

`settings` is a personal **dotfiles repo for macOS (Apple Silicon)**. One
command (`make install`) bootstraps a Go development environment: shell
tooling, fonts, Ghostty, Zed, Oh My Zsh + Powerlevel10k. Configs are
**symlinked**, not copied — edits in the repo apply immediately.

Remote: `git@github.com:glebnaz/settings.git`. Default clone path: `~/settings`.

## Layout

```
settings/
├── Makefile          # entry point: install / link / update / reinstall
├── install.sh        # 10-step idempotent installer (POSIX bash, set -euo pipefail)
├── Brewfile          # all CLI tools, casks, fonts
├── config/
│   ├── zsh/.zshrc
│   ├── ghostty/config
│   └── zed/{settings,keymap,tasks}.json
├── README.md
└── CLAUDE.md
```

## Conventions

- **Idempotency is mandatory.** Every step in `install.sh` must be safe to
  rerun. Use `if [ -d ... ]` / `command -v` guards before clone or curl.
- **Never destroy user data.** `make_link` calls `backup_if_exists` for any
  pre-existing file; backups go to `~/.dotfiles-backup/<timestamp>/`.
  `make reinstall` (`--force`) does the same — it backs up, never deletes.
- **All scripts and comments in English.** User chats may be in Russian;
  files in the repo are English-only.
- **Output style in install.sh:** `step` (blue header), `ok` (green ✓),
  `warn` (yellow !), `fail` (red ✗). Don't introduce new color helpers —
  reuse what's there.
- **Apple Silicon first.** Homebrew prefix is `/opt/homebrew`. Intel paths
  (`/usr/local`) are a fallback only.

## What to do / not do

- Don't add qonto-, work-, or Ruby-specific config (rbenv, AWS_PROFILE,
  etc.). This is a clean personal setup. The user explicitly asked to keep
  it that way.
- Don't add features that aren't requested. No "future-proofing", no
  optional flags nobody will use. Three-line scripts beat clever ones.
- Prefer editing `config/*` over inventing new top-level files. The repo
  layout is fixed by `install.sh`'s symlink list — adding a new config
  file means editing both `config/...` and the linker.
- When changing the symlink set in `install.sh`, update `README.md`'s
  "Repository layout" section in the same commit.

## Make targets

| Target           | What it does                                                  |
|------------------|---------------------------------------------------------------|
| `make install`   | Full setup. Idempotent. Safe on a partially-configured Mac.   |
| `make link`      | Recreate symlinks only (`install.sh --link-only`).            |
| `make update`    | `git pull` + `brew update && brew upgrade && brew bundle`.    |
| `make reinstall` | `install.sh --force` — backs up existing configs, reinstalls. |

## Verifying changes

Before committing:

```bash
bash -n install.sh
python3 -c "import json; json.load(open('config/zed/settings.json'))"
python3 -c "import json; json.load(open('config/zed/keymap.json'))"
python3 -c "import json; json.load(open('config/zed/tasks.json'))"
make help
```

If you change `install.sh`, also dry-read it end-to-end — easy to break
the `--force` / `--link-only` paths because they share helpers with the
default flow.
