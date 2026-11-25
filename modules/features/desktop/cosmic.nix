{
  # The COSMIC session. It is installed only while "cosmic" is listed in
  # `my.desktop.sessions`; the Home Manager half carries the declarative
  # COSMIC theme defaults.

  self,
  ...
}:

{
  flake.modules.nixos.desktop-cosmic = { pkgs, ... }: {
    services.desktopManager.cosmic.enable = true;

    # A Yaru-dark-inspired COSMIC theme. The NixOS COSMIC module links
    # `share/cosmic-themes` into the system path, so Settings can import it.
    environment.systemPackages = [
      (pkgs.writeTextDir "share/cosmic-themes/yaru-dark/cosmic-settings.ron" (
        builtins.readFile ../../../apps/cosmic/yaru-dark/cosmic-settings.ron
      ))
    ];

    # Without this Firefox ignores the COSMIC palette and uses libadwaita's
    # own colors instead.
    programs.firefox.preferences = {
      "widget.gtk.libadwaita-colors.enabled" = false;
    };

    home-manager.sharedModules = [ self.modules.homeManager.desktopCosmic ];
  };

  flake.modules.homeManager.desktopCosmic = { ... }: {
    # COSMIC settings are per-key RON files under ~/.config/cosmic. Dark mode
    # is applied here; the palette itself is imported once from Settings
    # (see README).
    xdg.configFile."cosmic/com.system76.CosmicTheme.Mode/v1/is_dark".text = "true\n";
  };
}
