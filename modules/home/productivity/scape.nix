_: {
  flake.modules.homeManager.desktop = {pkgs, ...}: {
    home.packages = [(pkgs.callPackage ../../../packages/scape.nix {})];

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "x-scheme-handler/mailto" = ["scape.desktop"];
        "x-scheme-handler/scape" = ["scape.desktop"];
      };
    };
  };
}
