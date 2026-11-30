# Neovim

Neovim 0.12 is installed as a plain package in `modules/features/nvim/nvim.nix`.
Its Lua config lives beside that module and is linked into `~/.config/nvim/` by
Hjem. It is adapted from <https://github.com/twfksh/neovimrc>.

## How it's wired

- `init.lua`, `lua/` and `after/` are linked into `~/.config/nvim/`, so
  `$MYVIMRC` is the real config path.
- Plugins are declared with `vim.pack.add(...)` at the top of `init.lua` and
  downloaded on first use into Neovim's data directory. `git` is on `PATH`
  through `modules/features/base.nix`. There is no Nix wrapper or plugin list,
  and no `packloadall`.
- `vim.pack` records plugin revisions in `~/.config/nvim/nvim-pack-lock.json`.
  `modules/features/nvim/nvim-pack-lock.json` is a mirrored snapshot from
  upstream; Neovim rewrites the live copy locally after the first launch.
- Language servers are installed by Mason (`ensure_installed` in `init.lua`)
  and enabled with `vim.lsp.enable(...)`. Nix-provided servers from
  `modules/features/devel.nix` stay on `PATH`; they can overlap with Mason's.
- The colorscheme defaults to `vague`. `everforest_better_performance = 1` is
  fine because the config files become writable once `hjem-impure` relinks
  them into `modules/features/nvim/`.
- After a rebuild, run `hjem-impure` to relink these files into the repo. Until
  then Hjem's links point into the read-only store and config edits need
  `sudo nixos-rebuild switch --flake '.#default'`.

## LSP keys

Neovim 0.12 defaults apply: `grn` rename, `gra` code action, `grr` references,
`gri` implementation, `grt` type definition, `gO` document symbols, `K` hover.

`lua/lsp/mappings.lua` adds buffer-local `gd` (go to definition) and `gD` (go
to declaration), mapped only when an attached server supports the request so
they do not shadow Vim's tags lookup elsewhere. `]d` and `[d` jump between
diagnostics.

The config also has fzf-lua pickers on `<leader>fr` (references),
`<leader>fd` (document diagnostics), `<leader>ca` (code actions) and
`<leader>ft` (type definitions). `vim.ui.select` uses the same picker, so
multi-location `gd`/`gD` jumps and code actions share its window style.

## Adding things

- **Plugin:** add its GitHub URL to `vim.pack.add({ ... })` in `init.lua`, then
  restart Neovim so it is downloaded.
- **Language server:** add its name to Mason's `ensure_installed` list and to
  `vim.lsp.enable({ ... })` in `init.lua`. Names must match the server's
  `nvim-lspconfig` name.
- Check health with `:checkhealth vim.pack` and `:checkhealth vim.lsp` inside
  Neovim.
