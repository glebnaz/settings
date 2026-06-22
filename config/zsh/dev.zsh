# dev workflow: zellij + fzf + git worktree.
# Requires: zellij, fzf, git (+ claude on PATH for the left pane).
# Layout: ~/.config/zellij/layouts/dev.kdl

export DEV_ROOT="${DEV_ROOT:-$HOME/Documents/work}"

# zellij places session sockets under $TMPDIR (≈49 chars on macOS);
# the Unix socket path limit leaves only ~25 chars for the session name.
# Long repo-branch names hit "session name must be less than 0 characters".
# A short socket dir removes the limit.
export ZELLIJ_SOCKET_DIR="${ZELLIJ_SOCKET_DIR:-/tmp/zellij-$UID}"

_dev_pick_repo() {
  find "$DEV_ROOT" -mindepth 1 -maxdepth 1 -type d -not -name '*.worktrees' \
    2>/dev/null | sort | fzf --prompt="${1:-project}> "
}

# Attach to session if it exists, otherwise create via -n (NOT --layout).
_dev_open() {
  local sess=$1
  if zellij list-sessions -s 2>/dev/null | grep -qx "$sess"; then
    zellij attach "$sess"
  else
    zellij -s "$sess" -n dev
  fi
}

dev() {
  local dir name
  dir=$(_dev_pick_repo "project") || return
  [[ -z "$dir" ]] && return
  name=${dir:t}
  cd "$dir" || return
  _dev_open "$name"
}

devw() {
  local dir name wt_root branch safe wt_path sess
  dir=$(_dev_pick_repo "repo") || return
  [[ -z "$dir" ]] && return
  name=${dir:t}
  if ! git -C "$dir" rev-parse --git-dir >/dev/null 2>&1; then
    echo "devw: $dir is not a git repository" >&2; return 1
  fi
  wt_root="${dir}.worktrees"; mkdir -p "$wt_root"
  branch=$(
    git -C "$dir" worktree list --porcelain \
      | awk '/^branch /{sub("refs/heads/","",$2); print $2}' \
      | fzf --print-query --prompt="worktree (pick or type new)> " | tail -1
  )
  [[ -z "$branch" ]] && return
  safe=${branch//\//-}; wt_path="$wt_root/$safe"
  if [[ ! -d "$wt_path" ]]; then
    if git -C "$dir" show-ref --verify --quiet "refs/heads/$branch"; then
      git -C "$dir" worktree add "$wt_path" "$branch" || return
    else
      git -C "$dir" worktree add -b "$branch" "$wt_path" || return
    fi
  fi
  cd "$wt_path" || return
  sess="${name}-${safe}"
  _dev_open "$sess"
}

devw-rm() {
  local dir name wt_root safe wt_path sess
  dir=$(_dev_pick_repo "repo") || return
  [[ -z "$dir" ]] && return
  name=${dir:t}; wt_root="${dir}.worktrees"
  [[ -d "$wt_root" ]] || { echo "no worktrees for $name" >&2; return 1; }
  safe=$(ls -1 "$wt_root" 2>/dev/null | fzf --prompt="remove worktree> ") || return
  [[ -z "$safe" ]] && return
  wt_path="$wt_root/$safe"; sess="${name}-${safe}"
  zellij kill-session   "$sess" 2>/dev/null
  zellij delete-session "$sess" 2>/dev/null
  git -C "$dir" worktree remove "$wt_path" --force
  echo "removed: worktree $wt_path and session $sess"
}
