{inputs', ...}: {
  nixos = {pkgs, ...}: let
    luciole = inputs'.luciole.packages.default;
  in {
    xdg.portal = {
      enable = true;
      xdgOpenUsePortal = false;
      extraPortals = with pkgs; [
        luciole
        xdg-desktop-portal-gtk
        xdg-desktop-portal-gnome
      ];
      config = {
        common = {
          default = ["gtk"];
          "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
          "org.freedesktop.impl.portal.ScreenCast" = ["umbriel"];
          "org.freedesktop.impl.portal.Screenshot" = ["umbriel"];
          "org.freedesktop.impl.portal.InputCapture" = ["umbriel"];
          "org.freedesktop.impl.portal.GlobalShortcuts" = ["umbriel"];
          "org.freedesktop.impl.portal.Secret" = ["gnome-keyring"];
          "org.freedesktop.impl.portal.Inhibit" = ["none"];
        };
      };
    };
  };
}
