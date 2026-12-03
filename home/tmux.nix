{
  pkgs,
  lib,
  ...
}: {
  programs.tmux = {
    enable = true;

    # ====== BASIC ======
    mouse = true;
    keyMode = "vi";
    prefix = "C-a";
    terminal = "tmux-256color";

    baseIndex = 1;
    escapeTime = 0;
    historyLimit = 50000;
    focusEvents = true;

    # ====== PLUGINS (NIX NATIVE) ======
    # Catppuccin theme plugin is added by the catppuccin module (home/theme.nix).
    plugins = with pkgs.tmuxPlugins;
      lib.mkMerge [
        [
          sensible
          vim-tmux-navigator
        ]
        # Resurrect + Continuum must load LAST: continuum hooks its autosave into status-right
        (lib.mkAfter [
          {
            plugin = resurrect;
            extraConfig = ''
              # No @resurrect-strategy-nvim: it expects ./Session.vim, but sessions are
              # handled by persistence.nvim (<leader>qs) — resurrect just relaunches nvim.
              set -g @resurrect-capture-pane-contents 'on'
            '';
          }
          {
            plugin = continuum;
            extraConfig = ''
              set -g @continuum-restore 'on'
              set -g @continuum-save-interval '10'
            '';
          }
        ])
      ];

    extraConfig = ''
      # ====== UI / UX ======
      set-option -g status-position top

      # Terminal (Ghostty) title: "✦ <dir> ❖ <command>"
      set-option -g set-titles on
      set-option -g set-titles-string "✦ #{b:pane_current_path} ❖ #{pane_current_command}"

      set -g pane-base-index 1
      set-option -g renumber-windows on

      # ====== ACTIVE PANE (preserve transparency) ======
      set -g pane-border-style "fg=#45475a,bg=default"        # Catppuccin surface1
      set -g pane-active-border-style "fg=#cba6f7,bg=default" # Catppuccin mauve
      # Dim text of inactive panes, keep transparent background
      set -g window-active-style "fg=terminal,bg=default"
      set -g window-style "fg=#7f849c,bg=default"             # Catppuccin overlay1

      # Sort sessions by name
      bind s choose-tree -sZ -O name

      # ====== TRUE COLOR / IMAGES ======
      set -as terminal-features ",xterm-ghostty:RGB,xterm-256color:RGB"
      set -g allow-passthrough on # image protocols (snacks.image) inside tmux
      # Pass modified keys (<C-/>, <C-Space>, <S-CR>...) through to nvim
      set -s extended-keys on
      set -as terminal-features ",xterm-ghostty:extkeys"

      # ====== SPLIT WINDOWS ======
      unbind %
      bind | split-window -h -c "#{pane_current_path}"
      unbind '"'
      bind - split-window -v -c "#{pane_current_path}"
      bind c new-window -c "#{pane_current_path}"

      # ====== TMUX SESSIONIZER ======
      bind-key f display-popup -E -w 80% -h 60% "tmux-sessionizer"

      # ====== RESIZE ======
      bind -r j resize-pane -D 5
      bind -r k resize-pane -U 5
      bind -r l resize-pane -R 5
      bind -r h resize-pane -L 5
      bind m resize-pane -Z

      # ====== COPY MODE ======
      bind-key -T copy-mode-vi v send -X begin-selection
      bind-key -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "pbcopy"
      unbind -T copy-mode-vi MouseDragEnd1Pane
      bind-key -T copy-mode-vi Escape send-keys -X cancel
    '';
  };
}
