#!/usr/bin/env bash
set -euo pipefail
if [ ! -d ~/dotfiles/.git ]; then
  git clone git@github.com:artur-sorokolit/dotfiles.git ~/dotfiles \
    || git clone https://github.com/artur-sorokolit/dotfiles.git ~/dotfiles
fi
git -C ~/dotfiles pull --ff-only || true
~/dotfiles/install.sh
niri validate 2>&1 | tail -1
