#!/bin/bash
# Run with:  pkexec bash ~/system-setup/files/mobo-sensors.sh
# ASUS TUF GAMING B550-PLUS WIFI II: the Nuvoton Super I/O chip (fans, voltages, board temps)
# is supported by the in-kernel nct6775 driver, but it isn't loaded automatically.
# Undo: pkexec rm /etc/modules-load.d/nct6775.conf
set -euo pipefail
echo nct6775 > /etc/modules-load.d/nct6775.conf
modprobe nct6775
echo "MOBO-SENSORS-DONE"
