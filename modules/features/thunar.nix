{
  # Thunar is the default file manager. Its GTK theme comes from theming.nix
  # and Noctalia's gtk3/gtk4 templates, plus the shell's Thunar CSS template.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.thunar = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.thunar ];

    programs.dconf.profiles.user.databases = [
      {
        settings = {
          "org/xfce/thunar" = {
            show-hidden = true;
          };
        };
      }
    ];

    # Folders open in Thunar; launchers find its desktop entry from the
    # system profile.
    hjem.users.${identity.username}.xdg.mime-apps.default-applications = {
      "inode/directory" = [ "thunar.desktop" ];
    };
  };

}
