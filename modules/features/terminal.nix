{
  # Ghostty is installed for every session and is the default for
  # "open terminal here" in desktop applications. Its config is a plain file
  # under apps/ghostty so it can be edited and hot-reloaded; Ghostty resolves
  # custom-shader relative to the config file, so the shader is linked next to
  # it under ~/.config/ghostty.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.terminal = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      ghostty
      # Ghostty uses TERM=xterm-ghostty; its terminfo entry lives in a
      # separate output so curses apps (vim, less, ...) work.
      ghostty.terminfo
    ];

    # The terminal used by "open terminal here" in desktop apps.
    xdg.terminal-exec = {
      enable = true;
      settings.default = [ "com.mitchellh.ghostty.desktop" ];
    };

    hjem.users.${identity.username}.xdg.config.files = {
      "ghostty/config".source = ../../apps/ghostty/config;
      "ghostty/shaders/cursor_smear.glsl".source = ../../apps/ghostty/shaders/cursor_smear.glsl;
    };
  };

}
