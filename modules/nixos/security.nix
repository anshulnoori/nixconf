_: {
  flake.modules.nixos.base = {
    users = {
      mutableUsers = true;
      users.root.hashedPassword = "!";
    };
    systemd.sysusers.enable = false;
    # Creates users in place of the Perl activation script, keeping UIDs.
    services.userborn.enable = true;

    security.sudo-rs = {
      enable = true;
      execWheelOnly = true;
      wheelNeedsPassword = true;
    };
  };
}
