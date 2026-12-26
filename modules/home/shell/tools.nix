_: let
  module = {pkgs, ...}: {
    home.packages = with pkgs; [
      asciinema
      devenv
      gron
      htmlq
      hyperfine
      jc
      miller
      ouch
      sd
      watchexec
      yq
    ];

    programs = {
      jq.enable = true;
      tealdeer.enable = true;
      zsh.shellAliases.h = "hyperfine";
    };
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
