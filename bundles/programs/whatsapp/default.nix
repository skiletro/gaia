{
  home-manager = {
    lib,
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

    xdg.configFile."zapfast/themes/stylix.json".source = (pkgs.formats.json {}).generate "zapfast-stylix.json" {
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

    # ZapFast saves settings.json whole and keeps app state in it, so it
    # cannot be a Home Manager store symlink: the app replaces the link and
    # activation then refuses to clobber the file. Merge the declared keys
    # into the app-owned file on every activation instead, preserving window
    # geometry, accounts, and lock verifiers.
    home.activation.zapfastSettings = let
      settings = (pkgs.formats.json {}).generate "zapfast-settings.json" {
        check_for_updates = false;
        custom_theme = "stylix.json";
        keep_running_in_background = false;
        theme = config.stylix.polarity;
      };
      mergeSettings = pkgs.writeShellApplication {
        name = "zapfast-merge-settings";
        runtimeInputs = [pkgs.coreutils pkgs.jq];
        text = ''
          target=$1
          defaults=$2

          if [[ ! -e $target ]]; then
            # Without a version ZapFast migrates the file as one from an
            # older release and would replace an explicit wallpaper choice.
            printf '{"version":1}' | jq --slurpfile defaults "$defaults" '. * $defaults[0]' > "$target.tmp"
          elif base=$(jq -ce 'select(type == "object")' "$target" 2>/dev/null); then
            jq --slurpfile defaults "$defaults" '. * $defaults[0]' <<< "$base" > "$target.tmp"
          else
            echo "zapfast: $target is not a JSON object, leaving it unchanged" >&2
            exit 0
          fi
          chmod 600 "$target.tmp"
          mv "$target.tmp" "$target"
        '';
      };
    in
      lib.hm.dag.entryAfter ["writeBoundary"] ''
        run mkdir -p -m 700 ${lib.escapeShellArg "${config.xdg.configHome}/zapfast"}
        run ${lib.getExe mergeSettings} \
          ${lib.escapeShellArg "${config.xdg.configHome}/zapfast/settings.json"} \
          ${settings}
      '';
  };
}
