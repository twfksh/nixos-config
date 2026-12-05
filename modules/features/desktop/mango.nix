{
  # The MangoWM session. The compositor, its session entry and the portal /
  # XWayland / graphical-desktop plumbing come from the upstream 0.19.3 flake
  # module; this aspect adds the session services and points Noctalia at the
  # Mango session target. The plain compositor config lives in
  # dots/mango/config.conf.

  config,
  inputs,
  ...
}:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{

  flake.modules.nixos.mango =
    { pkgs, config, ... }:
    let
      # GNOME-style output policy. switchbind in dots/mango/config.conf calls
      # `mango-outputs lid closed|open` with the compositor's switch state; the
      # user service below runs `mango-outputs watch`.
      mangoOutputs = pkgs.writeShellApplication {
        name = "mango-outputs";
        runtimeInputs = [
          config.programs.mango.package
          pkgs.coreutils
          pkgs.jq
          pkgs.noctalia
          pkgs.systemd
          pkgs.wlr-randr
        ];
        text = ''
          state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/mango"
          outputs_conf="$state_dir/outputs.conf"
          sig_file="''${XDG_RUNTIME_DIR:-/tmp}/mango-outputs.signature"
          SYNC_LID="open"
          SYNC_HAS_EXT=0

          # The kernel file is `state:      closed`, so drop the label and keep
          # the value. The switchbind path passes the state explicitly and does
          # not depend on this; sync and watch need the fallback.
          lid_closed() {
            local f _ state
            for f in /proc/acpi/button/lid/LID*/state; do
              [ -r "$f" ] || continue
              read -r _ state < "$f"
              [ "$state" = "closed" ] && return 0
            done
            return 1
          }

          # An unreadable AC state is treated as "on AC" so a missing sysfs
          # entry never suspends a machine that may be serving a remote
          # session over Tailscale.
          ac_online() {
            local ac_state="" f
            for f in /sys/class/power_supply/A*/online; do
              [ -r "$f" ] || continue
              read -r ac_state < "$f"
              [ "$ac_state" = "1" ] && return 0
            done
            [ -z "$ac_state" ]
          }

          # exec_once and the service run early in session startup; give the
          # IPC socket a moment before treating a failure as final.
          wait_for_mango() {
            local i=0
            while [ "$i" -lt 20 ]; do
              if mmsg get all-monitors >/dev/null 2>&1; then
                return 0
              fi
              i=$((i + 1))
              sleep 0.1
            done
            return 1
          }

          # One TSV line per connected output: name, scale, transform index,
          # and logical width (mode width / scale, swapped for rotation). A
          # disabled output has a null transform and no current mode, so fall
          # back to the preferred mode and treat a missing transform as normal;
          # otherwise the internal panel would vanish from the list exactly
          # when it is disabled and could never be re-enabled.
          list_outputs() {
            { wlr-randr --json 2>/dev/null || true; } |
              jq -r '
                sort_by(.name)[]
                | ( ([.modes[]? | select(.current)][0]
                     // [.modes[]? | select(.preferred)][0]
                     // [.modes[]?][0]
                     // {width: 0, height: 0}) ) as $m
                | ( {"normal": 0, "90": 1, "180": 2, "270": 3,
                     "flipped": 4, "flipped-90": 5, "flipped-180": 6,
                     "flipped-270": 7}[.transform // "normal"] // 0 ) as $rr
                | ( (if ((.transform // "") | test("^(90|270|flipped-90|flipped-270)$"))
                     then $m.height else $m.width end)
                    / (.scale // 1) | round ) as $lw
                | [.name, (.scale // 1), $rr, $lw]
                | @tsv
              '
          }

          write_outputs() {
            local lid="$1" has_ext="$2" desired
            local internal_name="" internal_scale=1 internal_rr=0 internal_lw=0
            local -a ext_names=() ext_scale=() ext_rr=() ext_lw=()
            local name scale rr lw i x primary p

            while IFS=$'\t' read -r name scale rr lw; do
              [ -n "$name" ] || continue
              case "$name" in
                eDP-* | LVDS-* | DSI-*)
                  if [ -z "$internal_name" ]; then
                    internal_name="$name"
                    internal_scale="$scale"
                    internal_rr="$rr"
                    internal_lw="$lw"
                  fi
                  ;;
                *)
                  ext_names+=("$name")
                  ext_scale+=("$scale")
                  ext_rr+=("$rr")
                  ext_lw+=("$lw")
                  ;;
              esac
            done <<< "$3"

            if [ "$lid" = "closed" ] && [ "$has_ext" = 1 ]; then
              primary="''${ext_names[0]}"
            elif [ -n "$internal_name" ]; then
              primary="$internal_name"
            else
              primary="''${ext_names[0]-}"
            fi

            desired="# Generated by mango-outputs from the lid state and connected outputs."
            desired+=$'\n'"# Rewritten on lid and monitor changes; do not edit."

            if [ "$lid" = "closed" ] && [ "$has_ext" = 1 ]; then
              if [ -n "$internal_name" ]; then
                desired+=$'\n'"monitor_rule=name:^''${internal_name}$,disable:1"
              fi
              x=0
              for i in "''${!ext_names[@]}"; do
                p=""
                [ "''${ext_names[$i]}" = "$primary" ] && p=",primary:1"
                desired+=$'\n'"monitor_rule=name:^''${ext_names[$i]}$,x:$x,y:0,scale:''${ext_scale[$i]},rr:''${ext_rr[$i]}$p"
                x=$((x + ext_lw[i]))
              done
            else
              if [ -n "$internal_name" ]; then
                p=""
                [ "$primary" = "$internal_name" ] && p=",primary:1"
                desired+=$'\n'"monitor_rule=name:^''${internal_name}$,x:0,y:0,scale:$internal_scale,rr:$internal_rr$p"
                x=$internal_lw
              else
                x=0
              fi
              for i in "''${!ext_names[@]}"; do
                p=""
                [ "''${ext_names[$i]}" = "$primary" ] && p=",primary:1"
                desired+=$'\n'"monitor_rule=name:^''${ext_names[$i]}$,x:$x,y:0,scale:''${ext_scale[$i]},rr:''${ext_rr[$i]}$p"
                x=$((x + ext_lw[i]))
              done
            fi

            if [ "$desired" != "$(cat "$outputs_conf" 2>/dev/null || true)" ]; then
              mkdir -p "$state_dir"
              printf '%s\n' "$desired" > "$outputs_conf.tmp"
              mv "$outputs_conf.tmp" "$outputs_conf"
            fi
          }

          sync_outputs() {
            local forced_lid="''${1:-}" outs sig lid has_ext

            wait_for_mango || exit 0

            outs="$(list_outputs)"
            if [ -n "$forced_lid" ]; then
              lid="$forced_lid"
            elif lid_closed; then
              lid=closed
            else
              lid=open
            fi
            has_ext=0
            while IFS=$'\t' read -r name _; do
              case "$name" in
                "" | eDP-* | LVDS-* | DSI-*) ;;
                *) has_ext=1 ;;
              esac
            done <<< "$outs"
            SYNC_LID="$lid"
            SYNC_HAS_EXT="$has_ext"

            sig="$(printf 'lid=%s\next=%s\n%s\n' "$lid" "$has_ext" "$outs" | sha256sum | cut -d' ' -f1)"
            if [ -f "$outputs_conf" ] && [ "$sig" = "$(cat "$sig_file" 2>/dev/null || true)" ]; then
              return 0
            fi

            write_outputs "$lid" "$has_ext" "$outs"
            printf '%s\n' "$sig" > "$sig_file"

            if [ "$lid" = "closed" ] && [ "$has_ext" = 0 ]; then
              # Screen off but keep the session awake on AC; the lid handler
              # suspends on battery.
              noctalia msg dpms-off >/dev/null 2>&1 || true
            else
              noctalia msg dpms-on >/dev/null 2>&1 || true
            fi
          }

          case "''${1:-sync}" in
            sync)
              sync_outputs
              ;;
            lid)
              # The switchbind passes the compositor's switch state; fall back
              # to the kernel lid file when it is run without an argument.
              case "''${2:-}" in
                closed | open) sync_outputs "$2" ;;
                "") sync_outputs ;;
                *)
                  echo "usage: mango-outputs [sync|lid [closed|open]|watch]" >&2
                  exit 2
                  ;;
              esac
              if [ "$SYNC_LID" = "closed" ] && [ "$SYNC_HAS_EXT" = 0 ] && ! ac_online; then
                systemctl suspend || true
              fi
              ;;
            watch)
              sync_outputs
              # The first boot writes outputs.conf before Mango parses the
              # config, so the rules it contains were not loaded yet. Reload
              # once now that the caller (mango-session.target) is up.
              mmsg dispatch reload_config >/dev/null 2>&1 || true
              mmsg watch all-monitors | while IFS= read -r _; do
                sync_outputs
              done
              ;;
            *)
              echo "usage: mango-outputs [sync|lid [closed|open]|watch]" >&2
              exit 2
              ;;
          esac
        '';
      };
    in
    {
      imports = [ inputs.mangowm.nixosModules.mango ];

      programs.mango.enable = true;

      hjem.users.${identity.username}.xdg.config.files."mango".source =
        dots + "/mango";

      # Mango handles the lid itself (switchbind in dots/mango/config.conf).
      # logind must not suspend on lid close, or it would race the compositor
      # before Mango can disable the internal panel. mango-outputs turns the
      # panel off and stays awake on AC (so the machine remains reachable over
      # Tailscale), and calls `systemctl suspend` on battery.
      # NixOS reloads logind, so this does not disturb the running session.
      services.logind.settings.Login = {
        HandleLidSwitch = "ignore";
        HandleLidSwitchExternalPower = "ignore";
        HandleLidSwitchDocked = "ignore";
      };

      # GNOME-style output policy. mango-outputs writes monitor_rule snippets to
      # ~/.local/state/mango/outputs.conf for the current lid and output state;
      # Mango sources that file and re-applies it on every config reload, so a
      # Noctalia theme change or a rebuild cannot re-enable the internal panel
      # while the lid is closed. With the lid closed and an external connected
      # the internal is disabled and the external takes the origin; on open the
      # internal returns to 0,0 and the externals move to its right. The service
      # below watches `mmsg watch all-monitors` for hotplug; switchbind in the
      # Mango config passes the compositor's lid switch state to `mango-outputs
      # lid` immediately.
      #
      # On battery with no external monitor it suspends. On AC with no external
      # it leaves the session running with DPMS off so Tailscale/SSH stays
      # reachable.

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

      # Mango reaches graphical-session.target before it imports
      # MANGO_INSTANCE_SIGNATURE; mango-session.target is the point where the
      # compositor and its environment are ready. Noctalia's own settings live
      # in the noctalia aspect; this is the only session-specific override.
      programs.noctalia.systemd.target = "mango-session.target";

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

      environment.systemPackages = [ mangoOutputs ];

      systemd.user.services.mango-outputs = {
        description = "Apply the Mango output layout for the current lid state";
        after = [ "mango-session.target" ];
        partOf = [ "mango-session.target" ];
        wantedBy = [ "mango-session.target" ];
        serviceConfig = {
          ExecStart = "${mangoOutputs}/bin/mango-outputs watch";
          Restart = "always";
          RestartSec = 2;
        };
      };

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
      # Noctalia itself is started by the noctalia aspect's user unit, ordered
      # after mango-session.target.
    };

}
