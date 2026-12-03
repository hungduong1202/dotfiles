{config, ...}: {
  # Declarative PATH management
  home.sessionVariables = {
    ANDROID_HOME = "$HOME/Library/Android/sdk";
    CARGO_TARGET_DIR = "$HOME/cargo-target";
  };

  home.sessionPath = [
    "$HOME/bin"
    "$HOME/.local/bin"
    "$HOME/go/bin"
    "$HOME/.dotnet/tools" # `dotnet tool install -g ...`
    "$HOME/Library/Android/sdk/platform-tools"
    "$HOME/Library/Android/sdk/cmdline-tools/latest/bin"
    "$HOME/Library/Android/sdk/emulator"
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 50000;
      save = 50000;
      ignoreAllDups = true;
      ignoreSpace = true; # commands starting with a space are not saved
      share = true;
    };

    initContent = ''
      setopt AUTO_CD
    '';
  };

  home.shellAliases = {
    urldecode = "python3 -c 'import sys, urllib.parse as ul; print(ul.unquote_plus(sys.stdin.read()))'";
    urlencode = "python3 -c 'import sys, urllib.parse as ul; print(ul.quote_plus(sys.stdin.read()))'";

    n = "nvim";
    nr = "npm run";
    ws = "cd ~/workspace";
    c = "clear";
    ".." = "cd ..";
    "-" = "cd -";
    m = "make";
    md = "make deploy";
    ff = "fastfetch";
    lg = "lazygit";
    # ls/ll/la come from programs.eza, zi from zoxide, y from yazi
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultCommand = "fd --type f --hidden --exclude .git";
    fileWidgetCommand = "fd --type f --hidden --exclude .git";
    changeDirWidgetCommand = "fd --type d --hidden --exclude .git";
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  # Per-project environments: `use flake` / `use nix` in .envrc (nix-direnv caches evaluations)
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
    config.global.hide_env_diff = true;
  };

  # `nh darwin switch` / `nh search` / `nh clean`: nicer build output (nom) + package diff (nvd).
  # GC stays with nix.gc (modules/nix-core.nix), so nh's own clean service is not enabled.
  programs.nh = {
    enable = true;
    flake = "${config.home.homeDirectory}/nix-config";
  };

  # command-not-found → "provided by nixpkgs#foo"; `, foo` runs a package without installing it
  programs.nix-index = {
    enable = true;
    enableZshIntegration = true;
  };
  programs.nix-index-database.comma.enable = true;

  programs.eza = {
    enable = true;
    enableZshIntegration = true; # ls, ll, la, lt, lla aliases
    icons = "always";
    git = true;
  };

  # Shell history in SQLite (cwd, exit code, duration). Ctrl-R opens atuin (bound after fzf's);
  # Up arrow stays the plain zsh history. Local only: nothing is synced.
  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
    flags = ["--disable-up-arrow"];
    settings = {
      auto_sync = false;
      update_check = false;
      style = "compact";
      inline_height = 20;
      filter_mode_shell_up_key_binding = "session";
      enter_accept = false; # Enter puts the command on the prompt to edit; Tab too
    };
  };

  # GitHub CLI. Remotes use SSH, and git keeps osxkeychain as its credential helper.
  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = false;
    settings.git_protocol = "ssh";
  };

  programs.bat.enable = true;
  programs.btop.enable = true;
  programs.lazygit.enable = true;

  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "y"; # `y` changes cwd to the directory yazi exits in
  };
}
