_: {
  flake.modules.homeManager.desktop = {pkgs, ...}: let
    discord-canary = pkgs.discord-canary.override {
      unwrappedDiscord = pkgs.discord-canary.unwrappedDiscord.overrideAttrs (old: {
        postInstall =
          (old.postInstall or "")
          + ''
            app=$out/opt/DiscordCanary
            ${pkgs.jq}/bin/jq --arg root "$app/modules" \
              '. + {disableUpdater: true, localModulesRoot: $root}' \
              "$app/resources/build_info.json" > build_info.json
            mv build_info.json "$app/resources/build_info.json"
          '';
      });
    };
  in {
    home.packages = [discord-canary];
    xdg.mimeApps = {
      enable = true;
      defaultApplications."x-scheme-handler/discord" = ["discord-canary.desktop"];
    };
  };
}
