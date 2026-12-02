# fooyin

fooyin is the music player: a Qt6 app installed from nixpkgs
(`modules/features/fooyin.nix`). The nixpkgs build includes FFmpeg, TagLib and
the PipeWire/Pulse/ALSA backends, so it plays through the session's PipeWire
server with no extra packages.

## Default handler

`modules/features/fooyin.nix` registers `org.fooyin.fooyin.desktop` as the
default handler for common audio types (`audio/mpeg`, `audio/flac`, `audio/ogg`,
`audio/mp4`, `audio/wav`, …) through Hjem's `xdg.mime-apps`. Video containers
are left alone. Changing a default means editing that map and rebuilding, not
using a GUI settings panel.

## Qt theming

fooyin follows Noctalia's wallpaper palette through KDE's KColorScheme, the
same path KDE-framework apps use:

- `modules/features/theming.nix` enables `qt.enable` (required so Qt apps find
  plugins installed in the profiles through `QT_PLUGIN_PATH`) and sets
  `QT_QPA_PLATFORMTHEME=kde` and `QT_STYLE_OVERRIDE=Fusion`.
- `kdePackages.plasma-integration` provides the `kde` platform theme;
  `kdePackages.kio` provides the native KDE file dialogs. plasma-integration
  pulls in KColorScheme, KIconThemes and the Breeze style.
- Noctalia's built-in `kcolorscheme` template (enabled in
  `modules/features/noctalia/config.toml`) writes
  `~/.local/share/color-schemes/noctalia.colors`, merges the palette into the
  writable `~/.config/kdeglobals`, and notifies running KDE applications over
  the session bus.
- `/etc/xdg/kdeglobals`, also declared in `modules/features/theming.nix`,
  supplies the parts Noctalia does not write: `[Icons] Theme=Papirus-Dark` and
  the Ubuntu Sans / JetBrainsMono fonts. The per-user `kdeglobals` cascades
  over it, so palette updates do not disturb them.

There is no manual configuration step. After a rebuild, log out and back in so
the new `QT_*` variables reach the session, then restart fooyin. Apps started
before the switch keep their old palette until they are restarted; KDE apps
pick up later palette changes live through the session-bus notification.

## First run

fooyin starts with no library. Open **Settings → Library** and add the music
folders; it scans them and stores its database and playlists under
`~/.config/fooyin` and `~/.local/share/fooyin`. None of that is declared in Nix.

## MPRIS

fooyin exports MPRIS, so the Noctalia bar media widget, the media keys in
`modules/features/desktop/mango/config.conf` and `noctalia msg media ...` all
control it without extra configuration.
