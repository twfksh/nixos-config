{
  # The MangoWM session. The compositor, its session entry and the portal /
  # XWayland / graphical-desktop plumbing come from the upstream 0.19.3 flake
  # module; this aspect adds the session services and links the plain config
  # kept beside it.

  config,
  inputs,
  ...
}:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{

  flake.modules.nixos.desktop-mango = { pkgs, config, ... }: {
    imports = [ inputs.mangowm.nixosModules.mango ];

    programs.mango.enable = true;

    # Mango handles the lid itself (switchbind in ./config.conf).
    # logind must not suspend on lid close, or it would race the compositor
    # before Mango can disable the internal panel. The mango-lid script turns
    # the panel off and stays awake on AC (so the machine remains reachable
    # over Tailscale), and calls `systemctl suspend` on battery.
    # NixOS reloads logind, so this does not disturb the running session.
    services.logind.settings.Login = {
      HandleLidSwitch = "ignore";
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked = "ignore";
    };

    # Dynamic lid behavior: on close with an external monitor, move the
    # external to the origin and disable the internal panel, which makes Mango
    # migrate its windows. On battery with no external monitor, suspend. On AC
    # with no external monitor, leave the session running with DPMS off so
    # Tailscale/SSH stays reachable. On open, re-enable the internal panel and
    # restore the side-by-side layout; Mango moves the windows back based on
    # oldmonname.

    # Mango sets XDG_CURRENT_DESKTOP=mango and imports the session environment
    # into systemd and dbus itself. The upstream module routes ScreenCast and
    # Screenshot to xdg-desktop-portal-wlr; Noctalia's launcher acts as the
    # dmenu-compatible picker.
    xdg.portal.wlr.settings.screencast = {
      chooser_type = "dmenu";
      chooser_cmd = "${pkgs.noctalia}/bin/noctalia dmenu -p 'Share screen'";
      max_fps = 30;
    };

    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    # Noctalia is the shell layer: bar, launcher, notifications, wallpaper,
    # lock screen, screenshots, OSDs and the session menu. It also registers
    # the polkit authentication agent (see modules/features/noctalia/config.toml).
    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      # Mango reaches graphical-session.target before it imports
      # MANGO_INSTANCE_SIGNATURE; mango-session.target is the point where the
      # compositor and its environment are ready.
      systemd.target = "mango-session.target";
      recommendedServices.enable = true;
    };

    # The NixOS module clears the default service PATH. Give Noctalia the
    # system profile so commands, app launches and plugins resolve, plus the
    # setuid wrappers: greeter-sync calls `pkexec` by name and needs
    # /run/wrappers/bin first, or polkit rejects it as "not setuid root".
    # The per-user profile carries Hjem-installed apps (e.g. Zed's `zeditor`);
    # without it the launcher sees their .desktop entries but cannot exec them.
    systemd.user.services.noctalia.path = [
      "/run/wrappers"
      config.system.path
      "/etc/profiles/per-user/${identity.username}"
    ];

    # Mango reaches graphical-session.target before it imports its Wayland
    # environment. If xdg-desktop-portal starts then, it activates
    # xdg-desktop-portal-wlr before WAYLAND_DISPLAY exists; the wlr unit's
    # ConditionEnvironment fails and the portal never retries it, leaving no
    # ScreenCast interface. Start both explicitly once Mango is ready.
    systemd.user.services.xdg-desktop-portal = {
      wantedBy = [ "mango-session.target" ];
      after = [ "mango-session.target" ];
    };

    systemd.user.services.xdg-desktop-portal-wlr = {
      wantedBy = [ "mango-session.target" ];
      after = [ "mango-session.target" ];
    };

    environment.systemPackages = with pkgs; [
      # Lid handling. switchbind in ./config.conf calls this.
      (pkgs.writeShellApplication {
        name = "mango-lid";
        runtimeInputs = [
          config.programs.mango.package
          pkgs.jq
          pkgs.noctalia
          pkgs.systemd
          pkgs.wlr-randr
        ];
        text = ''
          internal="eDP-1"

          lid_state() {
            awk '{print $2}' /proc/acpi/button/lid/LID/state 2>/dev/null || echo open
          }

          # An unreadable AC state is treated as "on AC" so a missing sysfs
          # entry never suspends a machine that may be serving a remote
          # session over Tailscale.
          ac_online() {
            ac_state=""
            for f in /sys/class/power_supply/A*/online; do
              [ -r "$f" ] || continue
              ac_state="$(cat "$f")"
              if [ "$ac_state" = 1 ]; then
                return 0
              fi
            done
            if [ -z "$ac_state" ]; then
              return 0
            fi
            return 1
          }

          # exec_once runs early in session startup; give the IPC socket a
          # moment before treating a failure as final.
          wait_for_mango() {
            i=0
            while [ "$i" -lt 20 ]; do
              if mmsg get all-monitors >/dev/null 2>&1; then
                return 0
              fi
              i=$((i + 1))
              sleep 0.1
            done
            return 1
          }

          # Enabled outputs are the ones with a non-zero width in the layout.
          # Mango's "active" field is not a reliable enabled indicator here.
          external_monitor() {
            mmsg get all-monitors |
              jq -r --arg internal "$internal" '
                [.monitors[]
                  | select(.name != $internal and .width > 0)][0].name // empty
              '
          }

          enable_internal() {
            mmsg dispatch "enable_monitor,$internal" >/dev/null 2>&1 || true
          }

          mode="''${1:-sync}"

          wait_for_mango || exit 0

          case "$mode" in
            close) state=closed ;;
            open) state=open ;;
            sync | auto | "") state="$(lid_state)" ;;
            *)
              echo "usage: mango-lid [close|open|sync]" >&2
              exit 2
              ;;
          esac

          external="$(external_monitor)"

          if [ "$state" = "closed" ]; then
            if [ -n "$external" ]; then
              # Reposition before disabling the internal output: otherwise the
              # external stays at x=1920 and the remaining layout has a gap.
              wlr-randr --output "$external" --pos 0,0
              mmsg dispatch "disable_monitor,$internal" >/dev/null 2>&1 || true
            elif ac_online; then
              # Stay reachable over Tailscale while plugged in; only the panel
              # goes dark. Idle locking still applies.
              noctalia msg dpms-off >/dev/null 2>&1 || true
            else
              systemctl suspend
            fi
          else
            noctalia msg dpms-on >/dev/null 2>&1 || true
            enable_internal
            if [ -n "$external" ]; then
              wlr-randr \
                --output "$internal" --pos 0,0 \
                --output "$external" --pos 1920,0
            else
              wlr-randr --output "$internal" --pos 0,0
            fi
          fi
        '';
      })
    ];

    security.polkit.enablePkexecWrapper = true;

    # The package ships mango-session.target in $out/lib/systemd/user, which
    # systemd does not search. Provide the same target on the systemd user
    # unit path so Mango's `systemctl --user start mango-session.target`
    # works and pulls in graphical-session.target.
    systemd.user.targets.mango-session = {
      description = "mango compositor session";
      bindsTo = [ "graphical-session.target" ];
      wants = [ "graphical-session-pre.target" ];
      after = [ "graphical-session-pre.target" ];
    };

    # Mango imports WAYLAND_DISPLAY, XDG_CURRENT_DESKTOP and the rest into
    # systemd before starting the target, so these services see the session.
    # Noctalia itself is started by its NixOS module's user unit, ordered
    # after mango-session.target (see programs.noctalia above).

    hjem.users.${identity.username}.xdg.config.files = {
      "mango/config.conf".source = dots + "/desktop/mango/config.conf";
      "noctalia/config.toml".source = dots + "/noctalia/config.toml";
      "noctalia/avatar-placeholder.svg".source = dots + "/noctalia/avatar-placeholder.svg";
    };
  };

}
