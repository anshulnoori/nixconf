{inputs, ...}: {
  flake.modules.homeManager.desktop = {
    imports = [inputs.rex.homeManagerModules.default];

    services.rex = {
      enable = true;
      tailscale = {
        enable = true;
        hostname = "t1-rex";
      };
    };
  };
}
