{
  home-manager.programs.umbriel.settings = {
    window_rule = [
      # Title bars only in the stacking layout; other layouts stay frameless.
      {
        match.layout = "stacking";
        title_bar = "negotiated";
      }

      # VRR only while a window is fullscreen; output rules leave VRR off.
      {
        match.app_id = ".*";
        vrr = "fullscreen";
      }

      # Noctalia settings window
      {
        match.app_id = "^dev\\.noctalia\\.Noctalia$";
        default_floating = true;
        default_floating_size_px = {
          width = 1080;
          height = 920;
        };
      }

      # Steam notification toasts, bottom-right
      {
        match.app_id = "^steam$";
        match.title = "^notificationtoasts_\\d+_desktop$";
        default_position = {
          x = 25;
          y = 25;
          anchor = "bottom_right";
        };
        default_focused = false;
        default_pinned = true;
      }

      # Portals
      {
        match.app_id = "^org\\.freedesktop\\.impl\\.portal\\.desktop\\.gnome$";
        default_floating = true;
      }
      {
        match.app_id = "^xdg-desktop-portal-gtk$";
        default_floating = true;
      }

      # File dialogs
      {
        match.title = [
          "^(Open File)(.*)$"
          "^(Select a File)(.*)$"
          "^(Open Folder)(.*)$"
          "^(Save As)(.*)$"
          "^(Library)(.*)$"
          "^(File Upload)(.*)$"
          "^(.*)(wants to save)$"
          "^(.*)(wants to open)$"
        ];
        default_floating = true;
      }

      # Apps
      {
        match.app_id = "^crashreporter$";
        default_floating = true;
      }
      {
        match.app_id = "^org\\.gnome\\.FileRoller$";
        default_floating = true;
      }
      {
        match.app_id = "^org\\.gnome\\.NautilusPreviewer$";
        default_floating = true;
      }
      {
        match.app_id = "^Emulator$";
        default_floating = true;
      }
    ];
  };
}
