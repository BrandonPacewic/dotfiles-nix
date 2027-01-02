#!/usr/bin/env bash
set -euo pipefail

owner="BrandonPacewic"
repo="dotfiles-nix"
dir="${DOTFILES_DIR:-$HOME/Documents/Repos/$repo}"
root="${INSTALL_ROOT:-}"
brew="$root/opt/homebrew/bin/brew"
nix="$root/nix/var/nix/profiles/default/bin/nix"
log="$HOME/Library/Logs/dotfiles-install.log"
key="$HOME/.ssh/id_ed25519"
step=0
steps=5
job=""
keepalive=""

bold=$'\e[1m' dim=$'\e[2m' off=$'\e[0m'
blue=$'\e[38;5;111m' green=$'\e[38;5;149m' red=$'\e[38;5;204m' yellow=$'\e[38;5;179m'

banner() {
  local color=117 line
  echo
  while IFS= read -r line; do
    printf '  \e[38;5;%sm%s%s\n' "$color" "$line" "$off"
    case $color in 117) color=111 ;; 111) color=105 ;; 105) color=141 ;; 141) color=177 ;; *) color=176 ;; esac
  done <<'ART'
██████╗  ██████╗ ████████╗███████╗██╗██╗     ███████╗███████╗
██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║██║     ██╔════╝██╔════╝
██║  ██║██║   ██║   ██║   █████╗  ██║██║     █████╗  ███████╗
██║  ██║██║   ██║   ██║   ██╔══╝  ██║██║     ██╔══╝  ╚════██║
██████╔╝╚██████╔╝   ██║   ██║     ██║███████╗███████╗███████║
╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚═╝╚══════╝╚══════╝╚══════╝
ART
  echo
}

heading() {
  step=$((step + 1))
  printf '\n  %s%s[%s/%s]%s %s%s%s\n' "$bold" "$blue" "$step" "$steps" "$off" "$bold" "$1" "$off"
}
ok() { printf '  %s✔%s %s\n' "$green" "$off" "$1"; }
note() { printf '  %s%s%s\n' "$dim" "$1" "$off"; }
die() {
  printf '\n  %s✘ %s%s\n' "$red" "$1" "$off" >&2
  exit 1
}

cleanup() {
  local children
  if [ -n "$job" ]; then
    children=$(pgrep -P "$job" || true)
    # shellcheck disable=SC2086
    kill "$job" $children 2> /dev/null || true
  fi
  [ -z "$keepalive" ] || kill "$keepalive" 2> /dev/null || true
  [ ! -t 1 ] || printf '\e[?25h'
}
trap cleanup EXIT
trap 'exit 130' INT TERM

spin() {
  local frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏) i=0 start=$SECONDS elapsed
  printf '\e[?25l'
  while kill -0 "$job" 2> /dev/null; do
    elapsed=$((SECONDS - start))
    printf '\r\e[K  %s%s%s %s %s%d:%02d%s' "$blue" "${frames[i % 10]}" "$off" "$1" \
      "$dim" $((elapsed / 60)) $((elapsed % 60)) "$off"
    i=$((i + 1))
    sleep 0.1
  done
  printf '\r\e[K\e[?25h'
}

run() {
  local label=$1
  shift
  printf '\n=== %s\n' "$label" >> "$log"
  "$@" >> "$log" 2>&1 &
  job=$!
  [ ! -t 1 ] || spin "$label"
  if ! wait "$job"; then
    job=""
    echo
    tail -n 15 "$log" | sed 's/^/    /' >&2
    die "$label failed. Full log: $log
    Fix the problem, then run the same command again. Finished steps are skipped."
  fi
  job=""
  ok "$label"
}

github_user() {
  ssh -T -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new git@github.com 2>&1 |
    sed -n 's/^Hi \([^!]*\)!.*/\1/p' || true
}

install_homebrew() {
  local script
  script=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
  NONINTERACTIVE=1 /bin/bash -c "$script"
}

