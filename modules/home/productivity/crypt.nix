_: {
  flake.modules.homeManager.desktop = {pkgs, ...}: {
    home.packages = [(pkgs.callPackage ../../../packages/crypt.nix {})];
  };
}
