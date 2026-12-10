_: {
  flake.modules.nixos.desktop = {
    config,
    pkgs,
    ...
  }: let
    upgrade = pkgs.writeShellApplication {
      name = "nixconf-auto-upgrade";
      runtimeInputs = [config.nix.package config.programs.nh.package pkgs.coreutils pkgs.curl pkgs.git pkgs.libnotify pkgs.util-linux];
      text = ''
        user=mvs
        uid=$(id -u "$user")
        as_user() {
          runuser -u "$user" -- env HOME="/home/$user" PATH="$PATH" \
            XDG_RUNTIME_DIR="/run/user/$uid" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$uid/bus" "$@"
        }
        notify() {
          as_user notify-send --app-name=nixconf-update "$@" || true
        }

        cd /etc/nixos
        if [[ $(as_user git branch --show-current) != master ]] ||
          [[ -n $(as_user git status --porcelain -- . ':(exclude)flake.lock' ':(exclude)_sources') ]]; then
          notify "System update skipped" "/etc/nixos is not a clean master checkout."
          exit 0
        fi

        out=$(as_user mktemp -d)
        trap 'rm -rf "$out"' EXIT
        as_user cp -r flake.lock _sources "$out/"
        if ! as_user nh os build --update --out-link "$out/result" /etc/nixos; then
          as_user cp -r "$out/flake.lock" "$out/_sources" .
          notify -u critical "System update failed" "See journalctl -u nixconf-auto-upgrade."
          exit 1
        fi

        system=$(readlink -f "$out/result")
        if [[ $system == "$(readlink -f /run/current-system)" ]]; then
          exit 0
        fi
        nix-env --profile /nix/var/nix/profiles/system --set "$system"
        if ! "$system/bin/switch-to-configuration" switch; then
          notify -u critical "System switch failed" "The new system is the boot default. See journalctl -u nixconf-auto-upgrade."
          exit 1
        fi
        notify "System updated" "Switched to $(basename "$system")."
      '';
    };
  in {
    systemd = {
      services.nixconf-auto-upgrade = {
        description = "Update flake inputs, rebuild, and switch the system";
        after = ["network-online.target"];
        wants = ["network-online.target"];
        restartIfChanged = false;
        unitConfig.X-StopOnRemoval = false;
        startAt = "04:00";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${upgrade}/bin/nixconf-auto-upgrade";
        };
      };

      timers.nixconf-auto-upgrade.timerConfig = {
        Persistent = true;
        RandomizedDelaySec = "30min";
      };
    };
  };
}
