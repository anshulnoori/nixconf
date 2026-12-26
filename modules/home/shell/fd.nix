_: let
  module = {
    programs.fd = {
      enable = true;
      hidden = true;
    };
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
