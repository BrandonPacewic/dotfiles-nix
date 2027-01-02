path=(
  "/etc/profiles/per-user/$USER/bin"
  "$HOME/.nix-profile/bin"
  "/run/current-system/sw/bin"
  $path
)

eval "$(direnv hook zsh)"

if [[ -t 1 ]]; then
  export GPG_TTY="$(tty)"
fi

if [[ -r "$HOME/.p10k.zsh" ]]; then
  source "$HOME/.p10k.zsh"
fi

bindkey '^f' autosuggest-accept

unsetopt autocd
cdpath=(
  "$HOME"
  "$HOME/Documents"
  "$HOME/Documents/Repos"
  "$HOME/Documents/MainForks"
)

if (( $+commands[nvim] )); then
  export EDITOR=nvim
else
  export EDITOR=vim
fi
export VISUAL="$EDITOR"
export GIT_EDITOR="$EDITOR"

v() {
  "$EDITOR" "$@"
}

vi() {
  "$EDITOR" "$@"
}

# Never shadow stock commands.

alias clr='clear'
alias ll='ls -la'
alias la='ls -A'
alias l='ls -F'
alias tmr='tmux respawn-pane -k'
alias ftp='sftp'

rst() {
  builtin cd "$HOME" && clear
}

tmn() {
  if ! (( $+commands[tmux] )); then
    print -u2 'tmux not found'
    return 127
  fi

  case $# in
    0)
      tmux attach-session -t default 2>/dev/null || tmux new-session -s default
      ;;
    1)
      tmux new-session -s "$1"
      ;;
    *)
      print -u2 'Usage: tmn [session]'
      return 2
      ;;
  esac
}

tmks() {
  if ! (( $+commands[tmux] )); then
    print -u2 'tmux not found'
    return 127
  fi
  if [[ $# -ne 1 ]]; then
    print -u2 'Usage: tmks <session>'
    return 2
  fi
  tmux kill-session -t "$1"
}

tmo() {
  if ! (( $+commands[tmux] )); then
    print -u2 'tmux not found'
    return 127
  fi
  tmux detach-client
}

gtdiff() {
  git diff "$(gt parent)"...HEAD "$@"
}

if [[ -r "$HOME/.config/zsh/secrets.zsh" ]]; then
  set -a
  source "$HOME/.config/zsh/secrets.zsh"
  set +a
fi
