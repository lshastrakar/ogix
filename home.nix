{ config, pkgs, lib, username, ... }:

let
  # Where this repo lives on the new laptop. Used for live (editable) symlinks.
  repo = "${config.home.homeDirectory}/nix-config";
in
{
  home.username = username;
  home.homeDirectory = "/Users/${username}";
  home.stateVersion = "25.05";
  programs.home-manager.enable = true;

  # ------------------------------------------------------------------
  # Packages (the CLI tools from your `brew list`, minus transitive deps)
  # ------------------------------------------------------------------
  home.packages = with pkgs; [
    nvm-sh        # nvm itself; sourced in zsh below
    nodejs_22     # fallback node on PATH before any `nvm use` (system default)
    fd
    gh
    git-lfs
    glow
    helix
    htop
    wget
    gnupg
    kubectl       # brew: kubernetes-cli
    awscli2
    mkcert
    pipx
    uv
    maple-mono.NF # brew cask: font-maple-mono-nf (see README note if font doesn't show up)
    # Not migrated (add if you want): docker, postgresql_17, cocoapods, ruby, 1password-cli
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    NVM_DIR = "${config.home.homeDirectory}/.nvm";
  };
  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/.npm-global/bin"
  ];

  # ------------------------------------------------------------------
  # zsh (no oh-my-zsh)
  # ------------------------------------------------------------------
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;       # was OMZ zsh-autosuggestions
    syntaxHighlighting.enable = true;   # was OMZ zsh-syntax-highlighting
    history = {
      size = 100000;
      save = 100000;
      ignoreAllDups = true;
      share = true;
    };

    shellAliases = {
      # yours
      fvi = ''nvim "$(fzf)"'';
      sourcerc = "source ~/.zshrc";
      vim = "nvim";
      tm = "tmux";
      econf = "nvim ${repo}/home.nix";
      gc-dev = "~/.config/scripts/gc-dev.sh > /dev/null 2>&1 & disown";
      eam-dev = "~/.config/scripts/eam-develop.sh";
      work = "~/.config/scripts/work.sh";
      claude-auto = "claude --allow-dangerously-skip-permissions --permission-mode auto";
      workspace = "cd ~/workspace";
      hms = "home-manager switch --flake ${repo}";

      # the handful of OMZ `git` plugin aliases worth keeping
      g = "git";
      gst = "git status";
      gco = "git checkout";
      gcb = "git checkout -b";
      gd = "git diff";
      ga = "git add";
      gaa = "git add --all";
      gcmsg = "git commit -m";
      gp = "git push";
      gl = "git pull";
      glog = "git log --oneline --decorate --graph";
    };

    initContent = ''
      # vi-mode (was OMZ vi-mode plugin)
      bindkey -v
      export KEYTIMEOUT=1

      # nvm
      [ -s "${pkgs.nvm-sh}/share/nvm/nvm.sh" ] && source "${pkgs.nvm-sh}/share/nvm/nvm.sh"
      [ -s "${pkgs.nvm-sh}/share/nvm/bash_completion" ] && source "${pkgs.nvm-sh}/share/nvm/bash_completion"

      # iTerm2 shell integration (skip inside Neovim)
      if [ -z "$NVIM_LISTEN_ADDRESS" ]; then
        test -e "$HOME/.iterm2_shell_integration.zsh" && source "$HOME/.iterm2_shell_integration.zsh"
      fi

      # Machine-local secrets (NPM_AUTH_TOKEN etc). Untracked; create by hand.
      [ -f "$HOME/.secrets.zsh" ] && source "$HOME/.secrets.zsh"
    '';
  };

  # Prompt: you already had starship installed (robbyrussell look-alike is the default-ish)
  programs.starship.enable = true;

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  # (Optional) zplug instead of the native plugin options above:
  #   programs.zsh.zplug = {
  #     enable = true;
  #     plugins = [
  #       { name = "zsh-users/zsh-autosuggestions"; }
  #       { name = "zsh-users/zsh-syntax-highlighting"; tags = [ "defer:2" ]; }
  #     ];
  #   };
  # and drop autosuggestion/syntaxHighlighting. The native options are faster
  # and pinned by flake.lock, so they're the default here.

  # ------------------------------------------------------------------
  # tmux
  # ------------------------------------------------------------------
  programs.tmux = {
    enable = true;
    prefix = "C-a";
    keyMode = "vi";
    mouse = true;
    historyLimit = 100000;
    escapeTime = 10;
    terminal = "screen-256color";
    sensibleOnTop = false;
    extraConfig = ''
      set -ga terminal-overrides ",xterm-256color:RGB"
      set -ga terminal-features "*:hyperlinks"
      bind C-a send-prefix

      # copy (macOS: pbcopy instead of xclip)
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel 'pbcopy'
      bind -T copy-mode-vi Enter send-keys -X cancel
      bind-key -nr C-y run "tmux show-buffer | pbcopy"

      set -g set-titles on
      set -g set-titles-string "#T"
      set-option -g focus-events on

      # pane movement with vi keys
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R

      # ---- Gruvbox dark hard ----
      set-option -g status-style "fg=#bdae93,bg=#3c3836"
      set-window-option -g window-status-style "fg=#bdae93,bg=#3c3836"
      set-window-option -g window-status-current-style "fg=#3c3836,bg=#d5c4a1,bold"
      set-option -g pane-border-style "fg=#504945"
      set-option -g pane-active-border-style "fg=#fabd2f,bg=#3c3836,bold"
      set-option -g message-style "fg=#d5c4a1,bg=#3c3836"
      set-option -g display-panes-active-colour "#b8bb26"
      set-option -g display-panes-colour "#fabd2f"
      set-window-option -g clock-mode-colour "#b8bb26"
      set-window-option -g mode-style "fg=#bdae93,bg=#504945"
      set-window-option -g window-status-bell-style "fg=#3c3836,bg=#fb4934"

      set-option -g status-right-length 120
      set-option -g status-right '#[fg=#282828,bg=#8ec07c] #(~/.config/tmux/scripts/git-status-tmux "#{pane_current_path}") #[fg=#282828,bg=#b8bb26] #(~/.config/scripts/tmux-path "#{pane_current_path}") #[fg=#282828,bg=#fabd2f] %b %d %Y #[fg=#282828,bg=#83a598] %H:%M '
    '';
  };

  # ------------------------------------------------------------------
  # git
  # ------------------------------------------------------------------
  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user.name = "Lokesh Shastrakar";
      user.email = "CHANGE-ME@example.com"; # copy from ~/.gitconfig on the old laptop
      core.autocrlf = "input";
      rerere.enabled = true;
    };
    includes = [
      { condition = "gitdir:~/workspace/j4ys/"; path = "~/.gitconfig-personal"; }
    ];
  };

  # ------------------------------------------------------------------
  # Scripts + editor config
  # ------------------------------------------------------------------
  home.file.".config/scripts/eam-develop.sh".source = ./scripts/eam-develop.sh;
  home.file.".config/scripts/gc-dev.sh".source = ./scripts/gc-dev.sh;
  home.file.".config/scripts/tmux-path".source = ./scripts/tmux-path;
  home.file.".config/scripts/work.sh".source = ./scripts/work.sh;
  home.file.".config/tmux/scripts/git-status-tmux".source = ./tmux-scripts/git-status-tmux;
  # (copied scripts keep their executable bit from the repo files; run `chmod +x scripts/* tmux-scripts/*` once)

  # nvim: live symlink so lazy.nvim can write lazy-lock.json
  xdg.configFile."nvim".source = config.lib.file.mkOutOfStoreSymlink "${repo}/nvim";

  # ------------------------------------------------------------------
  # iTerm2: point it at a prefs folder inside this repo.
  # On the OLD laptop: iTerm2 > Settings > General > Settings >
  #   "Load settings from a custom folder" = ~/nix-config/iterm2-prefs, then
  #   "Save changes" = Automatically. Commit the resulting plist.
  # ------------------------------------------------------------------
  targets.darwin.defaults."com.googlecode.iterm2" = {
    PrefsCustomFolder = "${repo}/iterm2-prefs";
    LoadPrefsFromCustomFolder = true;
  };
}
