_: let
  module.programs.fzf = {
    enable = true;
    historyWidget.command = "";
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };

  flake.modules.homeManager.desktop.stylix.targets.fzf.enable = true;
}
