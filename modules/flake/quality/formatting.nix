_: {
  perSystem = {config, ...}: {
    treefmt = {
      flakeCheck = false;
      settings.global.excludes = ["_sources/**"];
      programs = {
        alejandra.enable = true;
        prettier = {
          enable = true;
          includes = [
            "*.json"
            "*.md"
            "*.yaml"
            "*.yml"
          ];
        };
        shfmt = {
          enable = true;
          indent_size = 2;
          simplify = true;
        };
      };
    };

    checks.treefmt = (config.treefmt.build.check config.treefmt.projectRoot).overrideAttrs {
      GIT_CONFIG_NOSYSTEM = "1";
      GIT_CONFIG_COUNT = "1";
      GIT_CONFIG_KEY_0 = "core.hooksPath";
      GIT_CONFIG_VALUE_0 = "/dev/null";
      PRE_COMMIT_ALLOW_NO_CONFIG = "1";
    };
  };
}
