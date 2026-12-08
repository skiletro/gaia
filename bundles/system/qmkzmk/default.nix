{
  nixos = {pkgs, ...}: {
    services.udev.packages = let
      qmk = pkgs.qmk-udev-rules;
      zmk = pkgs.writeTextDir "etc/udev/rules.d/70-zmk-studio.rules" ''
        SUBSYSTEM=="tty", ATTRS{idVendor}=="1d50", ATTRS{idProduct}=="615e", TAG+="uaccess", ENV{ID_MM_DEVICE_IGNORE}="1"
      '';
    in [
      qmk
      zmk
    ];
  };
}
