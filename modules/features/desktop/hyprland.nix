{
  # The Hyprland session. Noctalia provides the shell layer (bar, launcher,
  # notifications, lock screen, clipboard), so no bar or launcher daemons are
  # started here.
  #
  # Home Manager writes `~/.config/hypr/hyprland.lua`: every `settings.<name>`
  # entry becomes one `hl.<name>(...)` call per list element, and entries with
  # `_args` become multi-argument calls.

  self,
  inputs,
  lib,
  ...
}:

let
  inherit (lib.generators) mkLuaInline;

  # Terminal for this session. The login screen and `xdg.terminal-exec` pick
  # the same one through $XDG_CURRENT_DESKTOP.
  terminal = "monstar";

  execLua = command: "hl.dsp.exec_cmd(\"${command}\")";

  bind = trigger: dispatcher: {
    _args = [
      trigger
      (mkLuaInline dispatcher)
    ];
  };

  bindWith = trigger: dispatcher: flags: {
    _args = [
      trigger
      (mkLuaInline dispatcher)
      flags
    ];
  };

  # Noctalia's IPC entry point.
  noctalia = command: execLua "noctalia msg ${command}";

  # Windows are named 1-5 so Noctalia's workspace indicator has something to
  # show even when they are empty.
  workspaceNames = [
    "web"
    "code"
    "chat"
    "media"
    "other"
  ];
