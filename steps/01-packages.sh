#!/usr/bin/env bash
set -euo pipefail
pkexec pacman -S --needed --noconfirm kitty matugen ttf-jetbrains-mono-nerd git openssh btrfs-progs
pacman -Q google-chrome &>/dev/null || paru -S --needed --noconfirm google-chrome
