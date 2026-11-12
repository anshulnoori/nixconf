# Adapted from nixpkgs' removed brave-origin package (pkgs/applications/networking/browsers/brave).
# The source follows Brave's release channel through nvfetcher.
{
  lib,
  stdenv,
  callPackage,
  buildPackages,
  dpkg,
  adwaita-icon-theme,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  coreutils,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  gtk4,
  libdrm,
  libGL,
  libgbm,
  libkrb5,
  libpulseaudio,
  libuuid,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  nspr,
  nss,
  pango,
  pciutils,
  pipewire,
  qt6,
  snappy,
  speechd-minimal,
  udev,
  vulkan-loader,
  wayland,
  xdg-utils,
  zlib,
}: let
  release = (callPackage ../_sources/generated.nix {}).brave-origin;
  optDir = "opt/brave.com/brave-origin";

  deps = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    gtk4
    libdrm
    libGL
    libgbm
    libkrb5
    libpulseaudio
    libuuid
    libva
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
    nspr
    nss
    pango
    pciutils
    pipewire
    qt6.qtbase
    snappy
    speechd-minimal
    udev
    vulkan-loader
    wayland
    zlib
  ];

  rpath = lib.makeLibraryPath deps + ":" + lib.makeSearchPathOutput "lib" "lib64" deps;
in
  stdenv.mkDerivation {
    pname = "brave-origin";
    inherit (release) version src;

    __structuredAttrs = true;
    strictDeps = true;
    dontConfigure = true;
    dontBuild = true;
    dontPatchELF = true;
    doInstallCheck = true;

    nativeBuildInputs = [
      dpkg
      (buildPackages.wrapGAppsHook3.override {makeWrapper = buildPackages.makeShellWrapper;})
    ];

    buildInputs = [
      adwaita-icon-theme
      glib
      gsettings-desktop-schemas
      gtk3
      gtk4
    ];

    installPhase = ''
      runHook preInstall

      mkdir -p $out/bin
      cp -R usr/share $out
      cp -R opt $out/opt

      wrapper=$out/${optDir}/brave-origin
      substituteInPlace $wrapper \
        --replace-fail /bin/bash ${stdenv.shell} \
        --replace-fail CHROME_WRAPPER WRAPPER
      ln -s $wrapper $out/bin/brave-origin

      for exe in $out/${optDir}/{brave,chrome_crashpad_handler}; do
        patchelf \
          --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" \
          --set-rpath "${rpath}" $exe
      done

      substituteInPlace $out/share/applications/{brave-origin,com.brave.Origin}.desktop \
        --replace-fail /usr/bin/brave-origin-stable $out/bin/brave-origin
      substituteInPlace $out/share/gnome-control-center/default-apps/brave-origin.xml \
        --replace-fail /opt/brave.com $out/opt/brave.com
      substituteInPlace $out/${optDir}/default-app-block \
        --replace-fail /opt/brave.com $out/opt/brave.com

      for size in 16 24 32 48 64 128 256; do
        mkdir -p $out/share/icons/hicolor/''${size}x''${size}/apps
        ln -s $out/${optDir}/product_logo_$size.png \
          $out/share/icons/hicolor/''${size}x''${size}/apps/brave-origin.png
      done

      # ANGLE loads this copy by absolute path; the NixOS loader finds ICDs under /run/opengl-driver.
      rm $out/${optDir}/libvulkan.so.1
      ln -s ${lib.getLib vulkan-loader}/lib/libvulkan.so.1 $out/${optDir}/libvulkan.so.1

      ln -sf ${xdg-utils}/bin/xdg-settings $out/${optDir}/xdg-settings
      ln -sf ${xdg-utils}/bin/xdg-mime $out/${optDir}/xdg-mime

      runHook postInstall
    '';

    preFixup = ''
      gappsWrapperArgs+=(
        --prefix LD_LIBRARY_PATH : ${rpath}
        --prefix PATH : ${lib.makeBinPath deps}
        --suffix PATH : ${lib.makeBinPath [xdg-utils coreutils]}
        --set CHROME_WRAPPER brave-origin
        --add-flags "--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoEncoder\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+,WaylandWindowDecorations --enable-wayland-ime=true}}"
        --add-flags "--disable-features=OutdatedBuildDetector,UseChromeOSDirectVideoDecoder"
        --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto}}"
      )
    '';

    installCheckPhase = ''
      $out/${optDir}/brave --version
    '';

    meta = {
      description = "Privacy-oriented browser without rewards, wallet, or AI features";
      homepage = "https://brave.com/origin/";
      license = lib.licenses.mpl20;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      platforms = ["x86_64-linux"];
      mainProgram = "brave-origin";
    };
  }
