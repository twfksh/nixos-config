# Screen recording

Screen recording is Noctalia's official `noctalia/screen_recorder` plugin,
backed by `gpu-screen-recorder`. The plugin is only the UI: a headless
`[[service]]` owns the recorder process for the whole session, and the bar
widget, the Control Center tile and `noctalia msg plugin` are thin clients.

## How it is wired

- `modules/features/screen-recording.nix` enables
  `programs.gpu-screen-recorder`, which installs the package plus the setcap'd
  `gsr-kms-server` wrapper (`cap_sys_admin+ep`) in `/run/wrappers`. The wrapper
  is what lets KMS capture (`focused`, `region`, `screen`) read the framebuffer
  without running the recorder as root. It also installs `slurp`, the region
  picker.
- `systems/hardware/thinkpad-x1-carbon-gen7.nix` puts `intel-media-driver` in
  `hardware.graphics.extraPackages`. gpu-screen-recorder encodes through VAAPI
  on the UHD 620, and mesa ships no Intel `iHD_drv_video.so`.
- `modules/features/noctalia/config.toml` enables the plugin from the official
  catalog. The recorder's runtime choices (capture source, output folder,
  codec, replay buffer) are edited in **Settings → Plugins → Screen Recorder**
  and stored in `~/.local/state/noctalia/settings.toml`.
- Noctalia's systemd user unit has `/run/wrappers` and the system profile on
  `PATH` (see `modules/features/desktop/mango/mango.nix`), so the service finds
  both binaries.

## Using it

- `SUPER+ALT+r` toggles recording (the keybind in
  `modules/features/desktop/mango/config.conf`).
- The bar `recorder` widget: left click starts/stops a recording (or saves a
  replay buffer), right click toggles the replay buffer, middle click saves the
  active replay.
- The Control Center (`SUPER+s`) has the same toggle as a quick tile.
- Direct IPC:
  ```sh
  noctalia msg plugin noctalia/screen_recorder:service all toggle
  noctalia msg plugin noctalia/screen_recorder:service all stop
  noctalia msg plugin noctalia/screen_recorder:service all start region
  ```

Recordings land in the configured directory (default `~/Videos/Recordings`)
as `recording_YYYYmmdd_HHMMSS.mp4`.

## Capture sources

The `video_source` setting picks one of:

- `portal` (default) — goes through `xdg-desktop-portal-wlr`, so every start
  opens the same "Share screen" Noctalia dmenu picker used by browsers. The
  portal is capped at `max_fps = 30` in `modules/features/desktop/mango/mango.nix`,
  so set `frame_rate = 30` or raise `max_fps` if you want 60 fps.
- `focused` — records the focused monitor, no picker, uses KMS.
- `region` — runs `slurp`, then records the picked area and dims the rest of
  the screen while it runs. Uses KMS.

`start` and `replay-start` accept a one-off source override, e.g.
`... all start region`.

## Debugging

```sh
command -v gpu-screen-recorder slurp
vainfo                       # pkgs.libva-utils; iHD should list the UHD 620
journalctl --user -u noctalia -n 100
cat ~/.local/state/noctalia/screen_recorder/gpu-screen-recorder.log
```

If `gpu-screen-recorder` is missing, the plugin logs
`gpu-screen-recorder NOT found` and shows the `video-off` glyph. If VAAPI
fails, recording starts and then dies; gpu-screen-recorder's own stderr is in
the log above. The plugin's `video_encoder = cpu` setting falls back to
software H.264.
