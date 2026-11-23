{
  # GDM lists every installed Wayland session. It lives here rather than in
  # `desktop/gnome.nix` so it survives removing the GNOME session.

  self,
  inputs,
  config,
  ...
}:

let
  inherit (config.my.desktop) displayManager;
in
{
  flake.modules.nixos.displayManager = { lib, ... }: {
    services.displayManager.gdm.enable = lib.mkIf (displayManager == "gdm") true;
  };
}
