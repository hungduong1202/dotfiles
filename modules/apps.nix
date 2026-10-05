{
  pkgs,
  inputs,
  ...
}: {
  ##########################################################################
  #
  #  Install all apps and packages here.
  #
  #TODO: Feel free to modify this file to fit your needs.
  #
  ##########################################################################

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Install packages from nix's official package repository.
  #
  # The packages installed here are available to all users, and are reproducible across machines, and are rollbackable.
  # But on macOS, it's less stable than homebrew.
  #
  # Related Discussion: https://discourse.nixos.org/t/darwin-again/29331
  environment.systemPackages = with pkgs; [
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.gitnexus
    just # use Justfile to simplify nix-darwin's commands
  ];

  # Cài đặt Fonts
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.meslo-lg
    nerd-fonts.fira-code
  ];

  # TODO To make this work, homebrew need to be installed manually, see https://brew.sh
  #
  # The apps installed by homebrew are not managed by nix, and not reproducible!
  # But on macOS, homebrew has a much larger selection of apps than nixpkgs, especially for GUI apps!
  homebrew = {
    enable = true;

    onActivation = {
      # Keep activation fast & reproducible — upgrade manually via `make brew-upgrade`
      autoUpdate = false;
      upgrade = false;
      # "uninstall"/"zap" make nix-darwin pass `brew bundle --cleanup`, which newer Homebrew rejects
      # ("Calling the `--cleanup` switch is disabled"). Remove unlisted packages manually instead.
      cleanup = "none";
    };

    # Applications to install from Mac App Store using mas.
    # You need to install all these Apps manually first so that your apple account have records for them.
    # otherwise Apple Store will refuse to install them.
    # For details, see https://github.com/mas-cli/mas
    masApps = {
      # TODO Feel free to add your favorite apps here.

      # Xcode = 497799835;
      # Wechat = 836500024;
      # QQ = 451108668;
    };

    # taps = [
    # ];

    # `brew install`
    # TODO Feel free to add your favorite apps here.
    brews = [
      "wget" # download tool
      "curl" # no not install curl via nixpkgs, it's not working well on macOS!
      "aria2" # download tool
      "httpie" # http client
      "mole"
      "xcode-build-server" # BSP for clangd on Xcode projects (not in nixpkgs)
    ];

    # `brew install --cask`
    # TODO Feel free to add your favorite apps here.
    casks = [
      "ghostty"
      "firefox@developer-edition"
      "dbeaver-community"
    ];
  };
}
