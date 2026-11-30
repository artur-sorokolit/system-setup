#!/bin/bash
# Run with:  pkexec bash ~/system-setup/files/sddm/install-sddm-theme.sh
# Installs the minimal Limine-style SDDM theme (where-is-my-sddm-theme, Qt6) and makes it the default.
# Undo: pkexec rm /etc/sddm.conf.d/10-theme.conf
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
pacman -S --needed --noconfirm qt6-5compat qt6-svg ttf-jetbrains-mono-nerd
rm -rf /usr/share/sddm/themes/where_is_my_sddm_theme
cp -r "$HERE/where_is_my_sddm_theme" /usr/share/sddm/themes/
chmod -R u=rwX,go=rX /usr/share/sddm/themes/where_is_my_sddm_theme
mkdir -p /etc/sddm.conf.d
cat > /etc/sddm.conf.d/10-theme.conf <<'EOF'
[Theme]
Current=where_is_my_sddm_theme

[Users]
RememberLastUser=true
RememberLastSession=true
EOF
echo "SDDM-THEME-DONE"
