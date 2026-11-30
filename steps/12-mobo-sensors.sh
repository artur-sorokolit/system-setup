#!/usr/bin/env bash
# Load nct6775 at boot for ASUS boards it supports (fan RPM, voltages, board temps in `sensors`).
set -euo pipefail
cd "$(dirname "$0")/.."
board=$(cat /sys/class/dmi/id/board_name 2>/dev/null || true)
if zstd -dc "$(modinfo -n nct6775)" 2>/dev/null | strings | grep -qxF "$board"; then
  pkexec bash files/mobo-sensors.sh
  sensors | grep -A30 -i '^nct' | head -30
else
  echo "Board '$board' is not in nct6775's ASUS list; skipping."
fi
