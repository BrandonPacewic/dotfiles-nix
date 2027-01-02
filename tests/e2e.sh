#!/usr/bin/env bash
set -euo pipefail

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export HOME="$work/home" USER=tester TERM=xterm-256color
mkdir "$HOME"
cp -R "$HOME_FILES"/. "$HOME"
chmod -R u+w "$HOME"
cd "$work"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

equal() {
  [ "$2" = "$3" ] || fail "$1: expected '$3', got '$2'"
}

test_zsh() {
  echo "EXAMPLE_TOKEN='two words'" > "$HOME/.config/zsh-secrets"
  mkdir -p "$HOME/.config/zsh"
  mv "$HOME/.config/zsh-secrets" "$HOME/.config/zsh/secrets.zsh"

  zsh -i -c '
    for name in rm rmdir cp mv mkdir ln ls cat grep find sed; do
      [[ "$(whence -w $name)" == "$name: command" ]] || print "shadowed: $name"
    done
    command env | grep "^EXAMPLE_TOKEN="
    whence -w tmn gtdiff
  ' < /dev/null > zsh.out 2> zsh.err
  equal "interactive zsh" "$(cat zsh.out)" $'EXAMPLE_TOKEN=two words\ntmn: function\ngtdiff: function'
  ! grep -iE 'not found|no such file|parse error' zsh.err || fail "zsh printed startup errors"
}

test_tmux() {
  tmux -S "$work/tmux.sock" new-session -d 'sleep 30'
  equal "tmux config" "$(tmux -S "$work/tmux.sock" show-options -gv base-index)" 1
  tmux -S "$work/tmux.sock" source-file "$HOME/.config/tmux/tmux.conf" || fail "tmux config has errors"
  tmux -S "$work/tmux.sock" kill-server
}

