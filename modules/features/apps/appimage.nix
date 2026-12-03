{
  # AppImages assume an FHS host (/usr/lib, /usr/share). On NixOS they need
  # appimage-run's sandbox to find libraries like glib and GTK. binfmt_misc
  # routes every executed AppImage through it, including the desktop entries
  # AppManager writes at runtime into ~/.local/share/applications.
  ...
}:
{
  flake.modules.nixos.appimage = {
    programs.appimage = {
      enable = true;
      binfmt = true;
    };
  };
}
