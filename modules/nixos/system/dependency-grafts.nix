_: {
  flake.modules.nixos.base = {
    lib,
    pkgs,
    ...
  }: let
    graft = outputs: old: new:
      if lib.versionOlder old.version new.version
      then
        map (output: {
          oldDependency = old.${output};
          newDependency = new.${output};
        })
        outputs
      else lib.warn "dependency-grafts: nixpkgs ships ${old.name}; remove its graft" [];
    ffmpeg = outputs: old:
      graft outputs old ((old.override {
          # 9.1.0, not 9.1, so store names keep the length of 9.0.2.
          version = "9.1.0";
          source = pkgs.fetchgit {
            url = "https://git.ffmpeg.org/ffmpeg.git";
            rev = "n9.1";
            hash = "sha256-XK9nk9wqoINbMqjTE6dWm4E5b3wmke4vsqeHshgu6UQ=";
          };
        }).overrideAttrs (previous: {
          patches = lib.filter (patch: patch.name or "" != "openapv-1.1-compat.patch") previous.patches;
          # 9.1 removed the OpenGL output device.
          configureFlags = lib.subtractLists ["--enable-opengl" "--disable-opengl"] previous.configureFlags;
        }));
    unbound = old:
      graft ["lib"] old (old.overrideAttrs (_: previous: {
        version = "1.26.3";
        src = previous.src.override {
          hash = "sha256-BX+5+lZGgFFhGVGW8hAvSjrpT2jc8yOwhlSSTfqjgB4=";
        };
      }));
  in {
    system.replaceDependencies.replacements = lib.concatLists [
      (ffmpeg ["bin" "data" "lib"] pkgs.ffmpeg)
      (ffmpeg ["bin" "data" "lib"] pkgs.ffmpeg-headless)
      (ffmpeg ["bin" "data" "lib" "man"] pkgs.ffmpeg-full)
      (ffmpeg ["data" "lib"] pkgs.pkgsi686Linux.ffmpeg-headless)
      (ffmpeg ["data" "lib"] pkgs.gpu-screen-recorder.passthru.ffmpeg)
      (unbound pkgs.unbound)
      (unbound pkgs.pkgsi686Linux.unbound)
    ];
  };
}
