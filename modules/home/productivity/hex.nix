{inputs, ...}: {
  flake.modules.homeManager.desktop = {
    imports = [inputs.hex.homeManagerModules.default];

    programs.hex = {
      enable = true;
      autostart = true;
    };
  };
}
