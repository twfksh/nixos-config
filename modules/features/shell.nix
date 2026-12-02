{
  # zsh is the login shell. The NixOS module owns /etc/zshenv, /etc/zprofile
  # and /etc/zshrc (compinit, NIX_PROFILES, PATH from environment.profiles);
  # Hjem writes the user's ~/.zshrc with the interactive setup.

  config,
  lib,
  ...
}:

let
  identity = config.identity;

  # User-level tool directories that are not part of the NixOS profiles.
  userBinDirs = [
    "$HOME/.opencode/bin"
    "$HOME/.pi/agent/bin"
    "$HOME/.local/bin"
    "$HOME/.bun/bin"
    "$HOME/.cargo/bin"
    "$HOME/.dotnet/tools"
    "$HOME/go/bin"
  ];
in
{

  flake.modules.nixos.shell = { pkgs, ... }: {
    programs.zsh.enable = true;

    hjem.users.${identity.username}.files.".zshrc".text = ''
      # Keep the first occurrence of each PATH entry.
      typeset -U path cdpath fpath manpath

      path=(${lib.concatMapStringsSep " " (dir: "\"${dir}\"") userBinDirs} $path)
      export PATH

      # History. /etc/zshrc sets the NixOS defaults; keep the previous values.
      HISTSIZE=10000
      SAVEHIST=10000
      HISTFILE="$HOME/.zsh_history"
      [[ -d ''${HISTFILE:h} ]] || mkdir -p "''${HISTFILE:h}"
      setopt HIST_FCNTL_LOCK HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY \
        NO_APPEND_HISTORY NO_EXTENDED_HISTORY NO_HIST_EXPIRE_DUPS_FIRST \
        NO_HIST_FIND_NO_DUPS NO_HIST_IGNORE_ALL_DUPS NO_HIST_SAVE_NO_DUPS

      # Install zap on first shell start. Nix does not package it, so it is
      # cloned from GitHub into the XDG data directory.
      ZAP_DIR="''${XDG_DATA_HOME:-$HOME/.local/share}/zap"
      if [[ ! -f "$ZAP_DIR/zap.zsh" ]]; then
        git clone --depth 1 --branch release-v1 https://github.com/zap-zsh/zap.git "$ZAP_DIR"
      fi
      source "$ZAP_DIR/zap.zsh"

      plug "zap-zsh/supercharge"
      plug "zsh-users/zsh-autosuggestions"
      plug "zsh-users/zsh-syntax-highlighting" "122dc46"
      plug "zap-zsh/zap-prompt"

      export VI_MODE_ESC_INSERT="jk"
      plug "zap-zsh/vim"

      # Change directory to the path lazygit reports when it exits.
      function lg() {
        export LAZYGIT_NEW_DIR_FILE=~/.lazygit/newdir
        command lazygit "$@"
        if [ -f $LAZYGIT_NEW_DIR_FILE ]; then
          cd "$(cat $LAZYGIT_NEW_DIR_FILE)"
          rm -f $LAZYGIT_NEW_DIR_FILE > /dev/null
        fi
      }

      # Yazi: quit into the directory you were browsing.
      function y() {
        local tmp="$(mktemp "''${TMPDIR:-/tmp}/yazi-cwd.XXXXXX")" cwd
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
          builtin cd -- "$cwd"
        fi
        rm -f -- "$tmp"
      }

      eval "$(${pkgs.direnv}/bin/direnv hook zsh)"
    '';
  };

}
