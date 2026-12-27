#!/bin/bash
# Run with:  pkexec bash ~/system-setup/files/manual-sleep.sh
# Sleep (suspend to RAM, S3 "deep") only when the user asks for it: Mod+Shift+Z in niri or Noctalia's session menu.
# Nothing suspends on its own: logind IdleAction=ignore, suspend key ignored, Noctalia idle actions disabled.
# Hibernate stays off (swap is zram only, it can't hold a hibernation image).
# Undo (back to never-sleep): pkexec bash ~/system-setup/files/no-sleep.sh ; pkexec rm /usr/lib/systemd/system-sleep/sleep-lights
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"

systemctl unmask sleep.target suspend.target
systemctl mask hibernate.target hybrid-sleep.target suspend-then-hibernate.target

mkdir -p /etc/systemd/sleep.conf.d /etc/systemd/logind.conf.d
rm -f /etc/systemd/sleep.conf.d/no-sleep.conf
cat > /etc/systemd/sleep.conf.d/manual-sleep.conf <<'CONF'
[Sleep]
AllowSuspend=yes
MemorySleepMode=deep
AllowHibernation=no
AllowSuspendThenHibernate=no
AllowHybridSleep=no
CONF
rm -f /etc/systemd/logind.conf.d/no-sleep.conf
cat > /etc/systemd/logind.conf.d/manual-sleep.conf <<'CONF'
[Login]
IdleAction=ignore
HandleSuspendKey=ignore
HandleHibernateKey=ignore
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
CONF

install -Dm755 "$HERE/sleep-lights" /usr/lib/systemd/system-sleep/sleep-lights

systemctl daemon-reload
systemctl kill -s HUP systemd-logind
echo "MANUAL-SLEEP-DONE"
