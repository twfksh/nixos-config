{
  # Ported from ~/dotfiles/tmux/.tmux.conf. TPM is replaced by the nixpkgs
  # plugins, and the grey theme is dropped in favour of the terminal's own
  # surface colours.

  config,
  ...
}:
let
  identity = config.identity;
in
{

  flake.modules.nixos.tmux = { pkgs, ... }: {
    hjem.users.${identity.username} = {
      packages = [ pkgs.tmux ];

      xdg.config.files."tmux/tmux.conf".text = ''
        # ============================================= #
        # Start with defaults from the Sensible plugin  #
        # --------------------------------------------- #
        run-shell ${pkgs.tmuxPlugins.sensible.rtp}
        # ============================================= #

        set  -g default-terminal "tmux-256color"
        set  -g base-index      1
        setw -g pane-base-index 1

        set -g status-keys emacs
        set -g mode-keys   emacs

        # rebind main key: C-Space
        unbind C-b
        set -g prefix C-Space
        bind -N "Send the prefix key through to the application" \
          C-Space send-prefix

        set  -g mouse             on
        set  -g focus-events      off
        setw -g aggressive-resize off
        setw -g clock-mode-style  12
        set  -s escape-time       10
        set  -g history-limit     2000

        # tmuxplugin-vim-tmux-navigator
        run-shell ${pkgs.tmuxPlugins.vim-tmux-navigator.rtp}

        # Terminal capabilities: keep the dotfiles' xterm-256color override and
        # enable truecolor for Ghostty's terminfo, which does not advertise Tc.
        set-option -ga terminal-overrides ",xterm-256color:Tc"
        set-option -ga terminal-overrides ",xterm-ghostty:Tc"

        setw -g renumber-windows on

        # Inherit Ghostty's Everforest surface instead of the removed grey theme.
        set -g theme terminal
        set -g status-style default
        set -g pane-border-style default
        set -g pane-active-border-style default
        set -g message-style default
        set -g message-command-style default
        set -g mode-style default

        # Status-line layout from the dotfiles, with the hardcoded colours
        # stripped out.
        set -g status-left-length 50
        set -g status-right-length 100
        set -g status-justify left
        set -g status-left " #{session_name} "
        set -g status-right " #(uptime | cut -d',' -f3- | sed 's/load average://') │ %H:%M │ %d %b #h "
        set -g window-status-format " #I:#W#F "
        set -g window-status-current-format " #I:#W#F "
        set -g window-status-separator ""
      '';
    };
  };

}
