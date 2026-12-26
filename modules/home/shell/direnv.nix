{inputs, ...}: let
  module = {lib, ...}: {
    imports = [inputs.direnv-instant.homeModules.default];

    programs = {
      direnv = {
        enable = true;
        nix-direnv.enable = true;
      };

      # Replaces direnv's shell hooks with a background daemon.
      direnv-instant.enable = true;

      # direnv-instant opens its kitty pane through the KITTY_LISTEN_ON socket,
      # so escape-sequence remote control stays disabled.
      kitty.settings.allow_remote_control = lib.mkForce "socket-only";
    };
  };
in {
  flake.modules.homeManager = {
    base = module;
    orb = module;
  };
}
