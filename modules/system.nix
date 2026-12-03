_:
###################################################################################
#
#  macOS's System configuration
#
#  All the configuration options are documented here:
#    https://daiderd.com/nix-darwin/manual/index.html#sec-options
#
###################################################################################
{
  system = {
    stateVersion = 6;

    defaults = {
      menuExtraClock.Show24Hour = true;

      trackpad = {
        Clicking = true;
        TrackpadThreeFingerDrag = true;
      };

      dock = {
        autohide = true;
        autohide-delay = 0.0;
        autohide-time-modifier = 0.2;
        show-recents = false;
        mru-spaces = false; # don't rearrange spaces based on recent use
        tilesize = 48;
        expose-group-apps = true;
      };

      finder = {
        _FXShowPosixPathInTitle = true; # show full path in title
        AppleShowAllExtensions = true;
        FXEnableExtensionChangeWarning = false;
        QuitMenuItem = true; # allow quitting Finder
        ShowPathbar = true;
        ShowStatusBar = true;
      };

      NSGlobalDomain = {
        AppleShowAllExtensions = true;
        InitialKeyRepeat = 15; # faster key repeat
        KeyRepeat = 2;
        "com.apple.swipescrolldirection" = true; # natural scrolling
        ApplePressAndHoldEnabled = false; # allow key repeat for vim
        NSWindowResizeTime = 0.001; # speed up window resize animations
        AppleKeyboardUIMode = 3; # Tab moves focus between all controls
        # No smart typography / autocorrect in GUI text fields (breaks code & commands)
        NSAutomaticSpellingCorrectionEnabled = false;
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
      };

      # Recommended by AeroSpace: one Space across displays (more stable multi-monitor) and
      # windows grouped by app in Mission Control. spans-displays needs a logout to take effect.
      spaces.spans-displays = true;

      CustomUserPreferences = {
        "com.apple.desktopservices" = {
          DSDontWriteNetworkStores = true; # no .DS_Store on network volumes
          DSDontWriteUSBStores = true; # no .DS_Store on USB drives
        };
      };
    };
  };

  # TouchID for sudo; `reattach` (pam-reattach, wired up by nix-darwin) makes it work inside tmux
  security.pam.services.sudo_local.touchIdAuth = true;
  security.pam.services.sudo_local.reattach = true;

  # Create /etc/zshrc that loads the nix-darwin environment.
  # this is required if you want to use darwin's default shell - zsh
  programs.zsh.enable = true;
}
