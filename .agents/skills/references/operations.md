# Validate, build, operate

Default posture: propose a diff and run only read-only or build-only commands. Ask before anything that changes the running system.

## Validation order (cheapest first)
```sh
git add -A                    # flakes only see tracked files; new modules are invisible otherwise
nix fmt                       # or the repo's formatter
nix eval .#nixosConfigurations.<host>.config.system.build.toplevel.drvPath
nix build .#nixosConfigurations.<host>.config.system.build.toplevel --dry-run
nix build .#nixosConfigurations.<host>.config.system.build.toplevel   # real build, no activation
nix flake check               # last; slow with many hosts
```
Replace `<host>` with a real host. Use `--show-trace` on eval failures. Evaluate the target host first, every host that shares a changed feature second.

## Applying (only with approval)
| Command | Effect |
|---|---|
| `nixos-rebuild build --flake .#host` | build only, produces `./result` |
| `nixos-rebuild dry-activate --flake .#host` | show what would change |
| `nixos-rebuild test --flake .#host` | activate without making it the boot default; reboot reverts |
| `nixos-rebuild boot --flake .#host` | next boot only; safest for kernel/bootloader/root-reset changes |
| `nixos-rebuild switch --flake .#host` | activate and set as default |
| `nixos-rebuild build-vm --flake .#host` | run the config in a VM first |

Prefer `test` or `boot` over `switch` for risky changes (filesystems, bootloader, impermanence, display manager). Never apply to a remote machine without a verified rollback path.

## Rollback and cleanup
- Previous generations: `nixos-rebuild switch --rollback`, or pick an older entry in the boot menu.
- List generations: `nixos-rebuild list-generations` (or `nix-env -p /nix/var/nix/profiles/system --list-generations`).
- Garbage collection deletes rollback targets. Ask before `nix-collect-garbage -d` or `nix store gc`; prefer `--delete-older-than` with a window the user agrees to.

## Diagnosing
- `nix flake metadata` / `nix flake show` to confirm inputs and outputs.
- `nix eval .#nixosConfigurations.<host>.config.<option>` to see a resolved value.
- `nix why-depends`, `nix path-info -Sh` for closure size questions.
- After boot: `systemctl --failed`, `journalctl -b -p err`, and check persistent mounts with `findmnt`.

Do not claim a check passed unless it was run and its output inspected. List unrun checks and remaining assumptions in the report.
