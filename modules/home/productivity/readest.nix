_: {
  flake.modules.homeManager.desktop = {pkgs, ...}: {
    home.packages = [pkgs.readest];

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "application/pdf" = ["readest.desktop"];
        "application/epub+zip" = ["readest.desktop"];
      };
    };
  };
}
