{
  lib,
  config,
  ...
}: {
  home-manager.programs.umbriel.settings.output = let
    renderOutput = _name: monitor: let
      identity =
        if builtins.isString monitor.identity
        then monitor.identity
        else "${monitor.identity.make} ${monitor.identity.model} ${monitor.identity.serial}";
    in
      lib.nameValuePair identity ({
          mode = "${toString monitor.mode.width}x${toString monitor.mode.height}@${toString monitor.mode.refresh}";
          workspaces = 9;
        }
        // lib.optionalAttrs (monitor.scale != null) {inherit (monitor) scale;}
        // lib.optionalAttrs (monitor.position != null) {
          position = [monitor.position.x monitor.position.y];
        }
        // lib.optionalAttrs monitor.vrr {vrr = "fullscreen";}
        // lib.optionalAttrs monitor.hdr {hdr = "on";}
        // lib.optionalAttrs (monitor.sdrWhiteNits != null) {sdr_white = monitor.sdrWhiteNits;});
  in
    lib.mapAttrs' renderOutput config.gaia.device.monitors;
}
