{
  pkgs,
  pkgs-unstable,
  inputs,
  ...
}: {
  # CLI tools with home-manager modules (bat, eza, btop, lazygit, yazi, fzf, zoxide, direnv)
  # are enabled in home/shell.nix so they get shell integration + catppuccin theming.
  home.packages = with pkgs; [
    # 📦 Archive (curl, wget, aria2 installed via Homebrew for better macOS compat)
    zip
    unzip
    xz
    p7zip
    zstd
    gnutar
    gzip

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
    tealdeer
    fastfetch

    # 🧠 Dev
    pkgs-unstable.tree-sitter
    statix
    deadnix

    # 🧱 Build (C compiler: Apple clang from Xcode — do not add gcc, it shadows `cc`)
    # Libraries (zlib, icu, readline...) belong in per-project devShells / direnv, not in the profile.
    cmake
    pkg-config
    ninja

    # 🧪 Languages (node, python, rust, java, dotnet... are managed by mise — home/mise.nix)
    flutter

    # LSP & Formatters (shared by Neovim, see dotfiles/nvim/nvim/lua/plugins/lsp.lua)
    alejandra
    nil
    ruff
    llvm_18
    clang-tools
    roslyn-ls # C# LSP (Microsoft.CodeAnalysis.LanguageServer)

    # 🧰 Extra
    sqlite
    rsync
    fswatch
    tree
    ffmpeg
    ascii-image-converter

    # 🤖 AI
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli

    # 🛠 Custom Scripts
    # .NET debug adapter for nvim-dap. Wrapped because the package dumps ~70 DLLs into bin/
    (pkgs.writeShellScriptBin "netcoredbg" ''
      exec ${pkgs.netcoredbg}/bin/netcoredbg "$@"
    '')
    (pkgs.writeShellApplication {
      name = "tmux-sessionizer";
      runtimeInputs = [fd fzf tmux]; # pgrep comes from macOS
      text = builtins.readFile ../scripts/tmux-sessionizer.sh;
    })
  ];
}
