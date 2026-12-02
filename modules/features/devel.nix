{ config, ... }:
let
  identity = config.identity;
in
{

  flake.modules.nixos.devel = { pkgs, ... }: {
    # Installed system-wide so every editor and shell finds them on PATH.
    environment.systemPackages = with pkgs; [
      # Editors. Zed is owned by the zed aspect; VS Code's binary
      # is here because the codelldb wrapper below uses its bundled adapter.
      vscode

      # Languages and runtimes
      go
      rustup
      dotnet-sdk_10
      nodejs_26
      bun
      zig
      python3
      uv

      # Build tools and debugger
      gcc
      gnumake
      binutils
      pkg-config
      cmake
      autoconf
      automake
      libtool
      tree-sitter
      gdb

      # Build systems and code generators
      ninja
      meson
      bison
      flex
      m4
      gettext
      texinfo

      # Build helpers
      patchelf
      ccache
      sccache
      valgrind
      bear

      # CodeLLDB debug adapter, from the VS Code extension's prebuilt binary.
      (writeShellScriptBin "codelldb" ''
        exec ${vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb "$@"
      '')

      # Language servers
      nixd
      gopls
      roslyn-ls
      lua-language-server
      rust-analyzer
      clang-tools
      zls
      tinymist
      ruff
      pyrefly
      vtsls
      svelte-language-server
      tailwindcss-language-server
      vscode-langservers-extracted
      glsl_analyzer

      # Formatters and linters
      nixfmt
      stylua

      # API testing
      bruno

      # Database
      dbeaver-bin
    ];

    # Development environment tooling installed in the user profile.
    hjem.users.${identity.username} = {
      packages = with pkgs; [
        devenv
        direnv
        nix-direnv
        just
        pnpm
      ];

      # devenv generates direnv-managed shells; nix-direnv caches the Garbage
      # Collector roots those shells build. direnv sources every file in
      # ~/.config/direnv/lib.
      xdg.config.files."direnv/lib/nix-direnv.sh".text = ''
        source ${pkgs.nix-direnv}/share/nix-direnv/direnvrc
      '';
    };
  };

}
