_: let
  module = {
    xdg.configFile."git/allowed_signers".text = ''
      anshulnoori@gmail.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINjLNqd9uRYC2EpxIj6CoSSwe0KOZ3q0mJeMEiMH+ATE
      anshulnoori@gmail.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF1s+TDNK8NtHueRDtGU3BkZXgZOtCLY0zHTnPSBjs7F
      amp@ampcode.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICAxzx0BEADz6g6gJl4Yym4WnRrYKFfMUMAf1DjkhD6J
      anshulnoori+github@gmail.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFzVmQzhajkwYF/s1jWyLwAAjGnmAhBqB3VEKP2S/Xwf
      anshulnoori+github@gmail.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINjLNqd9uRYC2EpxIj6CoSSwe0KOZ3q0mJeMEiMH+ATE
      246713988+maroonverticalshape@users.noreply.github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ9q+hfnkUS3lNwGHuRprxjm6bd2Logahr2jHmLT+jC3
    '';

    programs = {
      git = {
        enable = true;
        settings = {
          alias = {
            br = "branch";
            ci = "commit";
            co = "checkout";
            st = "status";
          };
          diff = {
            algorithm = "histogram";
            colorMoved = "zebra";
          };
          gpg = {
            format = "ssh";
            ssh.allowedSignersFile = "~/.config/git/allowed_signers";
          };
          init.defaultBranch = "main";
          merge.conflictStyle = "zdiff3";
          pull.rebase = true;
          push.autoSetupRemote = true;
          rerere = {
            enabled = true;
            autoUpdate = true;
          };
          user = {
            name = "Anshul Noori";
            email = "anshulnoori@gmail.com";
            useConfigOnly = true;
          };
        };
      };

      gh.enable = true;

      delta = {
        enable = true;
        enableGitIntegration = true;
        options = {
          line-numbers = true;
          navigate = true;
          side-by-side = true;
        };
      };

      lazygit.enable = true;

      zsh.shellAliases = {
        lg = "lazygit";
        lines = "git ls-files -z | xargs -0 wc -l";
      };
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

      programs = {
        git.settings = {
          commit.gpgSign = true;
          core.editor = "nvim";
          gpg.ssh.program = lib.getExe' pkgs._1password-gui "op-ssh-sign";
          tag.gpgSign = true;
          user.signingKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINjLNqd9uRYC2EpxIj6CoSSwe0KOZ3q0mJeMEiMH+ATE";
        };
        delta.options.syntax-theme = "base16-stylix";
        gh.settings.git_protocol = "ssh";
      };
    };

    desktop.stylix.targets.lazygit.enable = true;
  };
}
