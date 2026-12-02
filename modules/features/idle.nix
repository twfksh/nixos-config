{
  # Idle management for the Mango session. Noctalia owns the lock screen, DPMS
  # and the idle ladder; the timeouts live in ./noctalia/idle.toml. swayidle
  # used to drive these in separate timeout commands, but it only sees
  # ext-idle-notify and logind inhibitors, so it cannot see the
  # org.freedesktop.ScreenSaver inhibitions that browsers and media players
  # hold while playing. Noctalia listens for those directly.
  #
  # MPRIS players that do not hold a screensaver inhibitor (fooyin, for
  # example) are covered by media-idle-inhibit, which holds a logind idle
  # inhibitor while anything is Playing. Noctalia monitors logind inhibitors
  # and pauses its behaviors while one is held.

  config,
  ...
}:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{

  flake.modules.nixos.idle =
    { pkgs, ... }:
    let
      # The idle behavior runs this from Noctalia. On AC the machine must stay
      # reachable over Tailscale, so only battery idles lead to suspend.
      idleSuspend = pkgs.writeShellApplication {
        name = "idle-suspend";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.noctalia
        ];
        text = ''
          ac_online() {
            ac_state=""
            for f in /sys/class/power_supply/A*/online; do
              [ -r "$f" ] || continue
              ac_state="$(cat "$f")"
              if [ "$ac_state" = 1 ]; then
                return 0
              fi
            done
            # No readable AC source at all: keep the machine reachable over
            # Tailscale rather than suspending on a guess.
            if [ -z "$ac_state" ]; then
              return 0
            fi
            return 1
          }

          if ac_online; then
            exit 0
          fi

          exec noctalia msg session lock-and-suspend
        '';
      };

      # Browsers and media players inhibit org.freedesktop.ScreenSaver, which
      # Noctalia already honors. This service extends the same behavior to
      # MPRIS players that only report their status, by holding a logind idle
      # inhibitor while anything is playing.
      mediaIdleInhibit = pkgs.writeShellApplication {
        name = "media-idle-inhibit";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.playerctl
          pkgs.systemd
        ];
        text = ''
          inhibit_pid=""

          hold() {
            systemd-inhibit --what=idle --who=media-idle-inhibit \
              --why="Media playback is active" --mode=block \
              sleep infinity &
            inhibit_pid=$!
          }

          release() {
            if [ -n "$inhibit_pid" ]; then
              kill "$inhibit_pid" 2>/dev/null || true
              wait "$inhibit_pid" 2>/dev/null || true
              inhibit_pid=""
            fi
          }

          trap release EXIT
          # Stop the unit on the first SIGTERM/SIGINT; the EXIT trap releases
          # the inhibitor. Without the explicit exit the loop would ignore
          # systemd's stop signal.
          trap 'release; exit 0' INT TERM

          while :; do
            if playerctl --all-players status 2>/dev/null | grep -qx Playing; then
              [ -n "$inhibit_pid" ] || hold
            else
              release
            fi
            sleep 5
          done
        '';
      };
    in
    {
      hjem.users.${identity.username}.xdg.config.files."noctalia/idle.toml".source =
        dots + "/noctalia/idle.toml";

      environment.systemPackages = [
        idleSuspend
        mediaIdleInhibit
      ];

      systemd.user.services.media-idle-inhibit = {
        description = "Inhibit idle while MPRIS media is playing";
        after = [ "mango-session.target" ];
        partOf = [ "mango-session.target" ];
        wantedBy = [ "mango-session.target" ];
        serviceConfig = {
          ExecStart = "${mediaIdleInhibit}/bin/media-idle-inhibit";
          Restart = "always";
          RestartSec = 2;
        };
      };
    };

}
