_: let
  module.programs = {
    eza = {
      enable = true;
      icons = "auto";
      extraOptions = ["--group-directories-first"];
    };
    zsh.shellAliases = {
      la = "eza --all --long";
      lsa = "eza --all";
      lst = "eza --tree";
    };
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
