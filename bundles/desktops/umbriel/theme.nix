{
  home-manager = {config, ...}: let
    withAlpha = alpha: color: "#${color}${alpha}";
    opaque = withAlpha "ff";
    font = size: "${config.stylix.fonts.sansSerif.name} ${toString size}";
  in {
    programs.umbriel.settings = {
      appearance = {
        prefer_no_csd = true;
        border_width = 2;
        outer_border_width = 0;
        corner_radius = config.stylix.borderRadius;
        drag_opacity = 1.0;
        opaque_fullscreen = true;
        blur.enabled = false;

        shadow = {
          enabled = true;
          softness = 12;
          offset_x = 2;
          offset_y = 2;
        };

        # Mango draws no title bars.
        title_bar = {
          mode = "off";
          font = font 10;
          title_align = "center";
        };

        tab_bar = {
          font = font 13;
          height = 24;
        };
      };

      # Mango's palette roles mapped onto Umbriel's colour table.
      colors = with config.lib.stylix.colors; {
        background = opaque base01;
        text_primary = opaque base05;
        text_muted = opaque base04;
        accent_primary = opaque base0D;
        accent_secondary = opaque base0E;
        warning = opaque base09;
        error = opaque base08;
        insert_hint = withAlpha "80" base0D;
        backdrop = opaque base00;
        shadow = withAlpha "80" base00;

        border = {
          focused = opaque base0D;
          unfocused = opaque base03;
          outer = opaque base00;
        };

        overview = {
          background_tint = withAlpha "30" base00;
          workspace_background = withAlpha "44" base00;
          badge = opaque base0D;
        };

        title_bar = {
          background = opaque base01;
          background_unfocused = opaque base00;
          text = opaque base05;
          text_unfocused = opaque base04;
          close = opaque base08;
          close_glyph = opaque base00;
          close_glyph_hover = opaque base00;
          maximize = opaque base0B;
          maximize_glyph = opaque base00;
          maximize_glyph_hover = opaque base00;
          minimize = opaque base0A;
          minimize_glyph = opaque base00;
          minimize_glyph_hover = opaque base00;
        };
      };

      layout = {
        mode = "stacking";
        gap = 6;
        extent_presets = [0.5 0.8 1.0];

        scrolling.default_extent_fraction = 0.5;
      };

      animation = {
        enabled = true;
        duration_ms = 250;
        curve = "0.46,1,0.29,1";

        windows_in = {
          style = "slide";
          duration_ms = 250;
          curve = "0.46,1,0.29,1";
        };

        windows_out = {
          style = "slide";
          duration_ms = 200;
          curve = "0.08,0.92,0,1";
        };

        windows_move = {
          duration_ms = 250;
          curve = "0.46,1,0.29,1";
        };

        windows_resize = {
          duration_ms = 250;
          curve = "0.46,1,0.29,1";
        };

        windows_opacity = {
          duration_ms = 250;
          curve = "0.46,1,0.29,1";
        };

        workspaces = {
          style = "slide";
          duration_ms = 250;
          curve = "0.46,1,0.29,1";
        };

        border = {
          duration_ms = 250;
          curve = "0.46,1,0.29,1";
        };

        overview = {
          curve = "0.46,1,0.29,1";
          workspace_curve = "0.46,1,0.29,1";
        };

        layers.enabled = false;
      };

      overview = {
        shortcuts = true;
        titles = true;
        close_buttons = true;
        shortcut_keys = "123456789RUTYEIWOQPGHFKDLS";
      };
    };
  };
}
