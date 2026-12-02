_: {
  flake.modules.homeManager.desktop = {pkgs, ...}: {
    services.trayscale.enable = true;
    home.packages = [pkgs.trayscale];
  };
}
