{
  # AppManager installs and manages AppImages. It is a per-user desktop app: its
  # library lives in ~/Applications and its desktop entries in ~/.local/share,
  # so it belongs in Home Manager rather than environment.systemPackages.

  inputs,
  self,
  ...
}:

{
  flake.modules.nixos.appManager = {
    home-manager.sharedModules = [ self.modules.homeManager.appManager ];
  };

  flake.modules.homeManager.appManager = { pkgs, ... }: {
    home.packages = [
      inputs.app-manager.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    # Double-clicking an AppImage or an appimg:// install link opens AppManager.
    # The app's .desktop file declares these MIME types; these options make it
    # the default. Home Manager owns ~/.config/mimeapps.list, so change the
    # defaults here rather than through a GUI settings panel.
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "application/vnd.appimage" = [ "com.github.AppManager.desktop" ];
        "application/x-iso9660-appimage" = [ "com.github.AppManager.desktop" ];
        "x-scheme-handler/appimg" = [ "com.github.AppManager.desktop" ];
      };
    };
  };
}
