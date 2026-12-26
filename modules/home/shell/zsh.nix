_: let
  module = {
    programs.zsh = {
      enable = true;
      autocd = true;
      defaultKeymap = "viins";
    };
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
