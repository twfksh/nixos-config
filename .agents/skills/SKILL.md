---
name: dendritic-nixos
description: Design, review, extend, and safely operate NixOS flake configurations that use the Dendritic pattern (flake-parts + import-tree), Hjem instead of Home Manager, and optionally Preservation for impermanent roots. Use this skill whenever the user is working on a NixOS flake repo, adding or changing a host, hardware profile, desktop, shell, or service feature, Hjem user files, persistence or impermanence, secrets (sops-nix/agenix), flake inputs/overlays, or asks to review or rebuild a NixOS config, even if they never say "dendritic".
---

# Dendritic NixOS Configuration

Organize configuration by **feature (aspect)**, not by module type or host. One feature file may contribute to several targets (a NixOS module and the matching Hjem user files for a compositor). Hosts are thin composition roots: they pick features and hardware and implement almost nothing.

Dendritic is a convention, not a NixOS feature or a mandatory layout. Adapt to the repo in front of you; never restructure a working repo just to match this document.

## Ground rules

1. **Verify, don't recall.** Option names for Hjem, Preservation, and flake-parts change. Read the pinned source/docs (`flake.lock`, the input's module files or option docs) before writing options. Prefer the user's pinned nixpkgs release over general knowledge.
2. **Propose before acting.** Show changes as a diff. Do not run `nixos-rebuild switch/test/boot`, `nix store gc`, `nixos-install`, or disk/format commands without explicit approval. Read-only and build-only checks are fine.
3. **Declarative and reversible.** No imperative `nix-env -i`, no hand-edited files under `/etc` that Nix manages, no `--impure` workarounds unless asked.
4. **Report honestly.** List files changed, decisions, checks actually run (with results), checks not run, and remaining risks. Never claim a check passed unless you ran it and read the output.

## 1. Inspect before editing

1. Read `flake.nix`, `flake.lock`, and the loader (usually `import-tree ./modules`).
2. Confirm `flake.modules.*` is enabled (`inputs.flake-parts.flakeModules.modules` imported, typically `modules/flake-parts.nix`) and which classes exist (`nixos`, maybe others).
3. Find how `nixosConfigurations` are produced and which host modules feed them.
4. Locate where Hjem, Preservation, secrets, and overlays are wired in. Each should be imported once, in the aspect that owns it.
5. Read the relevant reference file (below) before touching that area.
6. Match existing naming, formatting, and placement.

## 2. Core mechanics

- **Every file under `modules/` is a flake-parts module.** `import-tree` imports them all; paths organize for humans and carry no meaning to Nix. `_`-prefixed files/dirs are ignored by default (useful for helpers or parked files); verify against the pinned import-tree.
- **`flake.modules.<class>.<name>` is the registry**, provided by `flakeModules.modules`.
- **Same name in two files merges.** Good for splitting one aspect across files; a bug when unrelated features collide. Conflicting non-mergeable options (two `networking.hostName` values) fail at NixOS eval, not at flake-parts level, so the error points at the option, not the colliding files.
- **Aspect name is not file path.** `modules/hardware/laptop.nix` may define `flake.modules.nixos.laptop`.
- **Flakes only see git-tracked files.** A new file under `modules/` is invisible to evaluation until `git add`ed. If a freshly created feature "isn't found", check this first.

Minimal entry points (illustrative; match the repo):

```nix
# flake.nix
outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

# modules/flake-parts.nix
{ inputs, ... }: {
  imports = [ inputs.flake-parts.flakeModules.modules ];
  systems = [ "x86_64-linux" ];
}
```

## 3. Feature modules

```nix
{ inputs, ... }:
{
  flake.modules.nixos.mango = { pkgs, ... }: {
    # system-level compositor config
  };
}
```

