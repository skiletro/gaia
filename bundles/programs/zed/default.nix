{
  lib,
  inputs',
  ...
}: {
  home-manager = {
    pkgs,
    config,
    ...
  }: let
    nib = inputs'.nib.packages.default;
    nibZed = inputs'.nib.packages.zed-extension;
  in {
    programs.zed-editor = {
      enable = true;
      package = pkgs.zed-editor_git;
      extensions = [
        # keep-sorted start
        "git_firefly"
        "just"
        "lua"
        "nix"
        # keep-sorted end
      ];
      userSettings = {
        # keep-sorted start block=yes
        auto_update = false;
        base_keymap = "JetBrains";
        collaboration_panel.button = false;
        colorize_brackets = true;
        cursor_blink = false;
        disable_ai = true;
        features.edit_prediction_provider = "none";
        git_panel.button = false;
        helix_mode = true;
        languages.Nix = {
          language_servers = [
            "nib"
            "!nil"
            "!nixd"
          ];
        };
        load_direnv = "shell_hook";
        lsp.nib = {
          binary = {
            path = lib.getExe nib;
            arguments = ["lsp"];
          };
        };
        notification_panel.dock = "right";
        project_panel = {
          git_status = true;
          dock = "right";
        };
        relative_line_numbers = true;
        restore_on_startup = "none";
        search.regex = false;
        tab_bar = {
          show = true;
          show_nav_history_buttons = false;
        };
        tabs.file_icons = true;
        telemetry = {
          metrics = false;
          diagnostics = false;
        };
        title_bar.show_sign_in = false;
        ui_font_size = lib.mkForce (config.stylix.fonts.sizes.terminal * 1.3);
        # keep-sorted end
      };
      extraPackages = [
        nib
      ];
    };

    xdg.dataFile = {
      "zed/extensions/installed/nib/extension.toml".source = "${nibZed}/extension.toml";
      "zed/extensions/installed/nib/extension.wasm".source = "${nibZed}/extension.wasm";
    };

    stylix.targets.zed.enable = true;
  };
}
