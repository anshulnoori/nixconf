_: let
  module = {pkgs, ...}: {
    home.packages = [pkgs.procs];
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
