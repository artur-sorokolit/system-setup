#!/usr/bin/env bash
# kitty colors follow the wallpaper: run kitty-wal now, and make Noctalia run it on every wallpaper change
# (Noctalia hook "On Wallpaper Changed", which passes NOCTALIA_WALLPAPER_PATH).
set -euo pipefail
~/.local/bin/kitty-wal || echo "No Noctalia wallpaper yet; it will run on the first wallpaper change."
noctalia msg config-set hooks.wallpaper_changed "[\"$HOME/.local/bin/kitty-wal \\\"\$NOCTALIA_WALLPAPER_PATH\\\"\"]"
noctalia msg config-get hooks.wallpaper_changed
