{moduleWithSystem, ...}: {
  flake.modules.homeManager.base = moduleWithSystem (
    {config, ...}: {
      home.packages = [config.packages.amp-cli];
    }
  );

  flake.modules.homeManager.desktop = moduleWithSystem (
    {config, ...}: {pkgs, ...}: {
      home.packages = [config.packages.amp-desktop pkgs.labwc pkgs.wlr-randr];

      # The app owns amp-desktop-runner.service; it writes and enables the unit itself.
      systemd.user.services.amp-desktop-update = {
        Unit.Description = "Update the Amp desktop app";
        Service = {
          Type = "oneshot";
          ExecStart = "${config.packages.amp-desktop}/bin/amp-desktop-update";
        };
      };

      systemd.user.timers.amp-desktop-update = {
        Unit.Description = "Update the Amp desktop app";
        Timer = {
          OnCalendar = "hourly";
          Persistent = true;
          RandomizedDelaySec = "10m";
        };
        Install.WantedBy = ["timers.target"];
      };
    }
  );
}
