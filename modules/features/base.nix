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

    # Garbage collection: keep only the three most recent system/root profile
    # generations along with the store paths they alone reference. Run it in the
    # small hours rather than whenever the timer happens to fire at login.
    nix.gc = {
      automatic = true;
      dates = "Sun 04:00";
      # Keep the last three generations (current plus two for rollback). The
      # old --delete-older-than 14d policy kept roughly two weeks of daily
      # rebuilds (29 generations) in the store.
      options = "--delete-generations +3";
    };

    # Weekly hardlink dedupe of identical files across store paths.
    nix.optimise.automatic = true;

    # Run unpatched dynamic binaries.
    programs.nix-ld.enable = true;

    time.timeZone = "Asia/Dhaka";
    i18n.defaultLocale = "en_US.UTF-8";

    # CLI for the tack pins in .tack/. Pins are resolved at eval time; this
    # installs the tool used to update them (`tack update`, `tack look`).
    programs.tack.enable = true;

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

      # Archives
      unzip
      zip
      p7zip
      unar
      cpio

      # CLI utilities
      file
      tree
      jq
      yq-go
      diffutils
      patch
      lsof
      ltrace
      ncdu
      btop
      bat
      eza

      # Hardware and system inspection
      pciutils
      usbutils
      dmidecode
      lm_sensors
      smartmontools
      ethtool
      iw

      # Network diagnostics
      dnsutils
      nmap
      mtr
      tcpdump
      socat
      netcat-openbsd

      # Crypto and secrets
      gnupg
      openssl
      age
    ];
  };

}
