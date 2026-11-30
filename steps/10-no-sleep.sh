#!/usr/bin/env bash
# Never suspend/hibernate: masks sleep targets, disables them in sleep.conf, logind ignores idle/suspend keys.
set -euo pipefail
cd "$(dirname "$0")/.."
pkexec bash files/no-sleep.sh
