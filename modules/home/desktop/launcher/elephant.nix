_: {
  flake.modules.homeManager.desktop = {
    config,
    osConfig,
    pkgs,
    ...
  }: let
    toml = pkgs.formats.toml {};
  in {
    home.packages = [pkgs.wl-clipboard];

    systemd.user.services.elephant.Unit.X-Restart-Triggers = [
      config.home.path
      osConfig.system.path
    ];

    services.elephant.enable = true;

    xdg.configFile = {
      "elephant/calc.toml".source = toml.generate "elephant-calc.toml" {
        async = false;
      };
      "elephant/desktopapplications.toml".source = toml.generate "elephant-desktopapplications.toml" {
        show_actions = false;
        only_search_title = true;
        history = false;
      };
      "elephant/websearch.toml".source = toml.generate "elephant-websearch.toml" {
        entries = [
          {
            name = "Search";
            default = true;
            url = "https://duckduckgo.com/?q=%TERM%";
          }
        ];
      };
      "elephant/symbols.toml".source = toml.generate "elephant-symbols.toml" {
        command = "wl-copy";
      };
    };
  };
}
