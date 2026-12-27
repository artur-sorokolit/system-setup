#!/usr/bin/env bash
# Optional: "Niri (Liquid Glass)" SDDM session from zaroutt/Niri-glass, next to plain niri.
# Glass settings: ~/.config/niri/glass.kdl (from dotfiles). It includes config.kdl, so plain niri is unaffected.
# The overlay is written for niri 26.04 (rev 49fc611). If niri was upgraded, check the Niri-glass repo first.
set -euo pipefail
pkexec pacman -S --needed --noconfirm rust clang
S=~/.local/src; mkdir -p $S
[ -d $S/Niri-glass ] || git clone https://github.com/zaroutt/Niri-glass $S/Niri-glass
[ -d $S/niri-glass-src ] || { git clone https://github.com/niri-wm/niri $S/niri-glass-src && git -C $S/niri-glass-src checkout 49fc611; }
cd $S/Niri-glass
for f in src/render_helpers/liquid_glass.rs src/render_helpers/shaders/clipped_surface.frag src/render_helpers/background_effect.rs \
         src/render_helpers/framebuffer_effect.rs src/render_helpers/xray.rs src/render_helpers/shaders/mod.rs \
         src/render_helpers/mod.rs niri-config/src/appearance.rs; do cp $f $S/niri-glass-src/$f; done
# libdisplay-info 0.4 support, same fix as upstream niri PR #4916. Drop it once the niri rev above includes it.
grep -q 'libdisplay-info-rs' $S/niri-glass-src/Cargo.toml || cat >> $S/niri-glass-src/Cargo.toml <<'EOF'

[patch.crates-io]
libdisplay-info = { git = "https://github.com/PolyMeilex/libdisplay-info-rs", rev = "a2890463af474e4ec3f0037d54d53caba2b9f38b" }
EOF
(cd $S/niri-glass-src && cargo build --release)
$S/niri-glass-src/target/release/niri validate -c ~/.config/niri/glass.kdl
pkexec bash -c "
install -m 755 $S/niri-glass-src/target/release/niri /usr/local/bin/niri-glass
install -m 755 /usr/bin/niri-session /usr/local/bin/niri-glass-session
sed -i -e 's|niri --session|niri-glass --session|g' -e 's|niri\.service|niri-glass.service|g' /usr/local/bin/niri-glass-session
printf '[Desktop Entry]\nName=Niri (Liquid Glass)\nComment=Niri with liquid-glass background effect\nExec=/usr/local/bin/niri-glass-session\nType=Application\nDesktopNames=niri\n' > /usr/share/wayland-sessions/niri-glass.desktop"
mkdir -p ~/.local/share/systemd/user
sed -e 's|^ExecStart=niri --session|ExecStart=/usr/local/bin/niri-glass --session|' \
    -e 's|^Description=.*|Description=Niri (Liquid Glass) - scrollable-tiling Wayland compositor|' \
    -e 's|^\[Service\]|[Service]\nEnvironment=NIRI_CONFIG=%h/.config/niri/glass.kdl\nEnvironment=RUST_LOG=niri=info,niri::render_helpers::background_effect=error|' \
    /usr/lib/systemd/user/niri.service > ~/.local/share/systemd/user/niri-glass.service
systemctl --user daemon-reload
echo "Log out and pick 'Niri (Liquid Glass)' in SDDM."
