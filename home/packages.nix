{
  pkgs,
  inputs,
  ...
}: let
  unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in {
  home.packages = with pkgs; [
    # 📦 Archive (curl, wget, aria2 installed via Homebrew for better macOS compat)
    zip
    unzip
    xz
    p7zip
    zstd
    gnutar
    gzip
    icu
    zlib

    # 🔍 Search
    ripgrep
    jq
    yq-go
    fd

    # 🌐 Network
    socat
    nmap

    # 🧰 Core
    gnused
    gawk
    file
    which

    # 🔐 Security
    gnupg
    openssl

    # 🌍 Web
    caddy

    # 🎨 CLI
    glow
    cowsay
    bat
    eza
    btop
    tealdeer
    yazi
    fastfetch

    # 🧠 Dev
    git
    lazygit
    unstable.tree-sitter
    statix

    # 🧱 Build
    gcc
    cmake
    pkg-config

    # 🧪 Languages
    # python3 # Managed by mise
    # nodejs_22 # Managed by mise
    flutter

    # LSP & Formatters
    alejandra
    nil
    ruff

    # 🧰 Extra
    sqlite
    readline
    rsync
    fswatch
    tree
    ffmpeg

    llvm_18
    ascii-image-converter

    nodePackages."@nestjs/cli"

    # 🤖 AI
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli

    # 🛠 Custom Scripts
    (pkgs.writeShellScriptBin "tmux-sessionizer" ''
      #!/usr/bin/env bash
      if [[ $# -eq 1 ]]; then
          selected=$1
      else
          selected=$(find ~/ ~/Documents ~/Desktop -mindepth 1 -maxdepth 2 -type d 2>/dev/null | fzf)
      fi
      if [[ -z $selected ]]; then
          exit 0
      fi
      selected_name=$(basename "$selected" | tr . _)
      tmux_running=$(pgrep tmux)
      if [[ -z $TMUX ]] && [[ -z $tmux_running ]]; then
          tmux new-session -s $selected_name -c $selected
          exit 0
      fi
      if ! tmux has-session -t=$selected_name 2> /dev/null; then
          tmux new-session -ds $selected_name -c $selected
      fi
      if [[ -z $TMUX ]]; then
          tmux attach-session -t $selected_name
      else
          tmux switch-client -t $selected_name
      fi
    '')
  ];
}
