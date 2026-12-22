{inputs, ...}: {
  flake.modules.homeManager.base = {pkgs, ...}: let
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
}
