{ self, inputs, ... }: {

  flake.modules.nixos.devel = { pkgs, ... }: {
    home-manager.sharedModules = [ self.modules.homeManager.devel ];

    # Installed system-wide so every editor and shell finds them on PATH.
    environment.systemPackages = with pkgs; [
      # Editors. Zed is owned by the zed Home Manager aspect; VS Code's binary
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
  };

  # Development environment tooling installed in the user profile.
  flake.modules.homeManager.devel = { pkgs, ... }: {
    home.packages = with pkgs; [
      devenv
    ];

    # devenv generates direnv-managed shells; nix-direnv caches the Garbage
    # Collector roots those shells build.
    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };
  };

}
