_: {
  flake.modules.nixos.base = {
    lib,
    pkgs,
    ...
  }: let
    findutils = pkgs.uutils-findutils.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or []) ++ [pkgs.pkg-config];
      buildInputs = (old.buildInputs or []) ++ [pkgs.oniguruma];
    });
  in {
    environment.systemPackages = map lib.hiPrio [
      pkgs.uutils-coreutils-noprefix
      findutils
      pkgs.uutils-diffutils
    ];
  };
}
