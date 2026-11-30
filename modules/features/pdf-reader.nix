{
  # Atril is the default PDF reader. Like Thunar and Ristretto it is GTK3, so
  # it follows the adw-gtk3 theme Noctalia recolors and the Papirus icons.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.pdfReader = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.atril ];

    hjem.users.${identity.username}.xdg.mime-apps.default-applications = {
      "application/pdf" = [ "atril.desktop" ];
    };
  };

}
