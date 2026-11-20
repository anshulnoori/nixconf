_: {
  flake.modules.nixos.base = {
    lib,
    pkgs,
    ...
  }: let
    # nixpkgs links onig_sys to the system oniguruma but omits the inputs it needs to find it.
    findutils = pkgs.uutils-findutils.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or []) ++ [pkgs.pkg-config];
      buildInputs = (old.buildInputs or []) ++ [pkgs.oniguruma];
    });
  in {
    # uutils owns the interactive commands; Nix-built packages keep the GNU tools by store path.
    environment.systemPackages = map lib.hiPrio [
      pkgs.uutils-coreutils-noprefix
      findutils
      pkgs.uutils-diffutils
    ];
  };
}
