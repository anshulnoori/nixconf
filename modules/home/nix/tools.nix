{inputs, ...}: let
  module = {pkgs, ...}: let
    inherit (pkgs.stdenv.hostPlatform) system;
  in {
    home.packages = with pkgs; [
      dix
      inputs.nix-diff-rs.packages.${system}.default
      nix-eval-jobs
      nix-output-monitor
      inputs.nix-tree-rs.packages.${system}.default
      nvd
    ];
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
