{
  config,
  pkgs,
  ...
}: {
  # Declarative PATH management (replaces manual export in initContent)
  home.sessionVariables = {
    ANDROID_HOME = "$HOME/Library/Android/sdk";
    CARGO_TARGET_DIR = "$HOME/cargo-target";
  };

  home.sessionPath = [
    "$HOME/bin"
    "$HOME/.local/bin"
    "$HOME/go/bin"
    "$HOME/Library/Android/sdk/platform-tools"
    "$HOME/Library/Android/sdk/cmdline-tools/latest/bin"
    "$HOME/Library/Android/sdk/emulator"
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history.size = 10000;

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
    ls = "eza --icons=always";
    ll = "eza -l --icons=always";
    la = "eza -la --icons=always";
    ".." = "cd ..";
    "-" = "cd -";
    m = "make";
    md = "make deploy";
    zi = "z -i";
    y = "yazi";
    ff = "fastfetch";
    lg = "lazygit";
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  # Replaces manual `eval "$(zoxide init zsh)"` in initContent
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
}
