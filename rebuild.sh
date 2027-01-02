#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ] || { [ "$1" != personal ] && [ "$1" != work ]; }; then
  echo "Usage: $0 {personal|work}" >&2
  exit 2
fi

dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
private="$HOME/.dotfiles-private"
owner="BrandonPacewic"
export NIX_CONFIG="experimental-features = nix-command flakes"

github_user() {
  ssh -T -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new git@github.com 2>&1 |
    sed -n 's/^Hi \([^!]*\)!.*/\1/p' || true
}

if [ -e "$HOME/.dotfiles" ] && [ ! -L "$HOME/.dotfiles" ]; then
  echo "$HOME/.dotfiles exists and is not a symlink" >&2
  exit 1
fi

build=(nix build --no-link --print-out-paths "$dir#darwinConfigurations.$1.system")
if [ -d "$private" ]; then
  git -C "$private" pull -q --ff-only ||
    echo "Could not update private settings, using the existing copy" >&2
elif [ "$(github_user)" = "$owner" ]; then
  git clone -q "git@github.com:$owner/dotfiles-private.git" "$private"
fi
if [ -d "$private" ]; then
  build+=(--override-input private "git+file://$private")
fi

system=$("${build[@]}")
ln -sfn "$dir" "$HOME/.dotfiles"

sudo -H "$(command -v nix-env)" --profile /nix/var/nix/profiles/system --set "$system"
sudo -H "$system/activate"
