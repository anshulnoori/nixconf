_: {
  flake.modules.homeManager.desktop = {pkgs, ...}: {
    home.packages = [pkgs.discord-canary];
    xdg.mimeApps = {
      enable = true;
      defaultApplications."x-scheme-handler/discord" = ["discord-canary.desktop"];
    };
  };
}
