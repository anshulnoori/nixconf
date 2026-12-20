_: {
  flake.modules.homeManager.desktop = {pkgs, ...}: let
    crypt = pkgs.callPackage ../../../packages/crypt.nix {};
    tailscale = "${pkgs.tailscale}/bin/tailscale --socket=%t/crypt-tailscale.sock";
  in {
    home.packages = [crypt];

    systemd.user.services = {
      # Keeps Crypt's service up without its window, so paired devices can
      # reach it. The window connects to this service instead of starting one.
      crypt = {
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

      # Crypt only lets other devices in over HTTPS, so a tailnet node of its
      # own serves it at https://crypt.<tailnet>.ts.net. It runs in userspace,
      # so it needs no root and leaves t1's own Tailscale alone.
      crypt-tailscale = {
        Unit.Description = "Tailscale node for Crypt";
        Install.WantedBy = ["default.target"];
        Service = {
          ExecStart = "${pkgs.tailscale}/bin/tailscaled --tun=userspace-networking --statedir=%S/crypt-tailscale --socket=%t/crypt-tailscale.sock --port=0";
          StateDirectory = "crypt-tailscale";
          Restart = "on-failure";
          RestartSec = 5;
        };
      };

      # Fails until the node is logged in once, then keeps retrying.
      crypt-tailscale-serve = {
        Unit = {
          Description = "Serve Crypt from its Tailscale node";
          After = ["crypt-tailscale.service"];
          BindsTo = ["crypt-tailscale.service"];
        };
        Install.WantedBy = ["crypt-tailscale.service"];
        Service = {
          Type = "oneshot";
          RemainAfterExit = true;
          Restart = "on-failure";
          RestartSec = 30;
          ExecStart = "${tailscale} serve --bg --https=443 http://127.0.0.1:49731";
        };
      };
    };
  };
}
