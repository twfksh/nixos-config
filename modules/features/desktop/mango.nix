{
  # The MangoWM session. The compositor, its session entry and the portal /
  # XWayland / graphical-desktop plumbing come from the upstream 0.19.3 flake
  # module; this aspect adds the session services and links the plain config
  # from apps/mango.

  config,
  inputs,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.desktop-mango = { pkgs, ... }: {
    imports = [ inputs.mangowm.nixosModules.mango ];

    programs.mango.enable = true;

    # Mango sets XDG_CURRENT_DESKTOP=mango and imports the session environment
    # into systemd and dbus itself. The upstream module routes ScreenCast and
    # Screenshot to xdg-desktop-portal-wlr; give wlr the Vicinae picker.
    xdg.portal.wlr.settings.screencast = {
      chooser_type = "dmenu";
      chooser_cmd = "${pkgs.vicinae}/bin/vicinae dmenu --no-quick-look";
      max_fps = 30;
    };

    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    environment.systemPackages = with pkgs; [
      # Launcher and the screen-share picker.
      vicinae

      # Session components (also used by the systemd units below).
      swaybg
      swaynotificationcenter
      polkit_gnome

      # Screenshots.
      grim
      slurp
      wl-clipboard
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
    systemd.user.services.vicinae = {
      description = "Vicinae server daemon";
      documentation = [ "https://docs.vicinae.com" ];
      after = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      wantedBy = [ "graphical-session.target" ];
      environment.USE_LAYER_SHELL = "1";
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.vicinae}/bin/vicinae server";
        Restart = "always";
        RestartSec = 5;
        KillMode = "process";
      };
    };

    systemd.user.services.swaync = {
      description = "SwayNC notification daemon";
      after = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      wantedBy = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.swaynotificationcenter}/bin/swaync";
        Restart = "on-failure";
      };
    };

    systemd.user.services.polkit-gnome = {
      description = "PolicyKit authentication agent";
      after = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      wantedBy = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
      };
    };

    systemd.user.services.swaybg = {
      description = "Desktop wallpaper";
      after = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      wantedBy = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.swaybg}/bin/swaybg -m fill -i %h/Pictures/wallhaven-3q6m6y_3840x2160.png || exec ${pkgs.swaybg}/bin/swaybg -c \"#201b14\"'";
        Restart = "on-failure";
      };
    };

    hjem.users.${identity.username}.xdg.config.files = {
      "mango/config.conf".source = ../../../apps/mango/config.conf;
      "swaync/config.json".source = ../../../apps/swaync/config.json;
      "swaync/style.css".source = ../../../apps/swaync/style.css;
    };
  };

}
