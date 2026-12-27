#!/usr/bin/env bash
# Cursor themes + picker: Noctalia plugin "Cursor" (vn1k/cursor) with a bar button, 24 Dota 2 themes and Warcraft III (Undead).
# Doesn't choose a theme: the user does that in the plugin panel. Noctalia must be running.
set -euo pipefail
ICONS=~/.local/share/icons; mkdir -p "$ICONS"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
if [ ! -d "$ICONS/dota2-default" ]; then
  curl -fsSL -o "$T/dota.tgz" https://github.com/0443n/dota2-cursors/releases/download/v1.3/dota2-cursors-linux-all.tar.gz
  echo "a418199194a1b144266a2fc72a81a08e1a7461c0bdcd309b0246248ebc169253  $T/dota.tgz" | sha256sum -c --quiet
  mkdir "$T/dota"; tar xzf "$T/dota.tgz" -C "$T/dota"; cp -an "$T"/dota/dota2-* "$ICONS/"
fi
if [ ! -d "$ICONS/WarCraftIII" ]; then
  git clone -q https://github.com/chelovechishko/WarCraft_III_cursors "$T/wc3"
  git -C "$T/wc3" checkout -q 00590eaca4e0e71f96e4d5939ba9a68f87046f5b
  cp -a "$T/wc3/WarCraftIII" "$ICONS/"
fi
# Theme previews and Windows cursor import (win2xcur is in the AUR, pulls python-wand).
pacman -Q win2xcur &>/dev/null || paru -S --needed win2xcur
noctalia msg plugins enable vn1k/cursor
noctalia msg config-set widget.cursor.type "'vn1k/cursor:widget'"
end=$(noctalia msg config-get bar.default.end)
if [[ "$end" != *"'cursor'"* ]]; then
  if [[ "$end" == *"'keyboard_layout'"* ]]; then new=${end/"'keyboard_layout'"/"'cursor', 'keyboard_layout'"}
  else new=${end/"["/"[ 'cursor', "}; fi
  noctalia msg config-set bar.default.end "$new"
fi
echo "Pick a theme: cursor button on the bar, or: noctalia msg panel-toggle vn1k/cursor:manager"
