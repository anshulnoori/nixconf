_: {
  flake.modules.nixos.base = {
    programs.nix-ld.enable = true;
    # Resolves /bin and /usr/bin shebangs from the caller's PATH.
    services.envfs.enable = true;
  };

  flake.modules.nixos.desktop = {pkgs, ...}: {
    programs.nix-ld.libraries = [
      pkgs.wayland
      pkgs.libxkbcommon
    ];
  };
}
