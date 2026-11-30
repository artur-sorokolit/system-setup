#!/usr/bin/env bash
set -euo pipefail
git config --global user.name "Artur Sorokolit"
git config --global init.defaultBranch main
if [ -z "$(git config --global user.email || true)" ]; then
  if [ -n "${GIT_EMAIL:-}" ]; then git config --global user.email "$GIT_EMAIL"
  elif [ -t 0 ]; then read -rp "Git commit email: " e; git config --global user.email "$e"
  else echo "Set GIT_EMAIL=<email> and re-run this step."; exit 1; fi
fi
