{
  home-manager = {
    pkgs,
    config,
    ...
  }: {
    home.packages = [pkgs.zapfast];

    xdg.configFile = {
      "zapfast/settings.json".source = (pkgs.formats.json {}).generate "zapfast-settings.json" {
        custom_theme = "stylix.json";
        theme = config.stylix.polarity;
      };

      "zapfast/themes/stylix.json".source = (pkgs.formats.json {}).generate "zapfast-stylix.json" {
        base = config.stylix.polarity;
        colors = with config.lib.stylix.colors.withHashtag; {
          window = base00;
          panel = base01;
          surface = base02;
          surface_hover = base03;
          surface_active = base03;
          outline = base03;
          text = base05;
          secondary = base04;
          dim = base03;
          accent = base0D;
          accent_hover = base0C;
          on_accent = base00;
          danger = base08;
          warning = base0A;
          overlay = base01;
          shadow = base00;
          chat = base00;
          bubble_in = base02;
          bubble_out = base03;
          link = base0D;
          read = base0D;
        };
      };
    };
  };
}
