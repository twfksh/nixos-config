{ ... }: {

  flake.modules.nixos.workstation = { ... }: {
    # The one browser, shared by every desktop session.
    programs.firefox.enable = true;

    programs.firefox.preferences = {
      # Follow the GTK theme (adw-gtk3, recolored by Noctalia) rather than
      # libadwaita's own palette.
      "widget.gtk.libadwaita-colors.enabled" = false;
      # Screen sharing goes through xdg-desktop-portal-wlr on Wayland.
      "media.webrtc.capture.allow-pipewire" = true;
      # A bare Alt press belongs to the compositor (jump, tags, floating
      # move/resize), not to Firefox's menu bar.
      "ui.key.menuAccessKeyFocuses" = false;
    };

    # Desktop daemons that used to be pulled in by the COSMIC module. They are
    # useful under any session, so they live here rather than in a desktop
    # aspect.
    hardware.bluetooth.enable = true;
    services.upower.enable = true;
    services.gvfs.enable = true;
    services.geoclue2.enable = true;
    services.avahi.enable = true;
    services.gnome.gnome-keyring.enable = true;
  };

}
