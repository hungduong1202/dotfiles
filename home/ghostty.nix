_: {
  # Ghostty itself is installed as a Homebrew cask (modules/apps.nix); theme comes from catppuccin (home/theme.nix)
  programs.ghostty = {
    enable = true;
    package = null;
    enableZshIntegration = true;

    settings = {
      font-family = "FiraCode Nerd Font";
      font-size = 14;
      font-thicken = true;
      cursor-style = "bar";
      cursor-style-blink = true;

      macos-titlebar-style = "tabs";
      macos-window-shadow = true;
      macos-non-native-fullscreen = true;
      mouse-hide-while-typing = true;
      window-padding-x = 16;
      window-padding-y = 16;
      window-padding-balance = true;

      # Glassmorphism (macOS blur)
      background-opacity = 0.85;
      background-blur-radius = 20;
    };
  };
}
