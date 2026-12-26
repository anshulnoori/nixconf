_: let
  module.programs.zoxide = {
    enable = true;
    options = [
      "--cmd"
      "cd"
    ];
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
