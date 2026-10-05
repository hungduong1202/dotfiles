{
  pkgs-unstable,
  config,
  ...
}: let
  dotfiles = "${config.home.homeDirectory}/nix-config/dotfiles";
in {
  # 🧠 Neovim
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    vimAlias = true;
    package = pkgs-unstable.neovim-unwrapped;
  };

  # Out-of-store symlink so edits in the repo apply without a rebuild
  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/nvim/nvim";
}
