_: let
  module = {
    programs = {
      ripgrep.enable = true;
      zsh.shellAliases.grep = "rg";
    };
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
