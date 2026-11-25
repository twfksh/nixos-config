{
  # Flatpak runs sandboxed desktop apps. The XDG portals needed for desktop
  # integration are already enabled by COSMIC (see xdg.portal in its NixOS
  # module), so the NixOS module only needs to be turned on.
  #
  # Remotes and apps are managed with the `flatpak` CLI: they live in
  # /var/lib/flatpak, outside the Nix store and outside system generations.

  ...
}: {
  flake.modules.nixos.flatpak = {
    services.flatpak.enable = true;
  };
}
