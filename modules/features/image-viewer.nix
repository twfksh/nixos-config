{
  # Ristretto is the default image viewer. It is GTK3, so it inherits the
  # adw-gtk3 theme that Noctalia recolors and the Papirus icon theme.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.imageViewer = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.ristretto ];

    # Images open in Ristretto from Thunar and other apps that ask for the
    # default handler.
    hjem.users.${identity.username}.xdg.mime-apps.default-applications = {
      "image/jpeg" = [ "org.xfce.ristretto.desktop" ];
      "image/png" = [ "org.xfce.ristretto.desktop" ];
      "image/gif" = [ "org.xfce.ristretto.desktop" ];
      "image/webp" = [ "org.xfce.ristretto.desktop" ];
      "image/bmp" = [ "org.xfce.ristretto.desktop" ];
      "image/tiff" = [ "org.xfce.ristretto.desktop" ];
    };
  };

}
