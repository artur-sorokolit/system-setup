#!/usr/bin/env bash
# Sleep only on demand: suspend (S3) allowed, never automatic (logind idle ignored), hibernate off,
# cooler LEDs switched off during sleep by a system-sleep hook. Keybind Mod+Shift+Z lives in dotfiles.
set -euo pipefail
cd "$(dirname "$0")/.."
pkexec bash files/manual-sleep.sh
