{self', ...}: {
  nixos = {
    stylix.targets = {
      font-packages.enable = true;
      fontconfig.enable = true;
    };

    fonts = {
      fontDir.enable = true;
      fontconfig = {
        enable = true;
        subpixel = {
          rgba = "none";
          lcdfilter = "none";
        };
        antialias = true;
        hinting = {
          enable = true;
          style = "full";
        };
        localConf =
          # xml
          ''
            <fontconfig>
              <match target="font">
                <edit name="rgba" mode="assign"><const>none</const></edit>
                <edit name="lcdfilter" mode="assign"><const>lcdnone</const></edit>
                <edit name="antialias" mode="assign"><bool>true</bool></edit>
                <edit name="hinting" mode="assign"><bool>true</bool></edit>
                <edit name="hintstyle" mode="assign"><const>hintfull</const></edit>
              </match>
             </fontconfig>
          '';
      };
    };

    environment.variables = {
      "FREETYPE_PROPERTIES" = "truetype:interpreter-version=40";
      "FONTCONFIG_FILE" = "/etc/fonts/fonts.conf";
    };
  };

  home-manager = {
    pkgs,
    config,
    ...
  }: {
    fonts.fontconfig.enable = true;

    stylix.targets = {
      font-packages.enable = true;
      fontconfig.enable = true;
    };

    home.packages = with pkgs; [
      # keep-sorted start
      config.stylix.fonts.monospace.package
      config.stylix.fonts.sansSerif.package
      config.stylix.fonts.serif.package
      corefonts # Microsoft Fonts
      nerd-fonts.symbols-only
      noto-fonts
      noto-fonts-cjk-sans # Japanese, Korean, Chinese, etc
      noto-fonts-color-emoji
      self'.packages.apple-emoji
      vista-fonts # More Microsoft Fonts
      # keep-sorted end
    ];
  };
}
