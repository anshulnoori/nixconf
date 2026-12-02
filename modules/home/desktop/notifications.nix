_: {
  flake.modules.homeManager.desktop = {
    config,
    pkgs,
    ...
  }: let
    colors = config.lib.stylix.colors;
    notifications = pkgs.writeShellApplication {
      name = "nixconf-notifications";
      runtimeInputs = with pkgs; [jq libnotify mako walker];
      text = ''
        case "''${1:-}" in
          "")
            exec walker --width 600 --minheight 1 --maxheight 630 \
              --placeholder "Notifications…" --provider menus:nixconf-notifications
            ;;
          list)
            makoctl history -j |
              jq -r '.[] | [.id, .app_name, .app_icon // "", .summary, (.body | gsub("\\s+"; " "))] | @tsv'
            ;;
          show)
            makoctl history -j | jq -r --argjson id "$2" '
              .[] | select(.id == $id) | .app_name, .urgency, (.app_icon // ""), .summary, .body' | {
              IFS= read -r app
              IFS= read -r urgency
              IFS= read -r icon
              IFS= read -r summary
              body=$(cat)
              notify-send --app-name="$app" --urgency="$urgency" --icon="$icon" "$summary" "$body"
            }
            ;;
          *)
            printf 'Usage: nixconf-notifications [list|show ID]\n' >&2
            exit 2
            ;;
        esac
      '';
    };
  in {
    home.packages = [notifications];
    xdg.configFile."elephant/menus/nixconf-notifications.lua".text = ''
      Name = "nixconf-notifications"
      NamePretty = "Notifications"
      Cache = false
      HideFromProviderlist = true
      FixedOrder = true

      function GetEntries()
        local entries = {}
        local handle = io.popen("nixconf-notifications list 2>/dev/null")
        if handle then
          for line in handle:lines() do
            local id, app, icon, summary, body = line:match("^(%d+)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t(.*)$")
            if id then
              local text = app .. ": " .. summary
              if body ~= "" then
                text = text .. " — " .. body
              end
              table.insert(entries, {
                Text = text,
                Value = id,
                Icon = icon,
                Actions = { select = "nixconf-notifications show %VALUE%" },
              })
            end
          end
          handle:close()
        end
        return entries
      end
    '';
    stylix.targets.mako.enable = false;

    services.mako = {
      enable = true;
      settings = {
        anchor = "top-right";
        group-by = "app-name,summary,body";
        default-timeout = 5000;
        max-history = 50;
        width = 320;
        outer-margin = 8;
        padding = "8,10";
        border-size = 2;
        border-radius = 0;
        max-icon-size = 24;
        font = "${config.stylix.fonts.monospace.name} 10";
        text-color = "#${colors.base05}";
        border-color = "#${colors.base0D}";
        background-color = "#${colors.base00}";
        "mode=do-not-disturb".invisible = true;
        "mode=do-not-disturb app-name=notify-send".invisible = false;
        "mode=do-not-disturb app-name=nixconf-menu".invisible = false;
        "mode=do-not-disturb app-name=nixconf-capture".invisible = false;
        "mode=do-not-disturb app-name=nixconf-update".invisible = false;
        "app-name=nixconf-update" = {
          default-timeout = 0;
          ignore-timeout = 1;
        };
        "urgency=critical" = {
          default-timeout = 0;
          layer = "overlay";
        };
        "summary~=\"Screenshot saved\"" = {
          max-icon-size = 64;
          on-button-left = "invoke-default-action";
          format = "<b>%s</b>\\n%b";
        };
        "summary~=\"Screen recording saved\"" = {
          max-icon-size = 64;
          on-button-left = "invoke-default-action";
          format = "<b>%s</b>\\n%b";
        };
      };
    };
  };
}
