{
  # Zathura is the default document viewer. Noctalia's zathura community
  # template writes a palette-derived `noctaliarc` next to the real config;
  # zathurarc includes it so the viewer follows the wallpaper colors.

  config,
  ...
}:
let
  identity = config.identity;
  dots = config.dotsDir;
in
{

  flake.modules.nixos.pdf-reader = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.zathura_mupdf ];

    hjem.users.${identity.username} = {
      xdg.config.files."zathura/zathurarc".source = dots + "/zathura/zathurarc";

      xdg.mime-apps.default-applications = {
        "application/pdf" = [ "zathura.desktop" ];
        "application/x-pdf" = [ "zathura.desktop" ];
        "application/epub+zip" = [ "zathura.desktop" ];
        "application/x-cbz" = [ "zathura.desktop" ];
        "application/oxps" = [ "zathura.desktop" ];
        "application/vnd.ms-xpsdocument" = [ "zathura.desktop" ];
      };
    };
  };

}
