_: {
  flake.modules.homeManager.desktop = _: {
    # Dropped until nixpkgs fixes the ffmpeg-kit hash: upstream re-uploaded
    # ffmpeg-kit-linux-x86_64-min-8.1.2.tar.gz on 2026-11-17.
    # home.packages = [pkgs.bluebubbles];
  };
}
