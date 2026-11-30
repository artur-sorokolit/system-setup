#!/usr/bin/env bash
set -euo pipefail
pkexec pacman -S --needed --noconfirm kitty matugen ttf-jetbrains-mono-nerd git openssh btrfs-progs zed
pacman -Q google-chrome &>/dev/null || paru -S --needed --noconfirm google-chrome
# Arch names the Zed binary `zeditor`; give fish a `zed` command too.
mkdir -p ~/.config/fish/functions
printf 'function zed --wraps zeditor --description "Zed editor"\n    zeditor $argv\nend\n' > ~/.config/fish/functions/zed.fish
