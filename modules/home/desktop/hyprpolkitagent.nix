_: {
  flake.modules.homeManager.desktop = {
    services.hyprpolkitagent.enable = true;

    programs.hyprtoolkit = {
      enable = true;
      settings = {
        rounding_large = 0;
        rounding_small = 0;
      };
    };

    wayland.windowManager.hyprland.settings.window_rule = [
      {
        match.class = "^hyprpolkitagent$";
        float = true;
        stay_focused = true;
        border_size = 0;
        no_shadow = true;
        opaque = true;
        rounding = 0;
        no_anim = true;
        move = ["(monitor_w-window_w-18)" "44"];
      }
    ];
  };
}
