{pkgs, ...}: {
  services.jankyborders = {
    enable = true;
    package = pkgs.jankyborders;

    # Colors (HEX format with alpha channel: 0xAARRGGBB)
    active_color = "0xff7aa2f7"; # Vibrant TokyoNight accent color
    inactive_color = "0x44414560"; # Subtle transparent dark border

    width = 5.0;
    style = "round";
    hidpi = true;
    ax_focus = true;
  };
}
