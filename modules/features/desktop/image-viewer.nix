{
  # Gwenview is the default image viewer. It is a Qt 6 / KDE app, so it follows
  # the wallpaper palette through Noctalia's kcolorscheme template (see
  # theming.nix) rather than GTK theming. Gwenview's .desktop entry is visible
  # and declares every image type below, so elio and other default-handler
  # users can resolve it. Its inode/directory association is intentionally not
  # taken: Luciole remains the file manager.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.image-viewer = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.kdePackages.gwenview ];

    # Images open in Gwenview from Luciole and other apps that ask for the
    # default handler.
    hjem.users.${identity.username}.xdg.mime-apps.default-applications = {
      "image/avif" = [ "org.kde.gwenview.desktop" ];
      "image/gif" = [ "org.kde.gwenview.desktop" ];
      "image/heif" = [ "org.kde.gwenview.desktop" ];
      "image/jpeg" = [ "org.kde.gwenview.desktop" ];
      "image/jxl" = [ "org.kde.gwenview.desktop" ];
      "image/png" = [ "org.kde.gwenview.desktop" ];
      "image/bmp" = [ "org.kde.gwenview.desktop" ];
      "image/x-eps" = [ "org.kde.gwenview.desktop" ];
      "image/x-icns" = [ "org.kde.gwenview.desktop" ];
      "image/x-ico" = [ "org.kde.gwenview.desktop" ];
      "image/x-portable-bitmap" = [ "org.kde.gwenview.desktop" ];
      "image/x-portable-graymap" = [ "org.kde.gwenview.desktop" ];
      "image/x-portable-pixmap" = [ "org.kde.gwenview.desktop" ];
      "image/x-xbitmap" = [ "org.kde.gwenview.desktop" ];
      "image/x-xpixmap" = [ "org.kde.gwenview.desktop" ];
      "image/tiff" = [ "org.kde.gwenview.desktop" ];
      "image/x-psd" = [ "org.kde.gwenview.desktop" ];
      "image/x-webp" = [ "org.kde.gwenview.desktop" ];
      "image/webp" = [ "org.kde.gwenview.desktop" ];
      "image/x-tga" = [ "org.kde.gwenview.desktop" ];
      "image/x-xcf" = [ "org.kde.gwenview.desktop" ];
      "image/openraster" = [ "org.kde.gwenview.desktop" ];
      "image/svg+xml" = [ "org.kde.gwenview.desktop" ];
      "image/svg+xml-compressed" = [ "org.kde.gwenview.desktop" ];
      "application/x-krita" = [ "org.kde.gwenview.desktop" ];
    };
  };

}
