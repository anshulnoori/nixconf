_: let
  # Crypt's service listens here; Crypt doesn't let it be configured.
  port = 49731;
  httpsPort = 8443;
in {
  flake.modules.nixos.desktop = {
    config,
    lib,
    ...
  }: {
    # Crypt only lets other devices in over HTTPS, so Tailscale serves its web
    # app to the tailnet with the machine's ts.net certificate.
    systemd.services.crypt-tailscale-serve = {
      description = "Serve Crypt to the tailnet over HTTPS";
      after = ["tailscaled.service"];
      wants = ["tailscaled.service"];
      wantedBy = ["multi-user.target"];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        Restart = "on-failure";
        RestartSec = 30;
        ExecStart = "${lib.getExe config.services.tailscale.package} serve --bg --https=${toString httpsPort} http://127.0.0.1:${toString port}";
        ExecStop = "${lib.getExe config.services.tailscale.package} serve --https=${toString httpsPort} off";
      };
    };
  };

  flake.modules.homeManager.desktop = {pkgs, ...}: let
    crypt = pkgs.callPackage ../../../packages/crypt.nix {};
  in {
    home.packages = [crypt];

    # Keeps Crypt's service up without its window, so paired devices can
    # reach it. The window connects to this service instead of starting one.
    systemd.user.services.crypt = {
      Unit.Description = "Crypt mail service";
      Install.WantedBy = ["default.target"];
      Service = {
        ExecStart = "${crypt}/bin/inbox --serve";
        # Crypt finds tailnet addresses with the tailscale CLI.
        Environment = "PATH=${pkgs.lib.makeBinPath [pkgs.tailscale]}";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };
  };
}
