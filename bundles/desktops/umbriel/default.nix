{
  lib,
  inputs,
  inputs',
  ...
}: let
  luciole = inputs'.luciole.packages.default;
in {
  requires = [
    "programs.rio"
    "programs.suite"
    "programs.vicinae"
    "services.noctalia"
  ];

  nixos = {
    imports = [inputs.umbriel.nixosModules.default];

    programs.umbriel.enable = true;

    programs.uwsm = {
      enable = true;
      waylandCompositors.umbriel = {
        prettyName = "Umbriel";
        comment = "Umbriel (uwsm-managed)";
        # Launch the binary itself, not start-umbriel. UWSM derives its unit ID
        # from the basename; a hyphen is escaped as \x2d, which Umbriel's
        # systemd-run application scopes then mangle into a bogus unit, failing
        # the session on the first spawn.
        binPath = "/run/current-system/sw/bin/umbriel";
      };
    };

    services = {
      power-profiles-daemon.enable = true;
      upower.enable = true;
    };

    security.polkit.enable = true;
  };

  home-manager = {
    config,
    pkgs,
    ...
  }: let
    focusPolicy = pkgs.writeShellApplication {
      name = "umbriel-focus-policy";

      runtimeInputs = [config.programs.umbriel.package pkgs.jq];

      text = ''
        # Hover focus is global in Umbriel. Stacking is a freeform layout where
        # merely sweeping the pointer must not steal focus; every other layout
        # keeps the configured sloppy hover focus.
        last_desired=

        while IFS= read -r line; do
          layout=$(jq -r '[.data[] | select(.focused == true)][0].layout // empty' <<<"$line")
          [ -n "$layout" ] || continue

          if [ "$layout" = "stacking" ]; then
            desired=off
          else
            desired=sloppy
          fi

          [ "$desired" = "$last_desired" ] && continue

          umbriel config set input.focus.follows_mouse "'$desired'"
          last_desired=$desired
        done < <(umbriel subscribe workspaces)

        # The compositor went away; let systemd restart us when it returns.
        exit 1
      '';
    };
  in {
    imports = [inputs.umbriel.homeModules.default];

    services.udiskie = {
      enable = true;
      settings.program_options.file_manager = lib.getExe luciole;
    };

    systemd.user.services.wl-clip-persist = {
      Unit = {
        Description = "Persist Wayland clipboard contents";
        After = ["graphical-session.target"];
        PartOf = ["graphical-session.target"];
      };
      Service = {
        ExecStart = "${lib.getExe pkgs.wl-clip-persist} --clipboard both";
        Restart = "on-failure";
      };
      Install.WantedBy = ["graphical-session.target"];
    };

    systemd.user.services.umbriel-focus-policy = {
      Unit = {
        Description = "Disable Umbriel hover focus in the stacking layout";
        After = ["graphical-session.target"];
        PartOf = ["graphical-session.target"];
      };
      Service = {
        ExecStart = lib.getExe focusPolicy;
        Restart = "on-failure";
        RestartSec = 1;
      };
      Install.WantedBy = ["graphical-session.target"];
    };

    programs.umbriel = {
      enable = true;
      settings = {
        general = {
          focus_on_activate = true;
          show_cheatsheet = false;
        };
        environment.NIXOS_OZONE_WL = "1";
      };
    };
  };
}
