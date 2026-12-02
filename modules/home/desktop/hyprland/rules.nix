_: {
  flake.modules.homeManager.desktop.wayland.windowManager.hyprland.extraConfig = ''
    hl.on("window.open", function(window)
      local min_size = window.min_size
      if window.class == "brave-origin" and min_size and min_size.x < 450 then
        hl.dispatch(hl.dsp.window.float({ action = "set", window = window }))
        hl.dispatch(hl.dsp.window.resize({ x = 600, y = 720, window = window }))
        hl.dispatch(hl.dsp.window.center({ window = window }))
      end
    end)
  '';

  flake.modules.homeManager.desktop.wayland.windowManager.hyprland.settings = {
    window_rule = [
      {
        match.class = ".*";
        opacity = 0.97;
      }
      {
        match.class = "kitty";
        opacity = 0.93;
      }
      {
        match.fullscreen = true;
        opacity = "1.0 override";
      }
      {
        match.title = "^(Open|Save) (File|Folder)$";
        float = true;
        center = 1;
      }
      {
        match.title = "^Picture in picture$";
        float = true;
        pin = true;
        keep_aspect_ratio = true;
      }
      {
        match.modal = true;
        stay_focused = true;
      }
      {
        match.class = "^gcr-prompter$";
        stay_focused = true;
      }
      {
        match = {
          class = "^(1password|com\\.onepassword\\.OnePassword)$";
          float = true;
        };
        stay_focused = true;
      }
    ];
    layer_rule = [
      {
        match.namespace = "walker";
        no_anim = true;
      }
      {
        match.namespace = "wlr_which_key";
        no_anim = true;
      }
    ];
  };
}
