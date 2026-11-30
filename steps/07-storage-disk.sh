#!/usr/bin/env bash
# DESTRUCTIVE: ./steps/07-storage-disk.sh /dev/nvme1n1 [--no-format | --yes]
# --yes skips the WIPE prompt; use it ONLY after the user confirmed this exact device.
set -euo pipefail
DEV=${1:?usage: $0 /dev/<disk> [--no-format|--yes]}; MODE=${2:-}
[ -b "$DEV" ] || { echo "$DEV is not a block device"; exit 1; }
root_disk=$(lsblk -no PKNAME "$(findmnt -no SOURCE / | sed 's/\[.*//')")
[ "$(basename "$DEV")" != "$root_disk" ] || { echo "$DEV holds / , refusing"; exit 1; }
lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINTS "$DEV"
if [ "$MODE" != "--no-format" ] && [ "$MODE" != "--yes" ]; then
  read -rp "Type WIPE to erase everything on $DEV: " ok; [ "$ok" = WIPE ] || exit 1
fi
part=$( [[ $DEV == *nvme* || $DEV == *mmcblk* ]] && echo "${DEV}p1" || echo "${DEV}1" )
pkexec bash -s "$DEV" "$part" "$MODE" "$HOME" "$(id -un)" <<'ROOT'
set -euo pipefail
DEV=$1 PART=$2 MODE=$3 HOME_DIR=$4 USER_NAME=$5
if [ "$MODE" != "--no-format" ]; then
  lsblk -no MOUNTPOINTS "$DEV" | grep -q . && { echo "$DEV is mounted, abort"; exit 1; }
  wipefs -a "$DEV"
  printf 'label: gpt\n,,L\n' | sfdisk -q "$DEV"
  udevadm settle; sleep 1
  mkfs.btrfs -f -L storage "$PART" >/dev/null
fi
UUID=$(blkid -s UUID -o value "$PART")
cp /etc/fstab /etc/fstab.bak-$(date +%F)
grep -q " $HOME_DIR/storage " /etc/fstab || \
  echo "UUID=$UUID $HOME_DIR/storage btrfs defaults,noatime,compress=zstd:1,nofail 0 0" >> /etc/fstab
mkdir -p "$HOME_DIR/storage"; systemctl daemon-reload
mountpoint -q "$HOME_DIR/storage" || mount "$HOME_DIR/storage"
chown "$USER_NAME:$USER_NAME" "$HOME_DIR/storage"
ROOT
df -h ~/storage | tail -1
