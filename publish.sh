#!/usr/bin/env bash
# Push ~/dotfiles and ~/system-setup to GitHub (artur-sorokolit).
# The two repos must already exist on GitHub as EMPTY repos (no README):
#   https://github.com/new  ->  "dotfiles"      (public)
#   https://github.com/new  ->  "system-setup"  (public)
set -uo pipefail
export SSH_AUTH_SOCK=${SSH_AUTH_SOCK:-$XDG_RUNTIME_DIR/ssh-agent.socket}
[[ "$(ssh -T git@github.com 2>&1)" == *'successfully authenticated'* ]] \
  || { echo "GitHub SSH not working; run steps/02-ssh.sh first"; exit 1; }
rc=0
for repo in dotfiles system-setup; do
  dir=~/$repo; url=git@github.com:artur-sorokolit/$repo.git
  git -C "$dir" remote get-url origin &>/dev/null || git -C "$dir" remote add origin "$url"
  if ! git -C "$dir" ls-remote origin &>/dev/null; then
    echo "!! $repo does not exist on GitHub yet: create it at https://github.com/new (empty, no README)"
    rc=1; continue
  fi
  git -C "$dir" push -u origin main && echo "OK $repo pushed"
done
exit $rc
