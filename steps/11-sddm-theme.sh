#!/usr/bin/env bash
# Minimal Limine-style SDDM login screen (where-is-my-sddm-theme, Qt6), sessions list visible.
set -euo pipefail
cd "$(dirname "$0")/.."
pkexec bash files/sddm/install-sddm-theme.sh
