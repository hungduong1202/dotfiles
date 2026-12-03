{
  lib,
  pkgs-unstable,
  ...
}: let
  # QWERT live on the main monitor, ASDFG on the secondary one (fall back to main with 1 monitor)
  mainWorkspaces = ["Q" "W" "E" "R" "T"];
  secondaryWorkspaces = ["A" "S" "D" "F" "G"];
  workspaces = mainWorkspaces ++ secondaryWorkspaces;

  # Generate "alt-<key>" / "alt-shift-<key>" bindings for every workspace
  workspaceBindings = lib.listToAttrs (lib.concatMap (ws: let
      key = lib.toLower ws;
    in [
      (lib.nameValuePair "alt-${key}" "workspace ${ws}")
      (lib.nameValuePair "alt-shift-${key}" "move-node-to-workspace ${ws}")
    ])
    workspaces);
in {
  services.aerospace = {
    enable = true;
    package = pkgs-unstable.aerospace;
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

      workspace-to-monitor-force-assignment =
        lib.genAttrs mainWorkspaces (_: ["main" "secondary"])
        // lib.genAttrs secondaryWorkspaces (_: ["secondary" "main"]);

      # Keep the mouse on the focused monitor
      on-focused-monitor-changed = ["move-mouse monitor-lazy-center"];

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

        # Floating dialog popups: anchor the whole title so editor tabs like "settings.json" or
        # "OpenAPI spec" don't match
        {
          "if".window-title-regex-substring = "^(Open|Save|Save As|Preferences|Settings|Find|Replace|Find and Replace|Confirm|Alert|Warning|Go To.*)$";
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

      mode.main.binding =
        workspaceBindings
        // {
          # Layout / Focus navigation
          "alt-h" = "focus left";
          "alt-j" = "focus down";
          "alt-k" = "focus up";
          "alt-l" = "focus right";

          "alt-shift-h" = "move left";
          "alt-shift-j" = "move down";
          "alt-shift-k" = "move up";
          "alt-shift-l" = "move right";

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
          "alt-shift-semicolon" = "mode service";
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

      # Service mode: recover from a messed up layout
      mode.service.binding = {
        "r" = ["flatten-workspace-tree" "mode main"]; # reset layout
        "f" = ["layout floating tiling" "mode main"]; # toggle floating
        "backspace" = ["close-all-windows-but-current" "mode main"];
        "esc" = ["reload-config" "mode main"];
      };
    };
  };
}
