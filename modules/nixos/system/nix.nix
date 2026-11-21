{inputs, ...}: {
  flake.modules.nixos.base = {lib, ...}: {
    imports = [inputs.lix-module.nixosModules.default];

    nix.settings = {
      auto-optimise-store = true;
      experimental-features = [
        "nix-command"
        "flakes"
        "flake-self-attrs"
      ];
      extra-substituters = [
        "https://afnix-hydra.s3-bulk-web.afnix.fr/"
        "https://hyprland.cachix.org"
        "https://nix-community.cachix.org"
        # Prebuilt nix-cachyos-kernel kernels.
        "https://cache.lantian.pub/lantian"
      ];
      extra-trusted-public-keys = [
        "afnix:oqt801y+IwJ09XRtNDQYCKb7zuCw9DQXQk8fDWPkwxM="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      ];
    };

    nixpkgs.config.allowUnfreePredicate = package:
      builtins.elem (lib.getName package) [
        "1password"
        "1password-cli"
        "amp-cli"
        "bluebubbles"
        "cuda_nvml_dev"
        "discord-canary"
        "discord-canary-unwrapped"
        "namespace-devbox"
        "objectbox-linux"
        "notion-calendar"
        "obsidian"
        "sf-pro"
        "spotify"
        "steam"
        "steam-unwrapped"
        "synergy-dragon"
      ];
  };
}
