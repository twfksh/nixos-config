{
  # ly is a small TUI login manager. It lists every installed Wayland session
  # via `services.displayManager.sessionData`, so it picks up Mango from the
  # desktop aspect without any extra configuration.

  ...
}:
{
  flake.modules.nixos.displayManager = { ... }: {
    services.displayManager.ly.enable = true;
  };
}
