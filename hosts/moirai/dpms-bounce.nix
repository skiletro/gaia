{
  home-manager = {
    config,
    lib,
    pkgs,
    ...
  }: let
    dpmsBounce = pkgs.writeShellApplication {
      name = "dpms-bounce";
      runtimeInputs = [config.programs.umbriel.package pkgs.coreutils];
      text = ''
        sleep 1
        umbriel msg dpms-off eDP-1
        sleep 0.25
        umbriel msg dpms-on eDP-1
      '';
    };
  in {
    systemd.user.services.dpms-bounce = {
      Unit = {
        Description = "Bounce the eDP-1 panel power after Umbriel starts";
        After = ["graphical-session.target"];
        PartOf = ["graphical-session.target"];
      };
      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe dpmsBounce;
      };
      Install.WantedBy = ["graphical-session.target"];
    };
  };
}
