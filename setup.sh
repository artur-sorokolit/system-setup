#!/usr/bin/env bash
# Usage: ./setup.sh            run steps 01-06
#        ./setup.sh 04         run one step (extra args are passed through)
set -euo pipefail
cd "$(dirname "$0")"
if [ $# -gt 0 ]; then
  s=$(ls steps/"$1"-*.sh); shift; exec bash "$s" "$@"
fi
for s in steps/0[1-6]-*.sh steps/08-*.sh steps/10-*.sh steps/11-*.sh steps/12-*.sh steps/13-*.sh steps/14-*.sh; do echo "==> $s"; bash "$s"; done
echo "Done. Optional: ./setup.sh 07 /dev/<disk>  (wipes it). Then log out and back in."
