{
  # COSMIC's own login manager. It is greetd-based and lists every installed
  # Wayland session via `services.displayManager.sessionPackages`, so it also
  # works if another session is added later.

  ...
}: {
  flake.modules.nixos.displayManager = { ... }: {
    services.displayManager.cosmic-greeter.enable = true;
  };
}