install_nix() {
  local script
  script=$(curl -fsSL https://install.determinate.systems/nix)
  sh -c "$script" nix-installer install --no-confirm
}

connect_github() {
  [ -x "$(dirname "$brew")/gh" ] || run "Install the GitHub CLI" "$brew" install gh

  note "Your browser will open. Paste the code, it is already on your clipboard."
  echo
  gh auth login --hostname github.com --git-protocol ssh --web --clipboard \
    --skip-ssh-key --scopes admin:public_key

  if [ ! -f "$key" ]; then
    mkdir -p "$HOME/.ssh"
    chmod 700 "$HOME/.ssh"
    ssh-keygen -q -t ed25519 -N "" -C "$(hostname -s)" -f "$key"
  fi
  gh ssh-key add "$key.pub" --title "$(hostname -s)"
}

fetch_repo() {
  if [ -d "$dir/.git" ]; then
    git -C "$dir" pull -q --ff-only || echo "Could not update $dir, using it as it is"
    return
  fi
  mkdir -p "$(dirname "$dir")"
  git clone -q "git@github.com:$owner/$repo.git" "$dir"
}

set_aside_shell_files() {
  local file
  for file in bashrc zshrc zshenv zprofile; do
    file="$root/etc/$file"
    if [ -f "$file" ] && [ ! -L "$file" ] && [ ! -e "$file.before-nix-darwin" ]; then
      sudo mv "$file" "$file.before-nix-darwin"
    fi
  done
}

main() {
  local profile user
  banner

  [ "$(uname -s)-$(uname -m)" = Darwin-arm64 ] || die "This setup needs an Apple Silicon Mac."
  user=$(id -un)
  case $user in
    brandon) profile=personal ;;
    brandonpacewic) profile=work ;;
    *) die "This setup is for the accounts brandon and brandonpacewic, but this one is $user.
    To use it yourself, fork it and change the names in flake.nix and install.sh." ;;
  esac

  printf '  Setting up this Mac with the %s%s%s profile.\n' "$bold" "$profile" "$off"
  [ "$profile" != work ] ||
    printf '  %sHomebrew packages that are not part of this setup will be uninstalled.%s\n' "$yellow" "$off"
  note "It needs your password and a GitHub sign-in, then runs by itself."
  printf '\n  Press Return to start, or Control-C to stop. '
  read -r
  echo

  mkdir -p "$(dirname "$log")"
  : > "$log"
  sudo -v -p "  Password for $user: "
  while sudo -n true 2> /dev/null; do sleep 50; done &
  keepalive=$!

  heading "Homebrew and developer tools"
  if [ -x "$brew" ]; then
    ok "Already installed"
  else
    run "Install Homebrew" install_homebrew
  fi
  PATH="$(dirname "$brew"):$PATH"

  heading "GitHub"
  if [ "$(github_user)" != "$owner" ]; then
    connect_github
    [ "$(github_user)" = "$owner" ] || die "GitHub did not accept this Mac's SSH key for $owner."
  fi
  ok "Signed in as $owner"

  heading "Nix"
  if [ -x "$nix" ]; then
    ok "Already installed"
  else
    run "Install Nix" install_nix
  fi
  PATH="$(dirname "$nix"):$PATH"

  heading "Dotfiles"
  run "Download to ${dir/#$HOME/~}" fetch_repo

  heading "Your Mac"
  note "This is the long part. Details: ${log/#$HOME/~}"
  set_aside_shell_files
  run "Build and apply everything" "$dir/rebuild.sh" "$profile"

  printf '\n  %s%sAll set.%s Finished in %d min.\n' "$bold" "$green" "$off" $(((SECONDS + 59) / 60))
  note "Log out and back in so every setting takes effect, then open WezTerm."
  note "After changing a file, run: ${dir/#$HOME/~}/rebuild.sh $profile"
  echo
}

main
