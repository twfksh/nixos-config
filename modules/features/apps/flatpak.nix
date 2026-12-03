{
  # Flatpak runs sandboxed desktop apps. The XDG portals it needs are provided
  # by the Mango session (xdg-desktop-portal-wlr for screen sharing and
  # Luciole with xdg-desktop-portal-gtk as fallback for file choosers), so
  # this module only turns the
  # Flatpak service on.
  #
  # Remotes and apps are managed with the `flatpak` CLI: they live in
  # /var/lib/flatpak, outside the Nix store and outside system generations.

  ...
}:
{
  flake.modules.nixos.flatpak = {
    services.flatpak.enable = true;
  };
}
