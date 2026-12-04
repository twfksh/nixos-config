Please read and strictly follow the rules, guidelines, and principles of the
Dendritic pattern documented here: https://github.com/mightyiam/dendritic

Aspect names are kebab-case, and the key should match the file name where
practical (`kernel-hardening.nix` → `kernel-hardening`, `app-manager.nix` →
`app-manager`). Hosts and bundles select aspects through the native flake-parts
registry:

```nix
config.flake.modules.nixos.bundle-desktop
```

Repo layout:

- `hosts/<machine>/`: composition roots. `default.nix` owns the host aspect and
  its `nixosConfigurations`; `hardware.nix` owns the machine hardware aspect.
- `modules/contracts/`: values shared by two or more aspects.
- `modules/policies/`: shared system policy (boot, kernel, memory).
- `modules/bundles/`: host-facing groups of aspects. Bundles must stay disjoint;
  never list the same aspect in two bundles.
- `modules/features/`: capability aspects, grouped by domain (`system`,
  `desktop`, `apps`, `dev`).
- `dots/`: plain dotfiles, mirroring `~/.config`. Only hand-edited files belong
  here; generated config that interpolates Nix values stays as `.text` in its
  aspect. These files are relinked by hjem-impure, so edits are live; new files
  must be `git add`ed before a rebuild. Prefer linking a whole directory
  (`xdg.config.files."app".source = dots + "/app"`) when the app only reads its
  config, so new files need no rebuild; use per-file entries when Nix generates
  another file in the same directory. Ignore runtime state the app writes there.
- `pkgs/`: optional local derivations, outside `import-tree`.

`_`-prefixed files and directories are intentionally not auto-imported by
`import-tree`. Use them for parked modules and explicitly imported helpers, never
for a live aspect. Assets are already ignored by extension, so they do not need
the prefix.

New files must be `git add`ed: flakes only see git-tracked files. Do not use
`specialArgs`; feature modules close over the outer flake-parts `inputs`.
