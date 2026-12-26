{inputs, ...}: let
  module = {
    imports = [inputs.nix-index-database.homeModules.default];

    programs.nix-index = {
      enable = true;
      enableZshIntegration = false;
    };

    programs.nix-index-database.comma.enable = true;
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
