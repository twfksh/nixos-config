# Persistence and impermanent roots (Preservation)

Preservation only declares what to keep. It does **not** create an ephemeral root. Design the filesystem layout, root reset, boot ordering, and rollback separately, and do not assume Btrfs snapshots alone give a correct impermanent setup. Check the pinned version's minimum NixOS release and initrd requirements (it needs a recent nixos release; verify, and note it was designed around systemd).

## Option shape (verified against upstream docs; re-verify for the pinned rev)
```nix
preservation = {
  enable = true;                       # does nothing unless enabled
  preserveAt."/persistent" = {         # path of the persistent volume
    directories = [ "/var/lib/bluetooth" { directory = "/var/lib/nixos"; inInitrd = true; } ];
    files = [
      { file = "/etc/machine-id"; inInitrd = true; }
      { file = "/etc/ssh/ssh_host_ed25519_key"; how = "symlink"; configureParent = true; }
    ];
    users.alice = {
      directories = [ { directory = ".ssh"; mode = "0700"; } ".local/state/nvim" ];
      files = [ ".histfile" ];
    };
  };
};
```
Per entry: `how` (`bindmount` default, or `symlink`), `inInitrd` (only for what is needed very early, e.g. machine-id), `configureParent` / `parent.{user,group,mode}`, `mode`, `user`, `group`. User entries imply ownership and default to `/home/<user>` unless `home` is set (root: `/root`).

## Rules
- Persistence is an explicit allowlist of state that must survive reboot.
- Think in three groups: machine identity (machine-id, SSH host keys), user identity and data, application state. Decide each against the services actually enabled; never paste a generic list.
- Do not persist all of `.config` or `.local/share`. It keeps stale state and undermines reproducibility.
- Intermediate parent directories (e.g. `~/.config`) are created with default ownership; if they need specific permissions, set them explicitly (upstream uses `systemd.tmpfiles.settings` for this).
- The persistent volume must be mounted early enough (`neededForBoot = true` on that filesystem, or the initrd equivalent). Confirm ordering relative to services, secrets decryption, and Hjem activation.
- Keep declarations in the filesystem/persistence aspect. A feature may document the state it needs; do not build a custom persistence abstraction until a concrete need appears.
- Persisting `/var/lib/nixos` matters for stable UID/GID allocation; do not forget it.

## Before first reboot on a new impermanent setup
List what you persisted and what you did not, confirm the machine-id and SSH host keys are covered, confirm the secrets decryption key survives (see `secrets-and-security.md`), and have a rollback path (previous generation, live USB). Do not reboot a remote machine into an untested root reset.
