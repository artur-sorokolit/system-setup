#!/usr/bin/env bash
set -euo pipefail
mkdir -p ~/.ssh && chmod 700 ~/.ssh
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -t ed25519 -N "" -C "artur@$(hostname)" -f ~/.ssh/id_ed25519 -q
cat > ~/.ssh/config <<'CFG'
Host *
    AddKeysToAgent yes
    IdentityFile ~/.ssh/id_ed25519

Host github.com
    User git
CFG
chmod 600 ~/.ssh/config
systemctl --user enable --now ssh-agent.socket
mkdir -p ~/.config/environment.d
echo 'SSH_AUTH_SOCK=${XDG_RUNTIME_DIR}/ssh-agent.socket' > ~/.config/environment.d/ssh-agent.conf
f=~/.config/fish/config.fish; mkdir -p "$(dirname $f)"; touch $f
grep -q SSH_AUTH_SOCK $f || printf '\n# ssh-agent (systemd user socket)\nset -gx SSH_AUTH_SOCK $XDG_RUNTIME_DIR/ssh-agent.socket\n' >> $f
export SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/ssh-agent.socket
ssh-add ~/.ssh/id_ed25519 2>/dev/null || true
grep -q '^github.com ' ~/.ssh/known_hosts 2>/dev/null || ssh-keyscan -t ed25519 github.com >> ~/.ssh/known_hosts 2>/dev/null
if [[ "$(ssh -T git@github.com 2>&1)" == *'successfully authenticated'* ]]; then
  echo "GitHub SSH OK"
else
  echo; echo "Add this key at https://github.com/settings/keys :"; echo
  cat ~/.ssh/id_ed25519.pub; echo
  if [ -t 0 ]; then read -rp "Press Enter once it's added... "; ssh -T git@github.com 2>&1 | head -1; fi
fi
