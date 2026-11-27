{ self, inputs, ... }: {

  flake.modules.nixos.base = { pkgs, ... }: {
    # Enable flakes.
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Allow unfree packages.
    nixpkgs.config.allowUnfree = true;

    # Dedupe identical files in the store via hardlinks.
    nix.settings.auto-optimise-store = true;

    # Garbage collection: drop system/root profile generations older than two
    # weeks along with the store paths they alone reference. Run it in the
    # small hours rather than whenever the timer happens to fire at login.
    nix.gc = {
      automatic = true;
      dates = "Sun 04:00";
      options = "--delete-older-than 14d";
    };

    # Run unpatched dynamic binaries.
    programs.nix-ld.enable = true;

    time.timeZone = "Asia/Dhaka";
    i18n.defaultLocale = "en_US.UTF-8";

    # The one browser, shared by every desktop session.
    programs.firefox.enable = true;

    programs.firefox.preferences = {
      # Follow the GTK theme (Yaru) rather than libadwaita's own palette.
      "widget.gtk.libadwaita-colors.enabled" = false;
      # Screen sharing goes through xdg-desktop-portal-wlr on Wayland.
      "media.webrtc.capture.allow-pipewire" = true;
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

    environment.systemPackages = with pkgs; [
      htop
      wget
      curl
      aria2
      ripgrep
      fzf
      git
      fd
      gh
      chafa
      fastfetch
    ];
  };

}
