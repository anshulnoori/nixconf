{
  lib,
  stdenv,
  callPackage,
  buildPackages,
  fetchurl,
  makeDesktopItem,
  copyDesktopItems,
  p7zip,
  asar,
  electron_43,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  xdg-utils,
}: let
  release = (callPackage ../_sources/generated.nix {}).scape;
  electron = electron_43;
  libexec = "libexec/scape";

  betterSqlite3 = rec {
    # The version Scape bundles. Its release has no Electron 43 build, and
    # 12.12.0 changes only the bundled SQLite and build files, so its native
    # binding runs under the bundled 12.11.1 JavaScript.
    version = "12.11.1";
    binaryVersion = "12.12.0";
    abi = "148";
    src = fetchurl {
      url = "https://github.com/WiseLibs/better-sqlite3/releases/download/v${binaryVersion}/better-sqlite3-v${binaryVersion}-electron-v${abi}-linux-x64.tar.gz";
      hash = "sha256-Oc5afADGTdqRcZxN6IDokYFcvR9scMNnoFt5p0OLWx8=";
    };
  };
in
  stdenv.mkDerivation {
    pname = "scape";
    inherit (release) version src;

    __structuredAttrs = true;
    strictDeps = true;
    dontConfigure = true;
    dontBuild = true;
    dontWrapGApps = true;
    dontPatchELF = true;
    dontStrip = true;
    doInstallCheck = true;

    nativeBuildInputs = [
      p7zip
      asar
      copyDesktopItems
      (buildPackages.wrapGAppsHook3.override {makeWrapper = buildPackages.makeShellWrapper;})
    ];

    buildInputs = [
      glib
      gsettings-desktop-schemas
      gtk3
    ];

    unpackPhase = ''
      runHook preUnpack

      7z x -y -osetup $src >/dev/null
      app=setup/lib/app
      resources=$app/resources

      bundledElectron=$(grep -aoE 'Electron/[0-9]+\.[0-9]+\.[0-9]+' $app/Scape.exe | head -1 | cut -d/ -f2)
      if [[ ''${bundledElectron%%.*} != ${lib.versions.major electron.version} ]]; then
        echo "Scape ${release.version} bundles Electron $bundledElectron, not ${lib.versions.major electron.version}" >&2
        exit 1
      fi

      asar extract-file $resources/app.asar node_modules/better-sqlite3/package.json
      bundledSqlite=$(grep -oP '"version":\s*"\K[^"]+' package.json)
      if [[ $bundledSqlite != ${betterSqlite3.version} ]]; then
        echo "Scape ${release.version} bundles better-sqlite3 $bundledSqlite, not ${betterSqlite3.version}" >&2
        exit 1
      fi

      asar extract-file $resources/app.asar assets/icons/app-icon.png

      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/libexec $out/bin $out/share/icons/hicolor/512x512/apps
      cp -R ${electron}/libexec/electron $out/${libexec}
      chmod -R u+w $out/${libexec}
      mv $out/${libexec}/electron $out/${libexec}/scape
      rm -f $out/${libexec}/resources/default_app.asar

      cp -R $resources/app.asar $resources/app.asar.unpacked $resources/todesktop-runtime-config.json \
        $out/${libexec}/resources/
      tar xzf ${betterSqlite3.src} -C $out/${libexec}/resources/app.asar.unpacked/node_modules/better-sqlite3
      patchelf --set-rpath ${lib.makeLibraryPath [stdenv.cc.cc]} \
        $out/${libexec}/resources/app.asar.unpacked/node_modules/better-sqlite3/build/Release/better_sqlite3.node

      cp app-icon.png $out/share/icons/hicolor/512x512/apps/scape.png

      runHook postInstall
    '';

    preFixup = ''
      makeShellWrapper $out/${libexec}/scape $out/bin/scape \
        "''${gappsWrapperArgs[@]}" \
        --suffix PATH : ${lib.makeBinPath [xdg-utils]} \
        --set CHROME_DESKTOP scape.desktop \
        --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"
    '';

    desktopItems = [
      (makeDesktopItem {
        name = "scape";
        desktopName = "Scape";
        comment = "Email client";
        exec = "scape %U";
        icon = "scape";
        startupWMClass = "Scape";
        categories = ["Network" "Email" "Office"];
        mimeTypes = ["x-scheme-handler/scape" "x-scheme-handler/mailto"];
      })
    ];

    installCheckPhase = ''
      test "$(cat $out/${libexec}/version)" = ${electron.version}
      test -r $out/${libexec}/resources/app.asar.unpacked/node_modules/better-sqlite3/build/Release/better_sqlite3.node
    '';

    meta = {
      description = "Desktop email client, built from the Windows release";
      homepage = "https://scape.app";
      license = lib.licenses.unfree;
      sourceProvenance = [lib.sourceTypes.binaryBytecode lib.sourceTypes.binaryNativeCode];
      platforms = ["x86_64-linux"];
      mainProgram = "scape";
    };
  }
