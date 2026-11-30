{
  # Idle management for the Mango session. swayidle itself is
  # compositor-agnostic (it uses ext-idle-notify), but the actions it runs are
  # Noctalia messages: Mango has no swaymsg, and Noctalia owns the lock screen
  # and DPMS. Noctalia's caffeine toggle takes a logind idle inhibitor, which
  # swayidle obeys by disabling its timeouts, so it pauses all of this.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.idle = { pkgs, ... }: {
    # Hjem links this to ~/.config/swayidle/config, the first path swayidle
    # checks. Noctalia already locks before suspend, so the before-sleep lock
    # here is deliberately redundant but harmless; after-resume turns the
    # display back on after a suspend that did not come through a timeout.
    hjem.users.${identity.username}.xdg.config.files."swayidle/config".text = ''
      timeout 300 '${pkgs.noctalia}/bin/noctalia msg session lock'
      timeout 720 '${pkgs.noctalia}/bin/noctalia msg dpms-off' resume '${pkgs.noctalia}/bin/noctalia msg dpms-on'
      timeout 1800 'systemctl suspend'
      before-sleep '${pkgs.noctalia}/bin/noctalia msg session lock'
      after-resume '${pkgs.noctalia}/bin/noctalia msg dpms-on'
      lock '${pkgs.noctalia}/bin/noctalia msg session lock'
    '';

    # Mango imports WAYLAND_DISPLAY into systemd before starting
    # mango-session.target; graphical-session.target is reached earlier and
    # would start swayidle before it can connect to the compositor.
    systemd.user.services.swayidle = {
      description = "swayidle idle manager";
      after = [ "mango-session.target" ];
      partOf = [ "mango-session.target" ];
      wantedBy = [ "mango-session.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.swayidle}/bin/swayidle -w";
        Restart = "on-failure";
      };
    };
  };

}