in
{
  flake.modules.nixos.desktop-hyprland = { ... }: {
    imports = [ self.modules.nixos.noctalia ];
    home-manager.sharedModules = [ self.modules.homeManager.hyprland ];

    programs.hyprland.enable = true;

    # Noctalia's session actions and settings window authenticate through
    # polkit.
    security.polkit.enable = true;
  };

  flake.modules.homeManager.hyprland = { ... }: {
    wayland.windowManager.hyprland = {
      enable = true;

      # Lua is the default for home.stateVersion >= 26.05; set it explicitly so
      # the generated file is `hyprland.lua` rather than `hyprland.conf`.
      configType = "lua";

      settings = {
        env = [
          {
            _args = [
              "XCURSOR_SIZE"
              "24"
            ];
          }
          {
            _args = [
              "HYPRCURSOR_SIZE"
              "24"
            ];
          }
        ];

        config = [
          {
            general = {
              gaps_in = 5;
              gaps_out = 10;
              border_size = 2;

              col = {
                active_border = {
                  colors = [
                    "rgba(33ccffee)"
                    "rgba(00ff99ee)"
                  ];
                  angle = 45;
                };
                inactive_border = "rgba(595959aa)";
              };

              resize_on_border = false;
              allow_tearing = false;
              layout = "dwindle";
            };

            decoration = {
              rounding = 20;
              rounding_power = 2;
              active_opacity = 1.0;
              inactive_opacity = 1.0;

              shadow = {
                enabled = true;
                range = 4;
                render_power = 3;
                color = "0xee1a1a1a";
              };

              blur = {
                enabled = true;
                xray = true;
                size = 3;
                passes = 2;
                vibrancy = 0.1696;
              };
            };

            animations.enabled = true;
            dwindle.preserve_split = true;

            input = {
              kb_layout = "us";
              kb_variant = "";
              follow_mouse = 1;
              sensitivity = 0;
              touchpad.natural_scroll = true;
            };

            misc = {
              disable_hyprland_logo = true;
              force_default_wallpaper = -1;
            };
          }
        ];

        curve = [
          {
            _args = [
              "easeOutQuint"
              {
                type = "bezier";
                points = [
                  [
                    0.23
                    1.0
                  ]
                  [
                    0.32
                    1.0
                  ]
                ];
              }
            ];
          }
          {
            _args = [
              "easeInOutCubic"
              {
                type = "bezier";
                points = [
                  [
                    0.65
                    0.05
                  ]
                  [
                    0.36
                    1.0
                  ]
                ];
              }
            ];
          }
          {
            _args = [
              "linear"
              {
                type = "bezier";
                points = [
                  [
                    0.0
                    0.0
                  ]
                  [
                    1.0
                    1.0
                  ]
                ];
              }
            ];
          }
          {
            _args = [
              "almostLinear"
              {
                type = "bezier";
                points = [
                  [
                    0.5
                    0.5
                  ]
                  [
                    0.75
                    1.0
                  ]
                ];
              }
            ];
          }
          {
            _args = [
              "quick"
              {
                type = "bezier";
                points = [
                  [
                    0.15
                    0.0
                  ]
                  [
                    0.1
                    1.0
                  ]
                ];
              }
            ];
          }
          {
            _args = [
              "easy"
              {
                type = "spring";
                mass = 1;
                stiffness = 238.1191;
                dampening = 24.21279333;
              }
            ];
          }
        ];

        animation = [
          {
            leaf = "global";
            enabled = true;
            speed = 10;
            bezier = "default";
          }
          {
            leaf = "border";
            enabled = true;
            speed = 5.39;
            bezier = "easeOutQuint";
          }
          {
            leaf = "windows";
            enabled = true;
            speed = 4.79;
            spring = "easy";
          }
          {
            leaf = "windowsIn";
            enabled = true;
            speed = 4.1;
            spring = "easy";
            style = "popin 87%";
          }
          {
            leaf = "windowsOut";
            enabled = true;
            speed = 1.49;
            bezier = "linear";
            style = "popin 87%";
          }
          {
            leaf = "fadeIn";
            enabled = true;
            speed = 1.73;
            bezier = "almostLinear";
          }
          {
            leaf = "fadeOut";
            enabled = true;
            speed = 1.46;
            bezier = "almostLinear";
          }
          {
            leaf = "fade";
            enabled = true;
            speed = 3.03;
            bezier = "quick";
          }
          {
            leaf = "layers";
            enabled = true;
            speed = 3.81;
            bezier = "easeOutQuint";
          }
          {
            leaf = "layersIn";
            enabled = true;
            speed = 4;
            bezier = "easeOutQuint";
            style = "fade";
          }
          {
            leaf = "layersOut";
            enabled = true;
            speed = 1.5;
            bezier = "linear";
            style = "fade";
          }
          {
            leaf = "fadeLayersIn";
            enabled = true;
            speed = 1.79;
            bezier = "almostLinear";
          }
          {
            leaf = "fadeLayersOut";
            enabled = true;
            speed = 1.39;
            bezier = "almostLinear";
          }
          {
            leaf = "workspaces";
            enabled = true;
            speed = 1.94;
            bezier = "almostLinear";
            style = "fade";
          }
          {
            leaf = "workspacesIn";
            enabled = true;
            speed = 1.21;
            bezier = "almostLinear";
            style = "fade";
          }
          {
            leaf = "workspacesOut";
            enabled = true;
            speed = 1.94;
            bezier = "almostLinear";
            style = "fade";
          }
          {
            leaf = "zoomFactor";
            enabled = true;
            speed = 7;
            bezier = "quick";
          }
        ];

        bind = [
          (bind "SUPER + Return" (execLua terminal))
          (bind "SUPER + Q" "hl.dsp.window.close()")
          (bind "SUPER + V" "hl.dsp.window.float({ action = \"toggle\" })")
          (bind "SUPER + P" "hl.dsp.window.pseudo()")
          (bind "SUPER + F" "hl.dsp.window.fullscreen({ action = \"toggle\" })")
          (bind "SUPER + A" "hl.dsp.layout(\"togglesplit\")")
          (bind "SUPER + M" "hl.dsp.exit()")

          # Focus and window movement, vim keys plus arrows.
          (bind "SUPER + H" "hl.dsp.focus({ direction = \"left\" })")
          (bind "SUPER + L" "hl.dsp.focus({ direction = \"right\" })")
          (bind "SUPER + K" "hl.dsp.focus({ direction = \"up\" })")
          (bind "SUPER + J" "hl.dsp.focus({ direction = \"down\" })")
          (bind "SUPER + left" "hl.dsp.focus({ direction = \"left\" })")
          (bind "SUPER + right" "hl.dsp.focus({ direction = \"right\" })")
          (bind "SUPER + up" "hl.dsp.focus({ direction = \"up\" })")
          (bind "SUPER + down" "hl.dsp.focus({ direction = \"down\" })")

          (bind "SUPER + SHIFT + H" "hl.dsp.window.swap({ direction = \"left\" })")
          (bind "SUPER + SHIFT + L" "hl.dsp.window.swap({ direction = \"right\" })")
          (bind "SUPER + SHIFT + K" "hl.dsp.window.swap({ direction = \"up\" })")
          (bind "SUPER + SHIFT + J" "hl.dsp.window.swap({ direction = \"down\" })")

          # Move/resize floating windows with the mouse.
          (bindWith "SUPER + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
          (bindWith "SUPER + mouse:273" "hl.dsp.window.resize()" { mouse = true; })

          # Noctalia.
          (bind "SUPER + Space" (noctalia "panel-toggle launcher"))
          (bind "SUPER + S" (noctalia "panel-toggle control-center"))
          (bind "SUPER + comma" (noctalia "settings-toggle"))
          (bind "ALT + Tab" (noctalia "window-switcher hold"))
          (bind "ALT + SHIFT + Tab" (noctalia "window-switcher hold reverse"))

          # Media and brightness keys, so Noctalia's OSD shows the result.
          (bindWith "XF86AudioRaiseVolume" (noctalia "volume-up") {
            locked = true;
            repeating = true;
          })
          (bindWith "XF86AudioLowerVolume" (noctalia "volume-down") {
            locked = true;
            repeating = true;
          })
          (bindWith "XF86AudioMute" (noctalia "volume-mute") {
            locked = true;
            repeating = true;
          })
          (bindWith "XF86MonBrightnessUp" (noctalia "brightness-up") {
            locked = true;
            repeating = true;
          })
          (bindWith "XF86MonBrightnessDown" (noctalia "brightness-down") {
            locked = true;
            repeating = true;
          })
        ];

        workspace_rule =
          map
            (index: {
              workspace = toString index;
              persistent = true;
              default_name = builtins.elemAt workspaceNames (index - 1);
            })
            [
              1
              2
              3
              4
              5
            ];

        # Noctalia animates its own surfaces, so Hyprland must not animate them
        # on top (it causes panels to tear while closing).
        layer_rule = [
          {
            name = "noctalia-no-anim";
            match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
            no_anim = true;
          }
          {
            name = "noctalia-blur";
            match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
            ignore_alpha = 0.5;
            blur = true;
            blur_popups = true;
          }
        ];

        window_rule = [
          {
            name = "noctalia-settings";
            match.class = "dev.noctalia.Noctalia";
            float = true;
            size = "monitor_w*0.5625 monitor_h*0.85";
          }
        ];
      };
    };
  };
}
