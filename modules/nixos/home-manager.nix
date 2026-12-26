{inputs, ...}: let
  module = {
    imports = [inputs.home-manager.nixosModules.home-manager];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      extraSpecialArgs = {inherit inputs;};
    };
  };
in {
  flake.modules.nixos = {
    base = module;
    orb = module;
  };
}
