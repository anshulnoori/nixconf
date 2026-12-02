_: {
  flake.modules.nixos.base = {
    lib,
    pkgs,
    ...
  }: {
    environment.systemPackages = map lib.hiPrio [
      pkgs.uutils-coreutils-noprefix
      pkgs.uutils-findutils
      pkgs.uutils-diffutils
    ];
  };
}
