{inputs, ...}: {
  flake.modules.homeManager.desktop = {
    lib,
    pkgs,
    ...
  }: {
    home.packages = [
      (lib.hiPrio inputs.delta.packages.${pkgs.stdenv.hostPlatform.system}.delta)
    ];
  };
}
