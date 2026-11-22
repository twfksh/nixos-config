{ self, inputs, ... }: {

  flake.modules.nixos.systemConfiguration = { pkgs, lib, ... }: {
    imports = [
      self.modules.nixos.systemHardware
      self.modules.nixos.base
      self.modules.nixos.devel
      self.modules.nixos.networking
      self.modules.nixos.ssh
      self.modules.nixos.docker
      self.modules.nixos.input
      self.modules.nixos.desktop
      self.modules.nixos.displayManager
      self.modules.nixos.terminal
      self.modules.nixos.theming
      self.modules.nixos.fonts
      self.modules.nixos.audio
      self.modules.nixos.printing
      self.modules.nixos.users
      self.modules.nixos.shell
      self.modules.nixos.appManager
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

    # Use latest kernel.
    boot.kernelPackages = pkgs.linuxPackages_latest;

    # Compressed RAM swap. Prefer zram over the disk swap partition, which
    # stays available as a fallback for high memory pressure.
    zramSwap = {
      enable = true;
      memoryPercent = 50;
      priority = 100;
    };

    # Initial NixOS version this machine was installed with. Do not bump
    # this to track nixpkgs upgrades.
    system.stateVersion = "26.05";
  };

}
