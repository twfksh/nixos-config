{ ... }: {

  flake.modules.nixos.cli-tools = { pkgs, ... }: {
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
