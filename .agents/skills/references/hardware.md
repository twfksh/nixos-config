# Hardware portability

Support several machines and VMs without copying shared desktop, shell, app, or service config. Four layers:

| Layer | Owns | Avoids |
|---|---|---|
| Common hardware | Broad capabilities: bluetooth, audio, laptop power, GPU stack | Exact device assumptions |
| Hardware profile | Platform/class: x86_64, Intel laptop, AMD desktop, VM | Apps and desktop preferences |
| Device definition | Model quirks, firmware, kernel params | Re-implementing common capabilities |
| Host | Imports and identity | Large duplicated blocks |

Feature modules (shell, desktop, apps, services, Hjem files) contain no hardware detection logic.

## Rules
- Keep `hardware-configuration.nix` and generated identifiers host-local. Never copy disk UUIDs, partition paths, MACs, machine IDs, or device-specific kernel params into shared modules.
- Firmware, microcode, kernel modules, graphics drivers, power management belong in a profile or device aspect.
- Prefer explicit composition over runtime auto-detection. `nixos-hardware` modules are a reasonable device-layer building block when one fits the exact model; check it is pinned and follows your nixpkgs.
- Do not assume the same bootloader, filesystem, GPU, Wi-Fi chip, audio stack, or architecture everywhere.
- Make optional capabilities explicit (fingerprint, touchscreen, dGPU, webcam).
- Avoid importing overlapping profiles that set the same mutually exclusive choice (two GPU stacks, two power daemons).
- Provide a VM host where practical as a cheap test target (`nixos-rebuild build-vm`).

## Portability check for a new reusable feature
1. Could it be enabled on both a laptop and a desktop?
2. Does it assume a CPU, GPU, disk, interface name, or hostname?
3. If hardware-specific, is it in a profile or device module?
4. Can a second host reuse it without copying?
5. Are secrets, identifiers, and storage layout kept out of shared modules?
