#!/usr/bin/env bash
# Noctalia plugins + bar. Noctalia has no CLI to install plugins, so this step checks and guides:
# the user clicks through Noctalia Settings, then this script compares with files/noctalia/settings.reference.toml.
set -euo pipefail
cd "$(dirname "$0")/.."
S=~/.local/state/noctalia/settings.toml
pacman -Q pacman-contrib &>/dev/null || pkexec pacman -S --needed --noconfirm pacman-contrib
# No popup on keyboard layout switch (scriptable, Noctalia must be running).
noctalia msg config-set osd.kinds.keyboard_layout false >/dev/null || echo "Noctalia not running: re-run this step after login to turn off the layout popup."
missing=()
grep -q '"yuuto/arch-updater"' "$S" 2>/dev/null || missing+=("plugin Arch Updater (Settings > Plugins > Community > Arch Updater > Install)")
grep -q '"noctalia/bitwarden"' "$S" 2>/dev/null || missing+=("plugin Bitwarden (Settings > Plugins > Official > Bitwarden > Install)")
grep -q 'type = "yuuto/arch-updater:widget"' "$S" 2>/dev/null || missing+=("bar widget Arch Updater (Settings > Bar > add widget, right side before keyboard layout)")
grep -qE '^background_opacity = 0\.(7|8)' "$S" 2>/dev/null || missing+=("bar background opacity ~0.8 (Settings > Bar > Background opacity)")
if [ ${#missing[@]} -eq 0 ]; then
  echo "Noctalia matches the reference."
else
  echo "Open Noctalia Settings (Mod+Shift+S) and set:"; printf '  - %s\n' "${missing[@]}"
  echo "In Arch Updater's settings turn off the Flatpak check (flatpak isn't installed). Re-run this step to verify."
  exit 1
fi
