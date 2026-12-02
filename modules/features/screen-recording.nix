{
  # Screen recording in the Mango session. Noctalia's official
  # `noctalia/screen_recorder` plugin is only the bar widget, Control Center
  # tile and IPC front-end; the capture is gpu-screen-recorder. The nixpkgs
  # module installs it together with the setcap'd `gsr-kms-server` wrapper,
  # which KMS capture (`focused`, `region`) needs to read the framebuffer
  # without running the recorder as root. `slurp` is the region picker.
  #
  # Noctalia runs as a systemd user service whose PATH includes the system
  # profile and /run/wrappers, so it finds both without extra wiring (see
  # modules/features/desktop/mango/mango.nix).
  #
  # The plugin itself is enabled in modules/features/noctalia/config.toml.

  flake.modules.nixos.screenRecording = { pkgs, ... }: {
    programs.gpu-screen-recorder.enable = true;

    environment.systemPackages = [ pkgs.slurp ];
  };

}
