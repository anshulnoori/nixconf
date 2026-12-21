{inputs, ...}: {
  perSystem = {
    lib,
    pkgs,
    ...
  }: let
    home = inputs.self.nixosConfigurations.t1.config.home-manager.users.mvs;
    mimeDefaults = home.xdg.mimeApps.defaultApplications;
    notionCalendar = lib.findFirst (package: lib.getName package == "notion-calendar") null home.home.packages;
    mainBar = home.programs.waybar.settings.mainBar;
    notionCalendarWaybar = mainBar."tray#notion-calendar";
    rightCluster = mainBar."group/right-cluster".modules;
    notionCalendarIndex = lib.lists.findFirstIndex (module: module == "tray#notion-calendar") null rightCluster;
    trayExpanderIndex = lib.lists.findFirstIndex (module: module == "group/tray-expander") null rightCluster;
    waybar = home.programs.waybar.package;
  in {
    checks = lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
      notion-calendar =
        assert lib.assertMsg (notionCalendar != null) "Notion Calendar is not installed";
        assert lib.assertMsg (mimeDefaults."text/calendar" == ["com.cron.electron.desktop"]) "Notion Calendar is not the calendar default";
        assert lib.assertMsg (mimeDefaults."x-scheme-handler/cron" == ["com.cron.electron.desktop"]) "Notion Calendar is not the cron handler";
        assert lib.assertMsg (notionCalendarWaybar
          == {
            only-id-prefix = "Notion Calendar_status_icon_";
            text-file = "notion-calendar/waybar.json";
            menu-on-left-click = true;
          }) "Notion Calendar's Waybar module is misconfigured";
        assert lib.assertMsg (!(mainBar ? "custom/notion-calendar")) "Notion Calendar still has a separate custom item";
        assert lib.assertMsg (trayExpanderIndex != null && notionCalendarIndex == trayExpanderIndex + 1) "Notion Calendar is not immediately after Waybar's tray expander";
        assert lib.assertMsg (builtins.elem "tray" mainBar."group/tray-expander".modules) "Waybar's StatusNotifierItem tray is missing";
        assert lib.assertMsg (builtins.elem "Notion Calendar_status_icon_" mainBar.tray.ignore-list) "Notion Calendar's duplicate tray icon is not ignored";
        assert lib.assertMsg (builtins.elem ../../home/desktop/waybar/tray-text.patch waybar.patches) "Waybar's native tray text support is missing";
          pkgs.runCommand "nixconf-notion-calendar" {
            nativeBuildInputs = [
              pkgs.desktop-file-utils
              pkgs.jq
              pkgs.nodejs
              pkgs.shellcheck-minimal
            ];
          } ''
            test -x ${notionCalendar}/bin/notion-calendar
            test -x ${notionCalendar}/bin/notion-calendar-waybar
            test -r ${notionCalendar}/share/applications/com.cron.electron.desktop
            grep -F -- \
              '--enable-features=GlobalShortcutsPortal,GlobalShortcutsPortalPreferredTrigger' \
              ${notionCalendar}/bin/notion-calendar >/dev/null
            ! grep -Fq 'WaylandWindowDecorations' \
              ${notionCalendar}/bin/notion-calendar
            grep -aFq \
              'titleBarStyle:process.platform===`darwin`?`hiddenInset`:`hidden`' \
              ${notionCalendar}/libexec/notion-calendar/app.asar
            desktop-file-validate \
              ${notionCalendar}/share/applications/com.cron.electron.desktop
            shellcheck ${notionCalendar}/bin/notion-calendar-waybar
            grep -Fx 'MimeType=x-scheme-handler/cron;text/calendar;' \
              ${notionCalendar}/share/applications/com.cron.electron.desktop >/dev/null
            XDG_RUNTIME_DIR="$TMPDIR/runtime" \
              ${notionCalendar}/bin/notion-calendar-waybar \
              | jq -e '
                  .text == "󰃭"
                  and .class == "offline"
                  and .alt == "offline"
                ' >/dev/null

            waybar_test="$TMPDIR/notion-calendar-waybar"
            fake_calendar="$TMPDIR/notion-calendar-launch"
            cat >"$fake_calendar" <<EOF
            #!${pkgs.runtimeShell}
            touch "$TMPDIR/calendar-launched"
            EOF
            chmod 0755 "$fake_calendar"
            substitute ${notionCalendar}/bin/notion-calendar-waybar "$waybar_test" \
              --replace-fail '/proc/' "$TMPDIR/proc/" \
              --replace-fail '${notionCalendar}/bin/notion-calendar' "$fake_calendar"
            chmod 0755 "$waybar_test"

            mkdir -p "$TMPDIR/runtime/notion-calendar" "$TMPDIR/proc"
            printf '%s\n' \
              '{"text":"stale","tooltip":"stale","class":"active","alt":"active"}' \
              >"$TMPDIR/runtime/notion-calendar/waybar.json"

            calendar_pid=
            cleanup_calendar() {
              if [ -n "$calendar_pid" ]; then
                kill "$calendar_pid" 2>/dev/null || true
                wait "$calendar_pid" 2>/dev/null || true
              fi
            }
            trap cleanup_calendar EXIT
            node -e '
              const fs = require("node:fs");
              process.on("SIGUSR1", () => {
                fs.writeFileSync(process.argv[2], "");
              });
              process.on("SIGUSR2", () => {
                fs.writeFileSync(process.argv[3], "");
                process.exit(0);
              });
              fs.writeFileSync(process.argv[1], "");
              setTimeout(() => {}, 10000);
            ' \
              "$TMPDIR/calendar-ready" \
              "$TMPDIR/calendar-activated" \
              "$TMPDIR/calendar-menu-opened" \
              ${notionCalendar}/libexec/notion-calendar/app.asar &
            calendar_pid=$!
            for _attempt in 1 2 3 4 5 6 7 8 9 10; do
              [ -e "$TMPDIR/calendar-ready" ] && break
              sleep 0.1
            done
            test -e "$TMPDIR/calendar-ready"
            mkdir "$TMPDIR/proc/$calendar_pid"
            printf '%s\0' node -e integration-test \
              ${notionCalendar}/libexec/notion-calendar/app.asar \
              >"$TMPDIR/proc/$calendar_pid/cmdline"
            printf '%s\n' "$calendar_pid" >"$TMPDIR/runtime/notion-calendar/pid"
            XDG_RUNTIME_DIR="$TMPDIR/runtime" \
              "$waybar_test" \
              | jq -e '.class == "active" and .alt == "active"' >/dev/null
            XDG_RUNTIME_DIR="$TMPDIR/runtime" "$waybar_test" --activate
            for _attempt in 1 2 3 4 5 6 7 8 9 10; do
              [ -e "$TMPDIR/calendar-activated" ] && break
              sleep 0.1
            done
            test -e "$TMPDIR/calendar-activated"
            XDG_RUNTIME_DIR="$TMPDIR/runtime" "$waybar_test" --menu
            wait "$calendar_pid"
            rm -rf "$TMPDIR/proc/$calendar_pid"
            calendar_pid=
            trap - EXIT
            test -e "$TMPDIR/calendar-menu-opened"

            XDG_RUNTIME_DIR="$TMPDIR/runtime" \
              "$waybar_test" \
              | jq -e '.class == "offline" and .alt == "offline"' >/dev/null
            XDG_RUNTIME_DIR="$TMPDIR/runtime" "$waybar_test" --activate
            test -e "$TMPDIR/calendar-launched"
            printf '%s\n' "$PPID" >"$TMPDIR/runtime/notion-calendar/pid"
            mkdir "$TMPDIR/proc/$PPID"
            printf '%s\0' unrelated-process >"$TMPDIR/proc/$PPID/cmdline"
            if XDG_RUNTIME_DIR="$TMPDIR/runtime" \
              "$waybar_test" --menu 2>/dev/null; then
              printf '%s\n' 'The Waybar helper signaled a stale process.' >&2
              exit 1
            fi

            node <<'EOF'
            const assert = require("node:assert/strict");
            const fs = require("node:fs");
            const { normalizeProcessArguments } = require("${../../../packages/notion-calendar/linux-integration.cjs}");
            const integration = require("${../../../packages/notion-calendar/linux-integration.cjs}");

            assert.deepEqual(
              normalizeProcessArguments([
                "electron",
                "file:///tmp/calendar%20invite.ics",
                "cron://calendar/meeting",
              ]),
              ["electron", "/tmp/calendar invite.ics", "cron://calendar/meeting"],
            );

            process.env.XDG_RUNTIME_DIR = process.env.TMPDIR + "/mapping-runtime";
            integration.updateWaybar({
              title: "  5m · Design review  ",
              tooltip: "First line\nSecond line  ",
            });
            assert.deepEqual(
              JSON.parse(
                fs.readFileSync(
                  process.env.XDG_RUNTIME_DIR + "/notion-calendar/waybar.json",
                  "utf8",
                ),
              ),
              {
                text: "  5m · Design review  ",
                tooltip: "First line\nSecond line  ",
                class: "active",
                alt: "active",
              },
            );
            integration.updateWaybar();
            assert.equal(
              JSON.parse(
                fs.readFileSync(
                  process.env.XDG_RUNTIME_DIR + "/notion-calendar/waybar.json",
                  "utf8",
                ),
              ).class,
              "idle",
            );
            integration.clearWaybar();
            assert.equal(
              JSON.parse(
                fs.readFileSync(
                  process.env.XDG_RUNTIME_DIR + "/notion-calendar/waybar.json",
                  "utf8",
                ),
              ).class,
              "offline",
            );

            process.env.XDG_CONFIG_HOME = process.env.TMPDIR + "/config";
            integration.setLoginItemSettings(null, { openAtLogin: true });
            const autostart = process.env.XDG_CONFIG_HOME + "/autostart/com.cron.electron.desktop";
            assert.match(
              fs.readFileSync(autostart, "utf8"),
              /^Exec=notion-calendar --from-login$/m,
            );
            assert.equal(fs.statSync(autostart).mode & 0o777, 0o600);
            assert.equal(integration.getLoginItemSettings(null, {}).openAtLogin, true);
            integration.setLoginItemSettings(null, { openAtLogin: false });
            assert.equal(fs.existsSync(autostart), false);
            EOF
            test -x ${waybar}/bin/waybar
            touch "$out"
          '';
    };
  };
}
