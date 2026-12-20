{inputs, ...}: {
  flake.modules.nixos.base = {
    lib,
    pkgs,
    ...
  }: {
    # Sets nix.package to a wrapper that runs iets for nix, nix-build,
    # nix-shell, nix-instantiate, and nix-eval-jobs, and real Nix otherwise.
    # iets hands every command to real Nix while plugin-files is set, so
    # Nix plugins such as nix-tarmac stay off; iets has its own tarball cache.
    imports = [inputs.iets.nixosModules.default];

    iets = {
      # The real Nix behind iets: the daemon, store tools, and fallback.
      classic = {
        enable = true;
        nix = pkgs.nixVersions.latest;
      };
      # The cache.nixos.org build instead of a local crane build.
      package = pkgs.iets;
    };

    nix.settings = {
      auto-optimise-store = true;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      extra-substituters = [
        "https://afnix-hydra.s3-bulk-web.afnix.fr/"
        "https://hyprland.cachix.org"
        "https://nix-community.cachix.org"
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
        "bluebubbles"
        "crypt"
        "cuda_nvml_dev"
        "discord-canary"
        "discord-canary-unwrapped"
        "namespace-devbox"
        "objectbox-linux"
        "notion-calendar"
        "obsidian"
        "scape"
        "sf-pro"
        "spotify"
        "steam"
        "steam-unwrapped"
        "synergy-dragon"
      ];
  };
}
