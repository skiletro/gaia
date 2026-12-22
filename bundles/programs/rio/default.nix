{
  nixos = {
    environment.sessionVariables.TERMINAL = "rio";
  };

  home-manager = {
    config,
    lib,
    pkgs,
    ...
  }: {
    programs.rio = {
      enable = true;
      # Patched to only show the quit confirmation when a foreground process
      # other than the shell is running in any tab or split. Upstream keeps
      # `confirm-before-quit` as a plain boolean (rio issue #1036).
      package = pkgs.rio.overrideAttrs (old: {
        patches = (old.patches or []) ++ [./confirm-quit.patch];
      });
      settings = {
        line-height = 1.2;
        navigation = {
          mode = "Plain";
          use-split = false;
        };

        # Rio passes fontconfig's variable-font named-instance indices
        # (e.g. 393216) to FreeType as face indices, which fails to load.
        # Loading Stylix font packages directly makes Rio use face index 0.
        fonts.additional-dirs =
          lib.unique (map (package: "${package}/share/fonts") config.stylix.fonts.packages);

        # Variable fonts report their default 400 weight, so Rio otherwise
        # stacks synthetic bold on top of the bold slot. Pin the weight axis.
        # Unhinted outlines gain optical weight, so bias the axis values down
        # to match the hinted 400/700 appearance.
        fonts.hinting = false;
        fonts.regular.weight = 350;
        fonts.italic.weight = 350;
        fonts.bold.weight = 650;
        fonts.bold-italic.weight = 650;

        fonts.symbol-map = let
          mapRange = start: end: family: {
            inherit start end;
            "font-family" = family;
          };
        in [
          # Emoji, coverage verified against the Noto Color Emoji cmap
          (mapRange "2600" "26FF" "Noto Color Emoji")
          (mapRange "2700" "27BF" "Noto Color Emoji")
          (mapRange "1F1E6" "1F1FF" "Noto Color Emoji")
          (mapRange "1F300" "1F5FF" "Noto Color Emoji")
          (mapRange "1F600" "1F64F" "Noto Color Emoji")
          (mapRange "1F680" "1F6FF" "Noto Color Emoji")
          (mapRange "1F900" "1F9FF" "Noto Color Emoji")
          (mapRange "1FA00" "1FAFF" "Noto Color Emoji")

          # Nerd Fonts, ranges from https://github.com/ryanoasis/nerd-fonts/wiki/Glyph-Sets-and-Code-Points
          (mapRange "E000" "E00A" "Symbols Nerd Font Mono") # Pomicons
          (mapRange "E200" "E2A9" "Symbols Nerd Font Mono") # Font Awesome Extension
          (mapRange "E300" "E3E3" "Symbols Nerd Font Mono") # Weather
          (mapRange "E5FA" "E62B" "Symbols Nerd Font Mono") # Seti-UI + Custom
          (mapRange "E700" "E7C5" "Symbols Nerd Font Mono") # Devicons
          (mapRange "EA60" "EBEB" "Symbols Nerd Font Mono") # Codicons
          (mapRange "F000" "F2E0" "Symbols Nerd Font Mono") # Font Awesome
          (mapRange "F300" "F32F" "Symbols Nerd Font Mono") # Font Logos
          (mapRange "F400" "F532" "Symbols Nerd Font Mono") # Octicons
          (mapRange "F0001" "F1AF0" "Symbols Nerd Font Mono") # Material Design Icons
          (mapRange "23FB" "23FE" "Symbols Nerd Font Mono") # IEC Power Symbols
          (mapRange "2500" "259F" "Symbols Nerd Font Mono") # Box Drawing
          (mapRange "276C" "2771" "Symbols Nerd Font Mono") # Heavy Angle Brackets
          (mapRange "E0A0" "E0A3" "Symbols Nerd Font Mono") # Powerline
          (mapRange "E0B0" "E0D4" "Symbols Nerd Font Mono") # Powerline + Extra
        ];
      };
    };

    stylix.targets.rio.enable = true;

    xdg.configFile."xdg-terminals.list".text = "rio.desktop\n";
  };
}
