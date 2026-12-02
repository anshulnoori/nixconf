{
  lib,
  stdenvNoCC,
  callPackage,
  asar,
  imagemagick,
  jq,
  makeWrapper,
  nodejs,
  unzip,
  electron_44,
  coreutils,
  runtimeShell,
}: let
  release = (callPackage ../../_sources/generated.nix {}).notion-calendar;
  electron = electron_44;
in
  stdenvNoCC.mkDerivation {
    pname = "notion-calendar";
    inherit (release) version src;
    dontUnpack = true;

    nativeBuildInputs = [
      asar
      imagemagick
      jq
      makeWrapper
      nodejs
      unzip
    ];

    buildPhase = ''
      runHook preBuild

      unzip -q "$src"
      asar extract \
        'Notion Calendar.app/Contents/Resources/app.asar' \
        app

      jq -e --arg version "$version" '
        .name == "notion-calendar-web"
        and .version == $version
        and .main == "./build/main/main.js"
      ' app/package.json >/dev/null

      bundledElectron=$(unzip -p "$src" \
        'Notion Calendar.app/Contents/Frameworks/Electron Framework.framework/Versions/A/Resources/Info.plist' \
        | grep -A1 '<key>CFBundleVersion</key>' | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
      if [[ ''${bundledElectron%%.*} != ${lib.versions.major electron.version} ]]; then
        echo "Notion Calendar ${release.version} bundles Electron $bundledElectron, not ${lib.versions.major electron.version}" >&2
        exit 1
      fi

      if find app -type f \( \
        -name '*.node' -o \
        -name '*.dll' -o \
        -name '*.dylib' -o \
        -name '*.so' \
      \) -print -quit | grep -q .; then
        echo 'The upstream application now contains native code. Review architecture support.' >&2
        exit 1
      fi

      install -m 0644 ${./linux-integration.cjs} app/build/main/linux-integration.cjs
      node ${./patch-app.mjs} app/build/main/main.js
      node --check app/build/main/main.js
      node --check app/build/main/linux-integration.cjs
      node ${./startup.test.mjs} app/build/main/main.js
      asar pack app notion-calendar.asar

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      install -Dm644 notion-calendar.asar "$out/libexec/notion-calendar/app.asar"
      install -Dm644 ${./com.cron.electron.desktop} \
        "$out/share/applications/com.cron.electron.desktop"

      mkdir -p "$out/share/icons/hicolor/256x256/apps"
      magick 'app/assets/icon.ico[0]' \
        "$out/share/icons/hicolor/256x256/apps/notion-calendar.png"

      makeWrapper ${lib.getExe electron} "$out/bin/notion-calendar" \
        --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
        --set-default ELECTRON_IS_DEV 0 \
        --add-flags '--ozone-platform-hint=auto' \
        --add-flags '--enable-features=GlobalShortcutsPortal,GlobalShortcutsPortalPreferredTrigger' \
        --add-flags '--class=com.cron.electron' \
        --add-flags "$out/libexec/notion-calendar/app.asar"

      substitute ${./notion-calendar-waybar} "$out/bin/notion-calendar-waybar" \
        --replace-fail '#!/usr/bin/env bash' '#!${runtimeShell}' \
        --replace-fail '@coreutils@' '${coreutils}' \
        --replace-fail '@notionCalendar@' "$out/bin/notion-calendar" \
        --replace-fail '@notionCalendarAsar@' "$out/libexec/notion-calendar/app.asar"
      chmod 0755 "$out/bin/notion-calendar-waybar"

      runHook postInstall
    '';

    meta = {
      description = "Official Notion Calendar desktop application patched for Linux";
      homepage = "https://www.notion.com/product/calendar";
      license = lib.licenses.unfree;
      sourceProvenance = [lib.sourceTypes.binaryBytecode];
      platforms = ["x86_64-linux"];
      mainProgram = "notion-calendar";
    };
  }
