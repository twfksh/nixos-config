{
  # Zathura is the default document viewer. Noctalia's zathura community
  # template writes a palette-derived `noctaliarc` next to the real config;
  # zathurarc includes it so the viewer follows the wallpaper colors.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.pdfReader = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.zathura_mupdf ];

    hjem.users.${identity.username} = {
      xdg.config.files."zathura/zathurarc".text = ''
        include noctaliarc
      '';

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
