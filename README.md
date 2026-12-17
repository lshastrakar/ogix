# Setup on the new Mac
1. Install Nix: https://install.determinate.systems/ (flakes enabled by default)
2. Copy this folder to ~/nix-config (git push/pull or scp). Edit `username`/`system` in flake.nix and git email in home.nix.
3. `nix run home-manager/master -- switch --flake ~/nix-config#<username>`   (afterwards: `hms`)
4. Install iTerm2 (`brew install --cask iterm2` or download). Put the saved plist from the old Mac in iterm2-prefs/.
5. Node: open a new shell, `nvm install 22 && nvm alias default 22`; then re-install global npm tools.
6. Create ~/.secrets.zsh (not tracked) with e.g. `export NPM_AUTH_TOKEN=...`
7. Copy ~/.gitconfig-personal, ~/.ssh, ~/.npmrc by hand (secrets).
8. nvim: first launch lets lazy.nvim restore plugins from lazy-lock.json.
