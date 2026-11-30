#!/bin/bash
# Run with:  pkexec bash ~/.local/src/install/no-sleep.sh
# The computer never suspends or hibernates, whatever asks for it (Noctalia idle, power button, logind).
# Undo: pkexec systemctl unmask sleep.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
#       pkexec rm /etc/systemd/logind.conf.d/no-sleep.conf /etc/systemd/sleep.conf.d/no-sleep.conf
set -euo pipefail
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target

mkdir -p /etc/systemd/sleep.conf.d /etc/systemd/logind.conf.d
cat > /etc/systemd/sleep.conf.d/no-sleep.conf <<'EOF'
[Sleep]
AllowSuspend=no
AllowHibernation=no
AllowSuspendThenHibernate=no
AllowHybridSleep=no
EOF
cat > /etc/systemd/logind.conf.d/no-sleep.conf <<'EOF'
[Login]
IdleAction=ignore
HandleSuspendKey=ignore
HandleHibernateKey=ignore
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
EOF
# Re-read logind config without ending the session.
systemctl kill -s HUP systemd-logind
echo "NO-SLEEP-DONE"
