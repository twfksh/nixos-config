{
  # Input devices and the keyboard layout. These are not owned by a particular
  # desktop session: the drawing tablet and touchpad must work under every
  # session that is installed.

  self,
  inputs,
  ...
}:

{
  flake.modules.nixos.input = { ... }: {
    # Configure keymap. NixOS exports this to Wayland sessions through
    # XKB_DEFAULT_LAYOUT as well as writing the X11 configuration.
    services.xserver.xkb = {
      layout = "us";
      variant = "";
    };

    # Enable touchpad support.
    services.libinput.enable = true;

    # Enable OpenTabletDriver for drawing tablets. This installs the package,
    # its udev rules, and runs the daemon as a user service. It also blacklists
    # the conflicting `wacom` and `hid-uclogic` kernel modules.
    hardware.opentabletdriver.enable = true;

    # OTD needs the uinput kernel module to create its virtual pen/mouse device.
    hardware.uinput.enable = true;
  };
}
