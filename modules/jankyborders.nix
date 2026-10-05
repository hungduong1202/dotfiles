{pkgs, ...}: {
  services.jankyborders = {
    enable = true;
    package = pkgs.jankyborders;

    # Colors (HEX format with alpha channel: 0xAARRGGBB)
    active_color = "0xffcba6f7"; # Catppuccin Mocha mauve (matches tmux active pane border)
    inactive_color = "0x44585b70"; # Catppuccin Mocha surface2, mostly transparent

    width = 5.0;
    style = "round";
    hidpi = true;
    ax_focus = true;
  };
}
