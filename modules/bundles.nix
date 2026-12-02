{
  # Groups of aspects. A system imports bundles rather than listing every
  # feature itself; adding a feature means adding its aspect to one bundle.
  aspects,
  ...
}:
{
  flake.modules.nixos = {
    bundle-base.imports = with aspects; [
      base
      impure
      kernel-hardening
      networking
      ssh
      docker
      users
      theming
      fonts
      audio
      printing
    ];

    bundle-tui.imports = with aspects; [
      devel
      shell
      terminal
      tmux
      nvim
      yazi
      zed
      vcs
      fastfetch
      appManager
      appimage
      flatpak
    ];

    bundle-gui.imports = with aspects; [
      desktop
      idle
      displayManager
      input
      luciole
      imageViewer
      pdfReader
      screenRecording
      fooyin
      mpv
    ];
  };
}
