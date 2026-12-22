{inputs, ...}: {
  flake.modules.homeManager.desktop = {
    imports = [inputs.monorepo.homeModules.ani-tui];

    # The server option, on by default, runs `ani-tui serve` as a user
    # service, so t1 syncs with other devices on the tailnet.
    programs.ani-tui.enable = true;
  };
}
