# Inputs, overlays, unfree packages

## Inputs
- Pin everything in `flake.lock`; update deliberately (`nix flake update <input>`), not wholesale, when debugging.
- Make third-party inputs share your nixpkgs to avoid several nixpkgs copies:
  `some-input.inputs.nixpkgs.follows = "nixpkgs";` and chain follows through intermediate inputs when they nest their own nixpkgs. Check a given input actually has a `nixpkgs` input before adding `follows` (otherwise it warns/errors).
- Do not follow nixpkgs blindly for inputs that need a specific nixpkgs (some hardware or kernel-adjacent projects); check their README.
- Choose a release channel on purpose: stable (`nixos-YY.MM`) for predictability, `nixos-unstable` for recency; mixing is fine but name it (`nixpkgs-unstable` as a separate input) rather than hiding it.

## Overlays
- Define overlays once, in an aspect that sets `nixpkgs.overlays` at the NixOS level. Because Hjem and system packages both use the system `pkgs`, one definition covers both. (Under Home Manager with `useGlobalPkgs = false` this is different; that does not apply to Hjem.)
- Keep an overlay to the minimum needed. Prefer `callPackage` of a local derivation or `overrideAttrs` over wholesale replacement.
- When using `pkgs` from a second nixpkgs instance, do not leak it into shared modules; wrap it in one named aspect.

## Unfree
- Allow unfree narrowly: `nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ ... ];` in the feature that needs it, not a global `allowUnfree = true`, unless the user wants that.
- For EULA-licensed binaries consider an unfree-pre-evaluated input (e.g. `numtide/nixpkgs-unfree` with `follows`), and say so explicitly.

## Binary / fetched sources
- Hash mismatch after an upstream change: re-fetch (`nix-prefetch-url`, or set `lib.fakeHash` and read the correct hash from the error) and update the hash; upstream may replace binaries at the same URL.
- Prefer `pkgs/by-name`-style local packages with `callPackage` for anything you package yourself.
