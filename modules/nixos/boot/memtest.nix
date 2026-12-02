_: {
  flake.modules.nixos.base = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.boot.loader.limine;
    memtest = "${config.boot.loader.efi.efiSysMountPoint}/efi/memtest86/memtest.efi";
  in {
    boot.loader.limine = {
      additionalFiles."efi/memtest86/memtest.efi" = pkgs.memtest86plus.efi;

      extraEntries = ''
        /Memtest86+
          protocol: efi
          path: boot():/efi/memtest86/memtest.efi
      '';

      extraInstallCommands = lib.mkIf cfg.secureBoot.enable ''
        ${lib.getExe config.system.build.verifySignedEfi} ${lib.escapeShellArg memtest}
      '';
    };
  };
}
