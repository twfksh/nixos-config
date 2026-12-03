{
  # Swayimg is the default image viewer. It is a native Wayland app, so it
  # does not inherit the GTK theme or Noctalia's palette.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.image-viewer = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.swayimg ];

    # Images open in Swayimg from Luciole and other apps that ask for the
    # default handler.
    hjem.users.${identity.username}.xdg.mime-apps.default-applications = {
      "image/jpeg" = [ "swayimg.desktop" ];
      "image/png" = [ "swayimg.desktop" ];
      "image/gif" = [ "swayimg.desktop" ];
      "image/webp" = [ "swayimg.desktop" ];
      "image/bmp" = [ "swayimg.desktop" ];
      "image/tiff" = [ "swayimg.desktop" ];
    };
  };

}
