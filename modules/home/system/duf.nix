_: let
  module = {pkgs, ...}: {
    home.packages = [pkgs.duf];
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
