{
  nixos = {pkgs, ...}: {
    # Installed as 70-zmk-studio.rules rather than via services.udev.extraRules:
    # extraRules lands in 99-local.rules, after systemd's 73-seat-late.rules has
    # already handled TAG+="uaccess", so the ACL would never be applied.
    services.udev.packages = [
      (pkgs.writeTextDir "etc/udev/rules.d/70-zmk-studio.rules" ''
        SUBSYSTEM=="tty", ATTRS{idVendor}=="1d50", ATTRS{idProduct}=="615e", TAG+="uaccess", ENV{ID_MM_DEVICE_IGNORE}="1"
      '')
    ];
  };

  home-manager = {pkgs, ...}: {
    home.packages = [pkgs.zmk-studio];
  };
}
