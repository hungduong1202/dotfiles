{...}: {
  xdg.configFile."ghostty/config".text = ''
    # ====================================================
    # 1. COMMON CONFIGS
    # Base settings applied to all themes
    # ====================================================
    font-family = "FiraCode Nerd Font"
    font-size = 14
    font-thicken = true
    cursor-style = bar
    cursor-style-blink = true

    # Window & Titlebar (Transparent style aligns title to center natively)
    # title=""
    # window-title-font-family="FiraCode Nerd Font"

    macos-titlebar-style = tabs
    macos-window-shadow = true
    macos-non-native-fullscreen = true
    mouse-hide-while-typing = true
    window-padding-x = 16
    window-padding-y = 16
    window-padding-balance = true

    # ====================================================
    # 2. THEMES & STYLES
    # (Only uncomment ONE of the styles below)
    # ====================================================

    # --- THEME 1: GLASSMORPHISM (macOS Blur) ---
    theme = "TokyoNight"
    background-opacity = 0.85
    background-blur-radius = 20

    # --- THEME 2: ZEN / MINIMALIST (Active) ---
    # theme = "Nord"
    # background-opacity = 1.00
    # window-decoration = false

    # --- THEME 3: HACKER / RETRO ---
    # theme = "Cyberpunk"
    # cursor-color = "#00ff00"
    # background-opacity = 0.95
  '';
}
