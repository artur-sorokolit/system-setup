# Unfinished steps (on the original machine, 2026-11-30)

The setup itself is done. Only publishing to GitHub is left.

- [ ] Create an empty public repo **dotfiles** at https://github.com/new (no README, no license).
- [ ] Create an empty public repo **system-setup** at https://github.com/new (no README, no license).
- [ ] Run `~/system-setup/publish.sh`. It checks SSH, then pushes both repos.
      It prints which repo is still missing if one wasn't created.
- [ ] Optional: move the screenshot shortcuts off Ctrl+Shift+1/2/3, because Ctrl+Shift also switches
      Ukrainian/Russian. Candidates: Print / Mod+Shift+S. Also consider `screenshot-path` in
      `cfg/misc.kdl` to save screenshots to ~/Pictures/Screenshots.
- [ ] Optional: a different commit email (e.g. GitHub's noreply address):
      `git config --global user.email <id>+artur-sorokolit@users.noreply.github.com`

When everything is ticked, delete this file and commit.
