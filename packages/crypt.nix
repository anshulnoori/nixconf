{
  lib,
  stdenv,
  callPackage,
  autoPatchelfHook,
  makeWrapper,
  squashfsTools,
  libGL,
  libX11,
  libXcursor,
  libXi,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
  xdg-utils,
}: let
  release = (callPackage ../_sources/generated.nix {}).crypt;
in
  stdenv.mkDerivation {
    pname = "crypt";
    inherit (release) version src;

    strictDeps = true;
    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;

    nativeBuildInputs = [
      autoPatchelfHook
      makeWrapper
      squashfsTools
    ];

    buildInputs = [stdenv.cc.cc];

    # Crypt's AppImage runtime is its own, so appimageTools can't find the
    # payload. The squashfs image starts where the runtime's ELF file ends.
    unpackPhase = ''
      runHook preUnpack

      offset=$(( $(od -An -j40 -N8 -tu8 $src) + $(od -An -j58 -N2 -tu2 $src) * $(od -An -j60 -N2 -tu2 $src) ))
      unsquashfs -q -d root -o "$offset" $src >/dev/null

      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      cp -R root/usr/bin root/usr/share $out/
      substituteInPlace $out/share/applications/ly.anoma.inbox.desktop \
        --replace-fail 'Exec=inbox' "Exec=$out/bin/inbox"

      runHook postInstall
    '';

    # The window and renderer libraries are loaded with dlopen.
    # Crypt adds Gmail with an app password unless CRYPT_GOOGLE_SIGN_IN is 1.
    postFixup = ''
      wrapProgram $out/bin/inbox \
        --set-default CRYPT_GOOGLE_SIGN_IN 1 \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [libGL libX11 libXcursor libXi libxcb libxkbcommon vulkan-loader wayland]} \
        --suffix PATH : ${lib.makeBinPath [xdg-utils]}
    '';

    meta = {
      description = "Mail client that keeps your mail on your machines";
      homepage = "https://anoma.ly/crypt/";
      license = lib.licenses.unfree;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      platforms = ["x86_64-linux"];
      mainProgram = "inbox";
    };
  }
