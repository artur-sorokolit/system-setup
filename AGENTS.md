# Agent instructions: configure a fresh CachyOS + niri machine

You are setting up a new machine for Artur to match his existing setup. Work through the steps
below **in order**. Each step has a script in `steps/` that is idempotent (safe to re-run).
Read each script before running it. Run `./setup.sh <step>` or the script directly.

Ask the user for their password through a GUI prompt: use `pkexec` (already done in the scripts),
never ask them to type a password into the chat.

## Assumptions
- OS: CachyOS installed with the **niri + Noctalia** edition (`cachyos-niri-noctalia`).
- User shell: fish. Package helper: `paru` (for AUR, e.g. google-chrome).
- Dotfiles live in a separate repo: `git@github.com:artur-sorokolit/dotfiles.git`
  (HTTPS fallback before SSH works: `https://github.com/artur-sorokolit/dotfiles.git`).

## Before you start
If `TODO.md` exists, read it first and tell the user what's still open. (Both repos are on GitHub.) If a repo is ever missing on GitHub
yet, the user must create them (empty, public) at https://github.com/new, then run `./publish.sh`.
You cannot create GitHub repos: there's no `gh` CLI or token.

## Steps

| # | Script | What it does | Needs user? |
|---|--------|--------------|-------------|
| 1 | `steps/01-packages.sh` | Installs kitty, matugen, JetBrainsMono Nerd font, git, Zed editor (`zeditor`, fish `zed`), google-chrome | password |
| 2 | `steps/02-ssh.sh` | Creates `~/.ssh/id_ed25519` if missing, enables systemd `ssh-agent.socket`, sets `SSH_AUTH_SOCK`, writes `~/.ssh/config` | **yes**: show the public key, user adds it at github.com/settings/keys, wait for confirmation, then `ssh -T git@github.com` must greet `artur-sorokolit` |
| 3 | `steps/03-git.sh` | Global git identity (name Artur Sorokolit, branch main) | asks for commit email if not set |
| 4 | `steps/04-dotfiles.sh` | Clones dotfiles to `~/dotfiles` and runs its `install.sh` (symlinks niri, kitty, matugen, kitty-wal) | password |
| 5 | `steps/05-monitor.sh` | Picks the highest refresh rate at native resolution for each output and writes `~/.config/niri/cfg/display.kdl` | confirm the chosen mode |
| 6 | `steps/06-kitty-colors.sh` | Generates kitty colors from the current wallpaper (`kitty-wal`) and sets the Noctalia hook "On Wallpaper Changed" to run it automatically | no |
| 8 | `steps/08-cooler-display.sh` | Thermalright Assassin X 120R Digital (USB 0416:8001): installs trcc-linux from its GitHub release (checksum-verified), user service `trcc.service` shows CPU temp | password |
| 9 | `steps/09-niri-glass.sh` | Optional: builds zaroutt/Niri-glass (niri 26.04 + liquid glass) and adds a "Niri (Liquid Glass)" SDDM session that reads `~/.config/niri/glass.kdl` | password; ask the user first if they want it |
| 10 | `steps/10-no-sleep.sh` | Manual sleep only: suspend (S3 deep) via Mod+Shift+Z or Noctalia session menu, never automatic (`IdleAction=ignore`, Noctalia idle off), hibernate masked; `files/sleep-lights` hook turns cooler LEDs off during sleep. BIOS: LED lighting in sleep state = Off | password |
| 11 | `steps/11-sddm-theme.sh` | Limine-style SDDM theme: where-is-my-sddm-theme (vendored in `files/sddm/`, MIT), black + JetBrains Mono, session list shown, remembers last session | password |
| 12 | `steps/12-mobo-sensors.sh` | Loads `nct6775` at boot if the board is in its ASUS list (fans/voltages in `sensors`) | password |
| 13 | `steps/13-noctalia.sh` | Checks Noctalia: plugins **Arch Updater** (`yuuto/arch-updater`, community) + **Bitwarden** (official), Arch Updater widget on the bar, bar opacity ~0.8. Lists what's missing | **yes**: Noctalia has no CLI to install plugins. Tell the user the clicks the script prints, wait, re-run until it passes |
| 14 | `steps/14-cursors.sh` | Noctalia plugin **Cursor** (`vn1k/cursor`, community) with a bar button, 24 Dota 2 cursor themes + Warcraft III in `~/.local/share/icons`, `win2xcur` (AUR) for previews | password; Noctalia must be running; the user picks the theme in the panel |
| 7 | `steps/07-storage-disk.sh` | **DESTRUCTIVE.** Formats a second disk as btrfs and mounts it at `~/storage` via fstab | **yes, always**: see below |

