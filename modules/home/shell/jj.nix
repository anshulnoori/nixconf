_: let
  module = {
    programs = {
      jujutsu = {
        enable = true;
        settings = {
          user = {
            name = "Anshul Noori";
            email = "anshulnoori@gmail.com";
          };
          git = {
            colocate = true;
            write-change-id-header = true;
          };
          ui = {
            default-command = "log";
            diff-formatter = ":git";
            pager = "delta";
          };
        };
      };

      zsh.shellAliases.j = "jj";
    };
  };
in {
  flake.modules.homeManager = {
    orb = module;

    base = {
      lib,
      pkgs,
      ...
    }: {
      imports = [module];

      programs.jujutsu.settings = {
        revsets.git-sign-on-push = "~signed() & mine()";
        signing = {
          behavior = "drop";
          backend = "ssh";
          key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINjLNqd9uRYC2EpxIj6CoSSwe0KOZ3q0mJeMEiMH+ATE";
          backends.ssh = {
            program = lib.getExe' pkgs._1password-gui "op-ssh-sign";
            allowed-signers = "~/.config/git/allowed_signers";
          };
        };
        ui.editor = "nvim";
      };
    };
  };
}
