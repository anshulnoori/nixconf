_: {
  flake.modules.nixos.gaming = {pkgs, ...}: {
    programs.steam = {
      enable = true;
      extraCompatPackages = [(pkgs.callPackage ../../../packages/proton-ge.nix {})];
      protontricks = {
        enable = true;
        package = pkgs.protontricks.override {
          winetricks = pkgs.winetricks.override {
            p7zip = pkgs.writeShellScriptBin "7z" ''exec ${pkgs._7zz}/bin/7zz "$@"'';
          };
        };
      };
    };
  };
}
