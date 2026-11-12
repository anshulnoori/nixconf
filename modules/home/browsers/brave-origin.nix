_: {
  flake.modules = {
    nixos.desktop = {
      programs.chromium = {
        enable = true;
        extensions = ["aeblfdkhhhdcdjpifhhbdiojplfjncoa"];
        extraOpts.PasswordManagerEnabled = false;
      };

      stylix.targets.chromium.enable = true;
    };

    homeManager.desktop = {pkgs, ...}: {
      home.packages = [(pkgs.callPackage ../../../packages/brave-origin.nix {})];
      home.sessionVariables.BROWSER = "brave-origin";
    };
  };
}
