{
  # Noctalia is the Wayland shell: bar, dock, launcher, control center,
  # notifications, wallpaper, lock screen, clipboard history and OSDs. It
  # replaces what waybar + fuzzel + mako + swaylock would otherwise provide.
  #
  # The NixOS half installs it system-wide and turns on the services its
  # widgets need. The Home Manager half provides `config.toml` and the user
  # service. Settings changed through the GUI are written to
  # ~/.local/state/noctalia/settings.toml and take priority over the values
  # below, which are only defaults.

  self,
  inputs,
  ...
}:

{
  flake.modules.nixos.noctalia = { ... }: {
    home-manager.sharedModules = [ self.modules.homeManager.noctalia ];

    programs.noctalia = {
      enable = true;

      # NetworkManager, Bluetooth, UPower and power-profiles-daemon, used by
      # the network, bluetooth, battery and power-mode widgets.
      recommendedServices.enable = true;
    };
  };

  flake.modules.homeManager.noctalia = { ... }: {
    programs.noctalia = {
      enable = true;

      # Start with the session. Noctalia launches applications through
      # systemd, so they are not killed when the shell restarts.
      systemd.enable = true;

      settings = {
        theme.mode = "dark";
        shell.settings_show_advanced = true;
      };
    };
  };
}
