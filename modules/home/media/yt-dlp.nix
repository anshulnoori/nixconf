_: {
  flake.modules.nixos.desktop = {pkgs, ...}: let
    brotliFix = pkgs.fetchurl {
      url = "https://github.com/google/brotli/commit/0ed4268a4401abcb4472096340477cf4af7d1a2b.patch?full_index=1";
      hash = "sha256-1vliUJAAIj3vcGKVgim9CEV+XgMuftDR2U+3kLBUsfw=";
    };
  in {
    nixpkgs.overlays = [
      (_: prev: {
        curl-impersonate = prev.curl-impersonate.overrideAttrs (old: {
          postPatch =
            old.postPatch
            + ''
              cat ${brotliFix} >> patches/brotli.patch
            '';
        });
      })
    ];
  };

  flake.modules.homeManager.desktop = {pkgs, ...}: {
    home.packages = [pkgs.yt-dlp];
  };
}