### Step 7 rules (data loss risk)
- Run `lsblk -o NAME,SIZE,MODEL,FSTYPE,LABEL,MOUNTPOINTS` and show the user what is on each disk.
- Never pick the disk holding `/` or `/boot`. Never guess: the user must name the device
  (e.g. `/dev/nvme1n1`) and explicitly confirm wiping it.
- If the disk already has a btrfs filesystem labeled `storage`, skip formatting and only add the
  fstab entry: run with `--no-format`.
- Run: `steps/07-storage-disk.sh /dev/<disk> --yes` (only after the user confirmed that device in chat), or `--no-format`.

## After all steps
- `niri validate` must print "config is valid".
- Ask the user to log out and back in (environment.d + fish changes, ssh-agent).
- Verify with the user:
  - **Mod+Q** opens kitty, **Mod+D** opens the launcher, **Mod+F** maximizes the column.
  - **Alt+Shift** switches Latin/Cyrillic, **Ctrl+Shift** switches Ukrainian/Russian.
  - kitty has the cursor trail and blur.

## What the setup contains (reference)
- **kitty**: style from ilyamiro/imperative-dots: cursor trail, blur, 12px padding, no decorations,
  JetBrainsMono Nerd Font. Colors come from the wallpaper via matugen (`kitty-wal`), re-run automatically by the Noctalia `hooks.wallpaper_changed` hook. The Noctalia shell theme stays on its own built-in theme (Dracula). Noctalia's wallpaper theming is deliberately not used.
- **niri keybinds**: Mod+Q / Mod+Return kitty, Mod+B Chrome, Mod+D launcher, Mod+F maximize
  column, Mod+M maximize to edges, Alt+F4 close window, Mod+Shift+1/2/3 screenshot area/screen/window
  (clipboard only).
- **Windows** open maximized (`open-maximized true` in `cfg/rules.kdl`).
- **Keyboard**: custom XKB keymap `~/.config/niri/xkb/layouts.xkb`, groups gb/ua/ru/gb. The 4th group
  (a second gb) is how the keymap remembers that Russian was the last Cyrillic layout. Keep it. The layout
  switches on key press because niri loads keymaps in text format v1, which has no `lockOnRelease`.
- **Disk**: second NVMe → btrfs, label `storage`, `compress=zstd:1,noatime,nofail`, at `~/storage`.

- **Liquid glass**: separate session "Niri (Liquid Glass)" (niri-glass binary) loading `glass.kdl` via
  NIRI_CONFIG. Built by hand, so a system update can break it (libdisplay-info 0.4 did): check
  `ldd /usr/local/bin/niri-glass`, then re-run step 9. Never put `liquid-glass` blocks in `config.kdl` or `cfg/*`: plain niri can't parse them.
- **Cooler display**: `trcc.service` (user) runs `trcc daemon`. Any `trcc` CLI call auto-spawns a daemon
  if none is running, which blocks the service. Fix with `trcc kill && systemctl --user restart trcc`.

- **Drivers**: all hardware uses in-kernel drivers; CachyOS `chwd` profile `amd` installs mesa,
  vulkan-radeon (+lib32), amd-ucode, linux-firmware. Nothing extra to download. Hardware of the
  original machine: Ryzen 5 5600, ASUS TUF GAMING B550-PLUS WIFI II, Radeon RX Vega 64,
  Realtek RTL8125 2.5GbE + RTL8852BE Wi-Fi.

- **Noctalia**: theme Dracula (built-in), bar background opacity 0.8, bar layout and plugins in
  `files/noctalia/settings.reference.toml`. Noctalia owns `~/.local/state/noctalia/settings.toml` and
  rewrites it, so never copy the reference over it: compare only. Arch Updater: Flatpak check off
  (flatpak not installed), AUR via paru. Keyboard layout popup (OSD) off:
  `osd.kinds.keyboard_layout = false`, set by step 13 with `noctalia msg config-set`.

- **Cursors**: chosen in the Noctalia Cursor panel. Its first Apply appends `include "cursor.kdl"` to niri's
  `config.kdl`; that file overrides the `cursor` block in `cfg/misc.kdl`.

## Changing things later
After changing anything on the machine, update this file and the matching step script, then run
`./publish.sh`.
Configs are symlinked from `~/dotfiles`. Edit, then `cd ~/dotfiles && git commit -am ... && git push`.
