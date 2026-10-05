{pkgs, ...}: {
  services.aerospace = {
    enable = true;
    settings = {
      accordion-padding = 30;
      default-root-container-layout = "tiles";
      default-root-container-orientation = "auto";

      gaps = {
        inner.horizontal = 8;
        inner.vertical = 8;
        outer.left = 8;
        outer.right = 8;
        outer.top = 8;
        outer.bottom = 8;
      };

      # Auto-assign Workspaces when 2 monitors are connected (fallback to main when 1 monitor)
      # Main monitor: Q, W, E, R, T
      # Secondary monitor: A, S, D, F, G
      workspace-to-monitor-force-assignment = {
        "Q" = ["main" "secondary"];
        "W" = ["main" "secondary"];
        "E" = ["main" "secondary"];
        "R" = ["main" "secondary"];
        "T" = ["main" "secondary"];
        "A" = ["secondary" "main"];
        "S" = ["secondary" "main"];
        "D" = ["secondary" "main"];
        "F" = ["secondary" "main"];
        "G" = ["secondary" "main"];
      };

      # Default app workspace & floating assignments
      on-window-detected = [
        # Floating system & utility apps
        {
          "if".app-id = "com.apple.systempreferences";
          run = "layout floating";
        }
        {
          "if".app-id = "com.apple.calculator";
          run = "layout floating";
        }
        {
          "if".app-id = "com.apple.ActivityMonitor";
          run = "layout floating";
        }
        {
          "if".app-id = "com.apple.keychainaccess";
          run = "layout floating";
        }
        {
          "if".app-id = "com.apple.archiveutility";
          run = "layout floating";
        }
        {
          "if".app-id = "com.1password.1password";
          run = "layout floating";
        }
        {
          "if".app-id = "cc.ffitch.shottr";
          run = "layout floating";
        }

        # Floating dialog popups (Open, Save, Settings, Find, Replace, Confirm...)
        {
          "if".window-title-regex-substring = "Open|Save|Preferences|Settings|Dialog|Find|Replace|Confirm|Alert|Warning|Prompt|Format|Go To";
          run = "layout floating";
        }

        # Workspace assignments
        {
          "if".app-id = "org.mozilla.firefoxdeveloperedition";
          run = "move-node-to-workspace D";
        }
        {
          "if".app-id = "com.microsoft.teams2";
          run = "move-node-to-workspace Q";
        }
        {
          "if".app-id = "com.mitchellh.ghostty";
          run = "move-node-to-workspace S";
        }
        {
          "if".app-id = "com.postmanlabs.mac";
          run = "move-node-to-workspace F";
        }
      ];

      mode.main.binding = {
        # Layout / Focus navigation
        "alt-h" = "focus left";
        "alt-j" = "focus down";
        "alt-k" = "focus up";
        "alt-l" = "focus right";

        "alt-shift-h" = "move left";
        "alt-shift-j" = "move down";
        "alt-shift-k" = "move up";
        "alt-shift-l" = "move right";

        # Workspaces navigation (QWERT for Main, ASDFG for Secondary)
        "alt-q" = "workspace Q";
        "alt-w" = "workspace W";
        "alt-e" = "workspace E";
        "alt-r" = "workspace R";
        "alt-t" = "workspace T";
        "alt-a" = "workspace A";
        "alt-s" = "workspace S";
        "alt-d" = "workspace D";
        "alt-f" = "workspace F";
        "alt-g" = "workspace G";

        # Move node to workspace
        "alt-shift-q" = "move-node-to-workspace Q";
        "alt-shift-w" = "move-node-to-workspace W";
        "alt-shift-e" = "move-node-to-workspace E";
        "alt-shift-r" = "move-node-to-workspace R";
        "alt-shift-t" = "move-node-to-workspace T";
        "alt-shift-a" = "move-node-to-workspace A";
        "alt-shift-s" = "move-node-to-workspace S";
        "alt-shift-d" = "move-node-to-workspace D";
        "alt-shift-f" = "move-node-to-workspace F";
        "alt-shift-g" = "move-node-to-workspace G";

        # Monitor & Workspace switching helpers
        "alt-tab" = "workspace-back-and-forth";
        "alt-period" = "focus-monitor --wrap-around next";
        "alt-shift-period" = "move-node-to-monitor --wrap-around next";
        "alt-shift-tab" = "move-workspace-to-monitor --wrap-around next";

        # Layout toggles & Resize
        "alt-slash" = "layout tiles horizontal vertical";
        "alt-comma" = "layout accordion horizontal vertical";
        "alt-shift-space" = "layout floating tiling";

        # Quick Window Resize
        "alt-minus" = "resize smart -50";
        "alt-equal" = "resize smart +50";
        "alt-semicolon" = "mode resize";
      };

      # Dedicated Resize Mode
      mode.resize.binding = {
        "h" = "resize width -50";
        "j" = "resize height +50";
        "k" = "resize height -50";
        "l" = "resize width +50";
        "minus" = "resize smart -50";
        "equal" = "resize smart +50";
        "enter" = "mode main";
        "esc" = "mode main";
      };
    };
  };
}
