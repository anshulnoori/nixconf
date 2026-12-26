_: let
  module = {
    programs = {
      bat.enable = true;
      zsh.shellAliases.cat = "bat";
    };
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };

  flake.modules.homeManager.desktop.stylix.targets.bat.enable = true;
}
