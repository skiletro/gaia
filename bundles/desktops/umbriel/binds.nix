{lib, ...}: {
  home-manager = {
    config,
    pkgs,
    ...
  }: let
    workspaceBinds =
      builtins.listToAttrs (
        map (i: {
          name = "Mod+${toString i}";
          value = "workspace-switch --index ${toString i}";
        }) (lib.range 1 9)
      )
      // builtins.listToAttrs (
        map (i: {
          name = "Mod+Shift+${toString i}";
          value = "window-move-to-workspace --index ${toString i}";
        }) (lib.range 1 9)
      );
  in {
    programs.umbriel.settings.keybinds =
      workspaceBinds
      // {
        # Apps
        "Mod+Return" = "spawn rio";
        "Mod+Space" = {action = "spawn vicinae toggle";};
        "XF86Search" = {action = "spawn vicinae toggle";};
        "Mod+F" = "spawn helium";
        "Mod+E" = "spawn luciole";
        "Mod+P" = "spawn vicinae deeplink vicinae://launch/@leonkohli/vicinae-extension-process-manager-0/processes";
        "Mod+Shift+P" = "spawn vicinae deeplink vicinae://launch/power";
        "Mod+U" = "spawn vicinae deeplink 'vicinae://launch/@skifli/vicinae-extension-protonvpn-0'";
        "Mod+Period" = "spawn vicinae deeplink vicinae://launch/core/search-emojis";
        "Mod+Shift+BackSpace" = {action = "spawn noctalia msg session lock";};
        "Mod+Shift+S" = {action = "spawn noctalia msg screenshot-region";};
        "Mod+Z" = {action = "spawn gsr-ui-cli toggle-show";};

        # Forward delete on keyboards without a dedicated Delete key
        "Mod+BackSpace" = "spawn ${lib.getExe pkgs.wtype} -k Delete";

        # Window management
        "Mod+Shift+Q" = {action = "window-close";};
        "Mod+Shift+F" = {action = "window-toggle-maximize-to-edges";};
        "Mod+Ctrl+Shift+F" = {action = "window-toggle-fullscreen";};
        "Mod+Shift+Space" = {action = "window-toggle-floating";};
        "Mod+Shift+G" = {action = "window-toggle-pinned";};
        "Mod+O" = {action = "overview-toggle";};
        "Mod+M" = {
          action = "spawn ${
            pkgs.writeShellScript "umbriel-layout-picker" ''
              choice=$(printf 'scrolling\ndwindle\nmaster\nstacking\n' | vicinae dmenu -p 'Pick a layout...') || exit 0
              [ -n "$choice" ] || exit 0
              exec ${lib.getExe' config.programs.umbriel.package "umbriel"} msg workspace-set-layout "$choice"
            ''
          }";
        };

        "Mod+Tab" = {
          action = "spawn noctalia msg window-switcher hold";
          repeat = false;
        };
        "Mod+Shift+Tab" = {
          action = "spawn noctalia msg window-switcher hold reverse";
          repeat = false;
        };

        # Resize window
        "Mod+Minus" = "window-modify-primary-extent -0.02";
        "Mod+Equal" = "window-modify-primary-extent +0.02";
        "Mod+Shift+Minus" = "window-modify-secondary-extent -0.02";
        "Mod+Shift+Equal" = "window-modify-secondary-extent +0.02";

        # Focus window
        "Mod+H" = "window-focus-left";
        "Mod+J" = "window-focus-down";
        "Mod+K" = "window-focus-up";
        "Mod+L" = "window-focus-right";
        "Mod+Left" = "window-focus-left";
        "Mod+Down" = "window-focus-down";
        "Mod+Up" = "window-focus-up";
        "Mod+Right" = "window-focus-right";

        # Move window
        "Mod+Shift+H" = "window-swap-left";
        "Mod+Shift+J" = "window-swap-next";
        "Mod+Shift+K" = "window-swap-previous";
        "Mod+Shift+L" = "window-swap-right";
        "Mod+Shift+Left" = "window-swap-left";
        "Mod+Shift+Down" = "window-swap-down";
        "Mod+Shift+Up" = "window-swap-up";
        "Mod+Shift+Right" = "window-swap-right";

        # Workspace scrolling
        "Mod+WheelUp" = {
          action = "workspace-previous";
          cooldown_ms = 150;
        };
        "Mod+WheelDown" = {
          action = "workspace-next";
          cooldown_ms = 150;
        };

        # Locked binds, work even while the screen is locked
        "XF86AudioRaiseVolume" = {
          action = "spawn noctalia msg volume-up";
          allow_when_locked = true;
        };
        "XF86AudioLowerVolume" = {
          action = "spawn noctalia msg volume-down";
          allow_when_locked = true;
        };
        "XF86AudioMute" = {
          action = "spawn noctalia msg volume-mute";
          allow_when_locked = true;
          repeat = false;
        };
        "XF86AudioMicMute" = {
          action = "spawn noctalia msg mic-mute";
          allow_when_locked = true;
          repeat = false;
        };
        "XF86AudioNext" = {
          action = "spawn noctalia msg media next";
          allow_when_locked = true;
        };
        "XF86AudioPrev" = {
          action = "spawn noctalia msg media previous";
          allow_when_locked = true;
        };
        "XF86AudioPlay" = {
          action = "spawn noctalia msg media toggle";
          allow_when_locked = true;
          repeat = false;
        };
        "XF86PowerOff" = {
          action = "spawn noctalia msg session lock";
          allow_when_locked = true;
          repeat = false;
        };
        "XF86MonBrightnessUp" = {
          action = "spawn noctalia msg brightness-up current";
          allow_when_locked = true;
        };
        "XF86MonBrightnessDown" = {
          action = "spawn noctalia msg brightness-down current";
          allow_when_locked = true;
        };
      };
  };
}
