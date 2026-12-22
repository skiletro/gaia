{inputs, ...}: {
  home-manager = {
    config,
    pkgs,
    ...
  }: let
    colors = config.lib.stylix.colors.withHashtag;
    stylixTheme = pkgs.writeText "stylix.theme.css" ''
      /* @name Stylix */
      /* @description Gaia's Stylix palette for Discord Phoenix */
      /* @mode ${config.stylix.polarity} */
      :root {
        --bg-tertiary: ${colors.base01};
        --bg-secondary: ${colors.base00};
        --bg-primary: ${colors.base00};
        --bg-elevated: ${colors.base02};
        --accent-color: ${colors.base0D};
        --text-normal: ${colors.base05};
        --text-muted: ${colors.base04};
        --ui-border-color: ${colors.base03};
        --channeltextarea-background: ${colors.base01};
        --status-danger: ${colors.base08};
        --status-positive: ${colors.base0B};
        --status-warning: ${colors.base09};
        --text-negative: ${colors.base08};
        --text-positive: ${colors.base0B};
        --text-warning: ${colors.base09};
        --text-feedback-positive: ${colors.base0B};
        --text-feedback-negative: ${colors.base08};
        --text-feedback-warning: ${colors.base09};
      }

      @font-face {
        font-family: "gg sans";
        src: local("${config.stylix.fonts.sansSerif.name}");
      }

      @font-face {
        font-family: "gg sans mono";
        src: local("${config.stylix.fonts.monospace.name}");
      }
    '';
  in {
    imports = [inputs.nixcord.homeModules.nixcord];

    programs.nixcord = {
      enable = true;
      discord.phoenix = {
        enable = true;
        clientMod = "sunbird";
        sunbird.themes.stylix = stylixTheme;
      };
      config.plugins.sunbird.desktop-themes = {
        enable = true;
        theme = "file:stylix.theme.css";
      };
    };

    xdg.mimeApps.defaultApplications = {
      "x-scheme-handler/discord" = "Discord.desktop";
    };
  };
}
