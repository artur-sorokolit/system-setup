#!/usr/bin/env bash
# Thermalright Assassin X 120R Digital (USB 0416:8001) display -> CPU temp, via trcc-linux.
# Skip if `lsusb | grep 0416:8001` finds nothing.
set -euo pipefail
cd "$(dirname "$0")/.."
lsusb | grep -q '0416:8001' || { echo "No Thermalright 0416:8001 device, skipping"; exit 0; }
if ! pacman -Q trcc-linux &>/dev/null; then
  tag=$(curl -s https://api.github.com/repos/Lexonight1/thermalright-trcc-linux/releases/latest | python3 -Ic 'import sys,json; print(json.load(sys.stdin)["tag_name"])')
  v=${tag#v}; d=$(mktemp -d); U=https://github.com/Lexonight1/thermalright-trcc-linux/releases/download/$tag
  (cd "$d" && curl -sLO "$U/trcc-linux-$v-1-any.pkg.tar.zst" && curl -sLO "$U/SHA256SUMS.txt" && sha256sum -c SHA256SUMS.txt --ignore-missing)
  # Use the project's own release, not the AUR thermalright-trcc (third-party repack).
  pkexec bash -c "pacman -U --needed --noconfirm '$d/trcc-linux-$v-1-any.pkg.tar.zst' && pacman -S --needed --noconfirm --asdeps python-hidapi && usermod -aG trcc $(id -un) && udevadm control --reload-rules && udevadm trigger --subsystem-match=hidraw --subsystem-match=usb"
fi
mkdir -p ~/.config/systemd/user && cp files/trcc.service ~/.config/systemd/user/
trcc kill &>/dev/null || true   # a CLI call may have auto-spawned a daemon on the socket
systemctl --user daemon-reload && systemctl --user enable --now trcc.service
sleep 5; systemctl --user is-active trcc.service
