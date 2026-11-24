{
  home-manager = {
    pkgs,
    config,
    ...
  }: {
    home.packages = [pkgs.zapfast];

    xdg.dataFile."applications/zapfast.desktop".source = pkgs.runCommand "zapfast.desktop" {} ''
      install -m644 ${pkgs.zapfast}/share/applications/zapfast.desktop $out
      substituteInPlace $out \
        --replace-fail "Name=ZapFast" "Name=WhatsApp" \
        --replace-fail "Name=Quit ZapFast" "Name=Quit WhatsApp" \
        --replace-fail "Icon=zapfast" "Icon=whatsapp"
    '';

    xdg.configFile = {
      "zapfast/settings.json".source = (pkgs.formats.json {}).generate "zapfast-settings.json" {
        check_for_updates = false;
        custom_theme = "stylix.json";
        keep_running_in_background = false;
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
