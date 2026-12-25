{lib, ...}: {
  requires = ["desktops.umbriel"];

  nixos = {
    config,
    pkgs,
    ...
  }: let
    monitor = "DP-3";
    outputMode = pkgs.writeShellApplication {
      name = "sunshine-output-mode";
      runtimeInputs = [
        config.programs.umbriel.package
        pkgs.jq
        pkgs.wlr-randr
      ];
      text = ''
        monitor=${monitor}
        state="''${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}/sunshine-''${monitor}.mode"

        case "''${1:-}" in
          start)
            umbriel outputs --json |
              jq -r --arg output "$monitor" '
                .[] | select(.name == $output) | .modes[]
                | select(.current)
                | "\(.width)x\(.height)@\(.refresh_mhz / 1000)Hz"
              ' > "$state"
            [ -s "$state" ] || {
              echo "sunshine: $monitor has no current mode" >&2
              exit 1
            }
            exec wlr-randr --output "$monitor" --custom-mode \
              "''${SUNSHINE_CLIENT_WIDTH}x''${SUNSHINE_CLIENT_HEIGHT}@''${SUNSHINE_CLIENT_FPS}Hz"
            ;;
          stop)
            [ -s "$state" ] || exit 0
            mode=$(cat "$state")
            rm -f "$state"
            exec wlr-randr --output "$monitor" --custom-mode "$mode"
            ;;
        esac
      '';
    };
  in {
    services.sunshine = {
      enable = true;
      autoStart = true;
      capSysAdmin = true; # KMS capture
      openFirewall = true;
      # KMS capture reads the DRM scanout buffer directly; it is the only
      # Sunshine capture backend on Linux that can capture HDR.
      settings = {
        capture = "kms";
        encoder = "vaapi";
        output_name = "${monitor}";
      };
      applications.apps =
        lib.lists.forEach
        [
          {
            name = "Desktop";
            auto-detach = "true";
          }
          {
            name = "Steam Big Picture";
            detached = [
              "${lib.getExe' pkgs.xdg-utils "xdg-open"} steam://open/bigpicture"
            ];
          }
        ]
        (
          attr:
            attr
            // {
              exclude-global-prep-cmd = "false";
              prep-cmd = [
                {
                  do = "${lib.getExe outputMode} start";
                  undo = "${lib.getExe outputMode} stop";
                }
              ];
            }
        );
    };
  };
}