test_rebuild() {
  local origin="$work/private.git" url="git@github.com:BrandonPacewic/dotfiles-private.git"
  local stubs="$work/rebuild-bin"
  mkdir "$stubs"
  printf '#!/bin/sh\necho "$*" > "%s/build"; echo /system\n' "$work" > "$stubs/nix"
  printf '#!/bin/sh\necho "$*" >> "%s/sudo"\n' "$work" > "$stubs/sudo"
  printf '#!/bin/sh\n' > "$stubs/nix-env"
  printf '#!/bin/sh\ncat "%s/github" >&2; exit 1\n' "$work" > "$stubs/ssh"
  echo 'git@github.com: Permission denied (publickey).' > github
  chmod +x "$stubs"/*
  git config --file "$work/gitconfig" "url.$origin.insteadOf" "$url"
  git config --file "$work/gitconfig" user.name Tester
  git config --file "$work/gitconfig" user.email tester@example.invalid

  rebuild() {
    GIT_CONFIG_GLOBAL="$work/gitconfig" PATH="$stubs:$PATH" bash "$SOURCE/rebuild.sh" "$@" > rebuild.log 2>&1
  }

  for args in '' other 'personal work'; do
    ! rebuild $args || fail "rebuild.sh accepted '$args'"
  done
  [ ! -e "$HOME/.dotfiles" ] || fail "rejected rebuild changed ~/.dotfiles"

  git init -q --bare "$origin"
  git clone -q "$origin" seed 2> /dev/null
  git -C seed commit -q --allow-empty -m 'feat: seed'
  git -C seed push -q

  for reply in 'git@github.com: Permission denied (publickey).' "Hi someone-else! You've successfully authenticated."; do
    echo "$reply" > github
    rebuild personal || fail "rebuild failed for another user: $(cat rebuild.log)"
    [ ! -s rebuild.log ] || fail "rebuild mentioned private settings: $(cat rebuild.log)"
    [ ! -e "$HOME/.dotfiles-private" ] || fail "fetched private settings for another user"
    ! grep -q override-input build || fail "used private settings for another user"
  done
  grep -q '/system/activate' sudo || fail "system was not activated"

  echo "Hi BrandonPacewic! You've successfully authenticated." > github
  rebuild work || fail "rebuild failed with access: $(cat rebuild.log)"
  grep -q "work.system --override-input private git+file://$HOME/.dotfiles-private" build ||
    fail "private settings were not loaded"

  mv "$origin" "$origin.offline"
  rebuild work || fail "rebuild failed offline: $(cat rebuild.log)"
  grep -q 'using the existing copy' rebuild.log || fail "offline copy was not reported"
  grep -q override-input build || fail "offline rebuild dropped private settings"
}

test_install() {
  local mac="$work/mac" stubs="$work/install-bin" bash=/bin/bash name
  [ -x "$bash" ] || bash=$(command -v bash)
  mkdir -p "$mac/home" "$mac/etc" "$stubs"
  echo 'edited by an installer' | tee "$mac/etc/zshrc" > "$mac/etc/bashrc"

  while read -r profile name; do
    grep -q "^    $name) profile=$profile ;;" "$SOURCE/install.sh" || fail "install.sh does not map $name to $profile"
  done < <(sed -n 's/^ *\([a-z]*\) = mkMac "\([^"]*\)".*/\1 \2/p' "$SOURCE/flake.nix")

  git init -q -b main dotfiles
  printf '#!/bin/sh\n[ ! -e "%s/broken" ] || { echo build exploded; exit 1; }\necho "rebuild $1" >> "%s/calls"\n' \
    "$work" "$work" > dotfiles/rebuild.sh
  chmod +x dotfiles/rebuild.sh
  git -C dotfiles add rebuild.sh
  git -C dotfiles -c user.name=Tester -c user.email=tester@example.invalid commit -qm 'feat: seed'
  git config --file install-gitconfig "url.$work/dotfiles.insteadOf" git@github.com:BrandonPacewic/dotfiles-nix.git

  stub() { printf '#!/bin/sh\n%s\n' "$2" > "$stubs/$1" && chmod +x "$stubs/$1"; }
  stub noop ''
  stub id 'cat "$STATE/account"'
  stub uname '[ "$1" = -m ] && echo arm64 || echo Darwin'
  stub hostname 'echo test-mac'
  stub sudo 'case $1 in -v) ;; -n) exit 1 ;; *) exec "$@" ;; esac'
  stub ssh '[ -e "$STATE/key-added" ] && echo "Hi BrandonPacewic! Welcome." >&2; exit 1'
  stub ssh-keygen 'for file; do :; done; echo private > "$file"; echo public > "$file.pub"'
  stub gh 'echo "gh $1 $2" >> "$STATE/calls"; [ "$1" != ssh-key ] || { grep -q public "$3" && touch "$STATE/key-added"; }'
  stub curl 'case $* in
    *Homebrew*) echo "echo homebrew >> $STATE/calls; mkdir -p $INSTALL_ROOT/opt/homebrew/bin; ln -s $(dirname "$0")/noop $INSTALL_ROOT/opt/homebrew/bin/brew; ln -s $(dirname "$0")/gh $INSTALL_ROOT/opt/homebrew/bin/gh" ;;
    *determinate*) echo "echo nix \$* >> $STATE/calls; mkdir -p $INSTALL_ROOT/nix/var/nix/profiles/default/bin; ln -s $(dirname "$0")/noop $INSTALL_ROOT/nix/var/nix/profiles/default/bin/nix" ;;
  esac'

  install() {
    : > calls
    echo | HOME="$mac/home" STATE="$work" INSTALL_ROOT="$mac" GIT_CONFIG_GLOBAL="$work/install-gitconfig" \
      PATH="$stubs:$PATH" "$bash" -c "$(cat "$SOURCE/install.sh")" > install.log 2>&1
  }

  echo someone-else > account
  ! install || fail "installed for an unknown account"
  [ ! -s calls ] || fail "changed an unknown account's Mac"

  echo brandon > account
  touch broken
  ! install || fail "ignored a failed build"
  grep -q 'build exploded' install.log || fail "failed build was not shown"
  equal "blank Mac" "$(cat calls)" $'homebrew\ngh auth login\ngh ssh-key add\nnix install --no-confirm'
  [ -f "$mac/etc/zshrc.before-nix-darwin" ] && [ ! -e "$mac/etc/zshrc" ] || fail "shell files would block activation"

  rm broken
  install || fail "could not resume: $(cat install.log)"
  equal "resumed install" "$(cat calls)" 'rebuild personal'

  echo brandonpacewic > account
  install || fail "work install failed: $(cat install.log)"
  equal "work install" "$(cat calls)" 'rebuild work'
}

shellcheck -S warning "$SOURCE"/install.sh "$SOURCE"/rebuild.sh "$SOURCE"/tests/*.sh
for name in zsh tmux rebuild install; do
  "test_$name"
  echo "ok $name"
done
