{
  # Noctalia is the desktop shell: bar, launcher, notifications, wallpaper,
  # lock screen, screenshots, OSDs and the session menu. The compositor sets
  # `programs.noctalia.systemd.target` to its own session target; everything
  # else about the shell lives here.

  config,
  ...
}:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{
  flake.modules.nixos.noctalia = { config, ... }: {
    programs.noctalia = {
      enable = true;
      systemd.enable = true;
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

    hjem.users.${identity.username}.xdg.config.files = {
      "noctalia/config.toml".source = dots + "/noctalia/config.toml";
      "noctalia/idle.toml".source = dots + "/noctalia/idle.toml";
      "noctalia/avatar-placeholder.svg".source = dots + "/noctalia/avatar-placeholder.svg";
    };
  };
}
