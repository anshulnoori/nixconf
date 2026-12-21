_: {
  flake.modules.nixos.base = {
    users = {
      mutableUsers = true;
      users.root.hashedPassword = "!";
    };
    systemd.sysusers.enable = false;

    security.sudo-rs = {
      enable = true;
      execWheelOnly = true;
      wheelNeedsPassword = true;
    };
  };
}
