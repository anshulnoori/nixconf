_: {
  flake.modules.homeManager.desktop = {
    config,
    pkgs,
    ...
  }: {
    programs.mpv = {
      enable = true;
      config.ytdl-format = "bestvideo+bestaudio/best";
      scripts = [pkgs.mpvScripts.mpris];
    };
    # The ani-cli wrapper puts its own mpv first on PATH; use the system build.
    home.sessionVariables.ANI_CLI_PLAYER = "${config.programs.mpv.finalPackage}/bin/mpv";
    stylix.targets.mpv.enable = true;

    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "audio/flac" = ["mpv.desktop"];
        "audio/mpeg" = ["mpv.desktop"];
        "audio/ogg" = ["mpv.desktop"];
        "image/gif" = ["mpv.desktop"];
        "image/jpeg" = ["mpv.desktop"];
        "image/png" = ["mpv.desktop"];
        "image/webp" = ["mpv.desktop"];
        "video/mp4" = ["mpv.desktop"];
        "video/webm" = ["mpv.desktop"];
        "video/x-matroska" = ["mpv.desktop"];
      };
    };
  };
}