- Outer args (`inputs`, `config`, `lib`) are flake-parts level; inner args (`pkgs`, `config`, `lib`) are NixOS level. Inner modules can close over outer `inputs`, so avoid `specialArgs` just to reach inputs.
- Small modules; split only for an independent purpose or lifecycle.
- Prefer plain NixOS composition over custom registries, generated modules, or helper frameworks.
- Name by capability (`bluetooth`, `mango`, `tailscale`), not implementation.
- **Anti-patterns:** `mkIf (config.networking.hostName == "x")` inside shared features; features that import other features implicitly (hidden coupling; list dependencies in the host or assert them); `specialArgs` used as a global bag; `with pkgs;` at module top level.

## 4. Host composition

```nix
{ config, inputs, ... }:
{
  flake.modules.nixos.thinkpad = {
    imports = with config.flake.modules.nixos; [
      base laptop intel-laptop thinkpad-x1-carbon-gen7
      btrfs preservation-setup wayland mango noctalia shell
    ];
    networking.hostName = "thinkpad";
    nixpkgs.hostPlatform = "x86_64-linux";
    system.stateVersion = "<version this machine was first installed with>";
  };

  flake.nixosConfigurations.thinkpad = inputs.nixpkgs.lib.nixosSystem {
    modules = [ config.flake.modules.nixos.thinkpad ];
  };
}
```

Pseudocode until the repo's namespace is verified. An import of an undefined name fails at eval with a missing-attribute error naming it. Check every name exists and each host is exposed under `nixosConfigurations`.

Host files own only: `hardware-configuration.nix`, disks/mounts, boot, CPU/GPU quirks, `hostName`, `hostPlatform`, `stateVersion`, host-only secrets/identifiers. Never put reusable desktop/shell/service implementation in a host because only one machine uses it today. Never bump `stateVersion` as part of an unrelated change.

## 5. Where to read next

| Topic | File | Read when |
|---|---|---|
| Hardware layers, portability checklist | `references/hardware.md` | adding hosts, profiles, device quirks, VMs |
| Hjem user config | `references/hjem.md` | any user-level file, shell/compositor config, user declaration |
| Preservation / impermanent root | `references/preservation.md` | persistence, root reset, `/persist`, machine-id, SSH host keys |
| Inputs, `follows`, overlays, unfree | `references/inputs-and-overlays.md` | adding inputs, overlays, unfree or binary packages, pinning |
| Secrets and hardening | `references/secrets-and-security.md` | sops-nix/agenix, SSH keys, firewall, sandboxing, secure boot |
| Building, testing, rollback | `references/operations.md` | validating, rebuilding, generations, GC, troubleshooting |

## 6. Design rules

1. Feature first. No `nixos/`, `hjem/`, `home/` silos.
2. Hosts compose, features implement.
3. Explicit activation: enabling a feature is visible in the host.
4. Small modules, minimal abstraction; native NixOS and flake-parts mechanisms.
5. No hidden coupling: reusable features never depend on a hostname, disk, or GPU.
6. Reproducible: pinned inputs, shared nixpkgs via `follows`, no unpinned remote behavior.
7. Verify against locked module APIs.
8. Incremental: a focused edit beats a restructure.

## 7. Workflows

**Adding a feature:** inspect (section 1) -> pick aspect/namespace, reuse an existing aspect if it fits -> write the smallest reusable module (hardware-specific goes in a profile/device module) -> add it explicitly to the host(s) -> add Hjem files only if needed -> add persistence/secrets only for a clear need -> `git add` new files -> validate (`references/operations.md`) -> report.

**Reviewing architecture:** evaluate feature boundaries, host composition, discovery, Hjem integration, persistence ordering, hardware leakage, input/overlay hygiene, secrets handling, unnecessary abstraction. Give concrete minimal changes, not a rewrite.

**Debugging a failed eval/build:** read the first error, not the last; get a trace with `--show-trace`; bisect by removing imports from the host; check untracked files, duplicate imports, and option-type conflicts before suspecting nixpkgs.
