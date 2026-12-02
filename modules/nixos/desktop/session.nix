{inputs, ...}: {
  flake.modules.nixos.desktop = {pkgs, ...}: let
    hyprlandPackages = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
  in {
    programs.hyprland = {
      enable = true;
      package = hyprlandPackages.hyprland.overrideAttrs (previous: {
        patches = (previous.patches or []) ++ [./hyprland-idle-inhibit.patch ./hyprland-focus-lifo.patch ./hyprland-window-min-size.patch];
      });
      portalPackage = hyprlandPackages.xdg-desktop-portal-hyprland;
      withUWSM = true;
      xwayland.enable = true;
    };
  };
}
