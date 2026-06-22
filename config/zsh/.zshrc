# ----------------------------------------------------------------------------
# Powerlevel10k instant prompt — keep near the top of ~/.zshrc.
# ----------------------------------------------------------------------------
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ----------------------------------------------------------------------------
# Homebrew (Apple Silicon)
# ----------------------------------------------------------------------------
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# ----------------------------------------------------------------------------
# Oh My Zsh
# ----------------------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

# ----------------------------------------------------------------------------
# Editor
# ----------------------------------------------------------------------------
export EDITOR=nvim
export VISUAL=nvim

# ----------------------------------------------------------------------------
# PATH
# ----------------------------------------------------------------------------
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"
export PATH="/opt/homebrew/opt/node@22/bin:$PATH"
export PATH="/opt/homebrew/opt/go@1.24/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/go/bin:$PATH"

# ----------------------------------------------------------------------------
# Aliases — eza (modern ls)
# ----------------------------------------------------------------------------
alias ls='eza --group-directories-first'
alias ll='eza -lah --group-directories-first --git'
alias la='eza -a --group-directories-first'
alias lt='eza --tree --level=2 --group-directories-first'

# bat as cat (no line numbers — clean copy/paste)
alias cat='bat --style=plain --paging=never'

# kubectl
alias k='kubectl'

# Docker / OrbStack
alias dstart='orbctl start'
alias dstop='orbctl stop'
alias usedd='docker context use desktop-linux'
alias useorb='docker context use orbstack'

# ----------------------------------------------------------------------------
# dev workflow (zellij + fzf + git worktree): dev / devw / devw-rm
# ----------------------------------------------------------------------------
export DEV_ROOT="$HOME/Documents/work"
[ -f "$HOME/.config/zsh/dev.zsh" ] && source "$HOME/.config/zsh/dev.zsh"

# ----------------------------------------------------------------------------
# Tooling integrations
# ----------------------------------------------------------------------------
# zoxide
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# fzf key bindings + completion
[ -f "$HOME/.fzf.zsh" ] && source "$HOME/.fzf.zsh"

# thefuck
if command -v thefuck >/dev/null 2>&1; then
  eval "$(thefuck --alias)"
fi

# ----------------------------------------------------------------------------
# Powerlevel10k user config
# ----------------------------------------------------------------------------
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
