_: {
  nixos = {pkgs, ...}: let
    thunarArchivePlugin = pkgs.thunar-archive-plugin.overrideAttrs (old: {
      postInstall =
        (old.postInstall or "")
        + ''
          install -Dm755 ${pkgs.xarchiver}/libexec/thunar-archive-plugin/xarchiver.tap \
            $out/libexec/thunar-archive-plugin/xarchiver.tap
        '';
    });

    thunarWithPlugins = pkgs.thunar.override {
      thunarPlugins = [thunarArchivePlugin];
    };
  in {
    services = {
      gnome.gnome-keyring.enable = true;
      gvfs.enable = true;
      tumbler.enable = true;
      udisks2.enable = true;
    };

    environment = {
      pathsToLink = [
        "/share/thumbnailers"
      ];
      systemPackages = with pkgs; [
        # keep-sorted start
        galculator
        gnome-font-viewer
        gnome-logs
        gparted # partition manager
        imv # image viewer
        mousepad
        thunarWithPlugins
        xarchiver
        # keep-sorted end
      ];
    };

    stylix.overlays.enable = true;
  };

  home-manager = {
    programs.mpv.enable = true;
    programs.zathura.enable = true;

    stylix.targets = {
      mpv.enable = true;
      zathura.enable = true;
    };

    xdg.mimeApps = {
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
        "inode/directory" = "thunar.desktop";
        "text/plain" = "org.xfce.mousepad.desktop";
        "video/mov" = videoPlayer;
        "video/mp4" = videoPlayer;
        # keep-sorted end
      };
    };
  };
}
