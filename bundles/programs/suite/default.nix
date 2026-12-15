{
  inputs,
  inputs',
  ...
}: {
  nixos = {pkgs, ...}: {
    services = {
      gnome.gnome-keyring.enable = true;
      gvfs.enable = true;
      udisks2.enable = true;
    };

    environment.systemPackages = with pkgs; [
      # keep-sorted start
      galculator
      gnome-font-viewer
      gnome-logs
      gparted # partition manager
      imv # image viewer
      luciole # file manager
      mousepad
      xarchiver
      # keep-sorted end
    ];

    stylix.overlays.enable = true;
  };

  home-manager = {
    config,
    pkgs,
    ...
  }: let
    # Luciole's Material roles mapped onto the stylix base16 scheme the same
    # way stylix's Noctalia target maps its palette.
    palette = with config.lib.stylix.colors.withHashtag; {
      primary = base0D;
      on_primary = base00;
      primary_container = base02;
      on_primary_container = base05;

      secondary = base0E;
      on_secondary = base00;
      secondary_container = base02;
      on_secondary_container = base05;

      tertiary = base0C;
      on_tertiary = base00;
      tertiary_container = base02;
      on_tertiary_container = base05;

      error = base08;
      on_error = base00;
      error_container = base02;
      on_error_container = base05;

      surface = base00;
      surface_container_low = base01;
      surface_container = base01;
      surface_container_high = base02;
      surface_container_highest = base02;
      on_surface = base05;
      on_surface_variant = base04;
      outline_variant = base03;

      hover = base0C;
      on_hover = base00;

      shadow = base00;
      scrim = base00;
    };
  in {
    imports = [inputs.luciole.homeModules.default];

    programs = {
      luciole = {
        enable = true;
        package = inputs'.luciole.packages.default;
        settings = {
          browser = {
            always_show_tab_bar = false;
            corner_radius_scale = 0.0;
            show_preview = false;
            show_sidebar = true;
            view_mode = "grid";
          };
        };
      };

      mpv.enable = true;
      zathura.enable = true;
    };

    stylix.targets = {
      mpv.enable = true;
      zathura.enable = true;
    };

    xdg = {
      configFile."luciole/colors.toml".source = (pkgs.formats.toml {}).generate "luciole-colors.toml" {
        colors = palette;
        ${config.stylix.polarity} = palette;
      };

      mimeApps = {
        enable = true;
        defaultApplications = let
          imageViewer = "imv.desktop";
          videoPlayer = "mpv.desktop";
          audioPlayer = "mpv.desktop";
        in {
          # keep-sorted start
          "application/pdf" = "org.pwmt.zathura.desktop";
          "application/zip" = "xarchiver.desktop";
          "audio/flac" = audioPlayer;
          "image/gif" = imageViewer;
          "image/jpeg" = imageViewer;
          "image/png" = imageViewer;
          "image/webp" = imageViewer;
          "inode/directory" = "dev.noctalia.luciole.desktop";
          "text/plain" = "org.xfce.mousepad.desktop";
          "video/mov" = videoPlayer;
          "video/mp4" = videoPlayer;
          # keep-sorted end
        };
      };
    };
  };
}
