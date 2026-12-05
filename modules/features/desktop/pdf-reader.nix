{
  # Okular is the default document viewer. It is a Qt 6 / KDE app, so it follows
  # the wallpaper palette through Noctalia's kcolorscheme template (see
  # theming.nix).
  #
  # Okular's per-format entries (okularApplication_pdf.desktop and friends) are
  # NoDisplay=true, which elio ignores when deciding whether an app can open a
  # file. The visible org.kde.okular.desktop entry runs the same `okular %U`;
  # gio and elio both honour it as the default handler for these types.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.pdf-reader = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.kdePackages.okular ];

    hjem.users.${identity.username}.xdg.mime-apps.default-applications = {
      "application/pdf" = [ "org.kde.okular.desktop" ];
      "application/x-pdf" = [ "org.kde.okular.desktop" ];
      "application/epub+zip" = [ "org.kde.okular.desktop" ];
      "application/x-cbz" = [ "org.kde.okular.desktop" ];
      "application/x-cbr" = [ "org.kde.okular.desktop" ];
      "application/x-cbt" = [ "org.kde.okular.desktop" ];
      "application/x-cb7" = [ "org.kde.okular.desktop" ];
      "application/oxps" = [ "org.kde.okular.desktop" ];
      "application/vnd.ms-xpsdocument" = [ "org.kde.okular.desktop" ];
    };
  };

}
