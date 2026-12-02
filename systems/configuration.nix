{ aspects, ... }: {

  flake.modules.nixos.systemConfiguration = { pkgs, lib, ... }: {
    imports = with aspects; [
      bundle-base
      bundle-tui
      bundle-gui
    ];

    # Use the systemd-boot EFI boot loader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # Keep the boot menu short so the EFI partition doesn't fill up with old
    # kernels and initrds. Mirrors the 3-generation retention in nix.gc; the
    # store paths themselves are cleaned by nix.gc.
    boot.loader.systemd-boot.configurationLimit = 3;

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
