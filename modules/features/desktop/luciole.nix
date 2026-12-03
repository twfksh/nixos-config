{
  # Luciole is the GUI file manager and the session's file chooser. It is a
  # native Wayland app from the Noctalia family, installed per-user through
  # its own hjem module. Noctalia's built-in Luciole template owns its
  # palette; GVfs (already enabled by the workstation aspect) supplies Trash and network
  # folders.

  config,
  inputs,
  ...
}:
let
  identity = config.identity;
in
{
  flake.modules.nixos.luciole = { pkgs, ... }: {
    hjem.extraModules = [ inputs.luciole.hjemModules.default ];

    hjem.users.${identity.username} = {
      programs.luciole.enable = true;

      # Folders open in Luciole; launchers find its desktop entry from the
      # user profile.
      xdg.mime-apps.default-applications = {
        "inode/directory" = [ "dev.noctalia.luciole.desktop" ];
      };
    };

    # Register Luciole's portal backend and prefer it for Open/Save dialogs.
    # Mango's own portal config keeps everything else (screen sharing,
    # secrets, GTK fallback) intact.
    xdg.portal.extraPortals = [
      inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
    xdg.portal.config.mango."org.freedesktop.impl.portal.FileChooser" = [
      "luciole"
      "gtk"
    ];
  };

}
