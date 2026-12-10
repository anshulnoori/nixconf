{inputs, ...}: {
  flake.modules.homeManager.desktop = {pkgs, ...}: {
    home.packages = [
      (pkgs.callPackage ../../../packages/scape.nix {
        inherit (inputs.nixpkgs-electron42.legacyPackages.${pkgs.stdenv.hostPlatform.system}) electron_42;
      })
    ];

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "x-scheme-handler/mailto" = ["scape.desktop"];
        "x-scheme-handler/scape" = ["scape.desktop"];
      };
    };
  };
}
