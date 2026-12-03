{ ... }: {

  flake.modules.nixos.nix = { ... }: {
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

    # CLI for the tack pins in .tack/. Pins are resolved at eval time; this
    # installs the tool used to update them (`tack update`, `tack look`).
    programs.tack.enable = true;
  };

}
