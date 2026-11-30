{ self, inputs, ... }: {

  flake.modules.nixos.systemConfiguration = { pkgs, lib, ... }: {
    imports = [
      self.modules.nixos."hardware-laptop-x1c7"
      self.modules.nixos.base
      self.modules.nixos.impure
      self.modules.nixos.kernel-hardening
      self.modules.nixos.devel
      self.modules.nixos.networking
      self.modules.nixos.ssh
      self.modules.nixos.docker
      self.modules.nixos.input
      self.modules.nixos.desktop
      self.modules.nixos.idle
      self.modules.nixos.displayManager
      self.modules.nixos.terminal
      self.modules.nixos.thunar
      self.modules.nixos.imageViewer
      self.modules.nixos.pdfReader
      self.modules.nixos.theming
      self.modules.nixos.fonts
      self.modules.nixos.audio
      self.modules.nixos.printing
      self.modules.nixos.users
      self.modules.nixos.shell
      self.modules.nixos.appManager
      self.modules.nixos.appimage
      self.modules.nixos.flatpak
      self.modules.nixos.tmux
      self.modules.nixos.zed
      self.modules.nixos.vcs
      self.modules.nixos.nvim
      self.modules.nixos.fastfetch
    ];

    # Use the systemd-boot EFI boot loader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # Keep the boot menu short so the EFI partition doesn't fill up with old
    # kernels and initrds. The store paths themselves are cleaned by nix.gc.
    boot.loader.systemd-boot.configurationLimit = 10;

    # Don't sit in the boot menu countdown; one second is still enough to pick
    # an older generation if needed.
    boot.loader.timeout = 1;

    # Use latest kernel.
    boot.kernelPackages = pkgs.linuxPackages_latest;

    # The default of 60 swaps out pages too eagerly on this 8 GiB machine.
    # zram remains a cheap overflow and the disk partition the last resort.
    boot.kernel.sysctl."vm.swappiness" = 20;

    # Kill runaway processes before memory pressure pushes the desktop into
    # swap, keeping the UI responsive.
    services.earlyoom.enable = true;

    # Compressed RAM swap. Prefer zram over the disk swap partition, which
    # stays available as a fallback for high memory pressure.
    zramSwap = {
      enable = true;
      memoryPercent = 50;
      priority = 100;
    };

    # A weekly fstrim can land at login and compete for I/O with the session.
    services.fstrim.interval = "monthly";

    # Initial NixOS version this machine was installed with. Do not bump
    # this to track nixpkgs upgrades.
    system.stateVersion = "26.11";
  };

}
