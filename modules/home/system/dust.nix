_: let
  module = {pkgs, ...}: {
    home.packages = [pkgs.dust];
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
