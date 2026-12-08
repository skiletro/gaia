{
  home-manager.programs.umbriel.settings.input = {
    # Keyboard
    keyboard = {
      layout = "gb";
      options = "ctrl:nocaps";
    };

    mouse = {
      accel_profile = "flat";
      sensitivity = 0.6;
    };

    touchpad = {
      accel_profile = "adaptive";
      sensitivity = 0.1;
      natural_scroll = true;
      tap = true;
      tap_and_drag = true;
      disable_while_typing = true;
      click_method = "clickfinger";
      scroll_factor = 1.1;
    };

    focus.follows_mouse = "sloppy"; # focus-follows-mouse

    cursor.hide_when_typing = true;

    middle_click_paste = false;
  };
}
