# system-setup

Rebuilds my CachyOS + niri + Noctalia desktop on a new machine. It's written for a coding agent
(Claude Code etc.), and a person can run it too.

**With an agent:** clone this repo, open the agent in it, and say *"set up this machine"*.
It follows [AGENTS.md](AGENTS.md).

**By hand:**
```sh
git clone https://github.com/artur-sorokolit/system-setup.git ~/system-setup
cd ~/system-setup
./setup.sh            # steps 1-6 (step 2 pauses so you can add the SSH key to GitHub)
./setup.sh 07 /dev/nvme1n1   # optional, WIPES that disk and mounts it at ~/storage
```

Not on GitHub yet? See [TODO.md](TODO.md), then run `./publish.sh`.

Configs themselves live in [dotfiles](https://github.com/artur-sorokolit/dotfiles).
