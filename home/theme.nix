_: {
  # Catppuccin Mocha for every supported program enabled through home-manager
  # (ghostty, tmux, delta, bat, btop, lazygit, yazi, fzf, starship, eza, zsh-syntax-highlighting...)
  catppuccin = {
    enable = true;
    flavor = "mocha";
    accent = "mauve";

    # Neovim manages its own colorscheme (dotfiles/nvim/nvim/lua/plugins/ui.lua); letting the
    # module touch programs.neovim would make home-manager generate ~/.config/nvim/init.lua
    nvim.enable = false;

    tmux.extraConfig = ''
      set -g @catppuccin_window_status_style "rounded"

      # Window name = current directory
      set -g @catppuccin_window_default_text " #{b:pane_current_path}"
      set -g @catppuccin_window_current_text " #{b:pane_current_path}"
      set -g @catppuccin_window_text " #{b:pane_current_path}"

      set -g status-right-length 100
      set -g status-left-length 100
      set -g status-justify absolute-centre

      # Session + running application on the left, nothing on the right.
      # Must be set here (before continuum loads, see home/tmux.nix) so continuum can append its autosave hook.
      set -g status-left "#{E:@catppuccin_status_session}"
      set -ag status-left "#{E:@catppuccin_status_application}"
      set -g status-right ""
    '';
  };
}
