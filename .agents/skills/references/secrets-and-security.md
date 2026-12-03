# Secrets and hardening

## Secrets
- Never put secrets in the Nix store or in git in plaintext. `builtins.readFile` of a secret or a plaintext `password = "..."` option ends up world-readable in `/nix/store`.
- Use `sops-nix` or `agenix`; reference decrypted paths at runtime (`config.sops.secrets.<name>.path`), never their contents.
- Place secret declarations in the feature that uses them; keep the encrypted files and recipient list in one repo location.
- **Impermanence interaction:** the decryption key (age key or SSH host key) must be available before secrets are decrypted. Persist it (and mount it early / `neededForBoot`) or decryption fails on boot with a root reset. Verify against the pinned sops-nix/agenix docs which key path they use.
- Use `hashedPasswordFile` (or equivalent) for users instead of inline hashes where practical.

## Hardening (apply per feature, not as a blanket)
- Firewall: keep `networking.firewall.enable = true`; open ports in the feature that needs them.
- systemd services you write: add sandboxing (`ProtectSystem`, `ProtectHome`, `PrivateTmp`, `NoNewPrivileges`, minimal `CapabilityBoundingSet`) and check with `systemd-analyze security <unit>`.
- SSH: key-only, `PermitRootLogin = "no"`, no password auth, unless the user says otherwise.
- Secure boot (e.g. lanzaboote) and disk encryption are host-level decisions; persist `/etc/secureboot` if used with impermanence.
- Do not enable a hardened kernel/profile on a machine without testing graphics, virtualization, and suspend first.
