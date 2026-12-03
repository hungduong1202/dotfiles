{
  pkgs,
  lib,
  ...
}: {
  nix = {
    # Determinate uses its own daemon to manage the Nix installation that
    # conflicts with nix-darwin's native Nix management.
    #
    # TODO: set this to false if you're using Determinate Nix.
    # NOTE: Turning off this option will invalidate all of the following nix configurations,
    # and you will need to manually modify /etc/nix/nix.custom.conf to add the corresponding parameters.
    enable = true;

    package = pkgs.nix;

    settings = {
      # enable flakes globally
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      # extra substituters; https://cache.nixos.org is appended automatically by nix-darwin
      substituters = [
        "https://nix-community.cachix.org"
        "https://cache.numtide.com" # llm-agents (gitnexus, antigravity-cli)
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
      builders-use-substitutes = true;

      # 500 MiB (default 64 MiB): avoids "download buffer is full" stalls on big updates
      download-buffer-size = 524288000;
      # Don't warn on every eval of this repo with uncommitted changes
      warn-dirty = false;

      # Disable auto-optimise-store because of this issue:
      #   https://github.com/NixOS/nix/issues/7273
      # "error: cannot link '/nix/store/.tmp-link-xxxxx-xxxxx' to '/nix/store/.links/xxxx': File exists"
      auto-optimise-store = false;

      # catppuccin/nix reads its palettes / starship theme via import-from-derivation
      allow-import-from-derivation = true;
    };

    # Hard-link identical store files on a schedule (safe replacement for auto-optimise-store)
    optimise.automatic = true;

    # do garbage collection weekly to keep disk usage low
    gc = {
      automatic = lib.mkDefault true;
      options = lib.mkDefault "--delete-older-than 7d";
    };
  };
}
