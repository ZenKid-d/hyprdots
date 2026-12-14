# custom/ — local overrides

The files here are **not installed by `./setup`**: `sync` and `update` never
touch `custom/`, so anything put here survives every update. `hyprland.lua`
loads `modules/<name>.lua` first and then `custom/<name>.lua`, so a file here
replaces or adds to that module.

This copy in the repository is a **backup** of the live files in
`~/.config/hypr/custom/`. They are not copied back by `./setup`; after
reinstalling the system, restore them by hand:

```sh
mkdir -p ~/.config/hypr/custom
cp home/.config/hypr/custom/*.lua ~/.config/hypr/custom/
hyprctl reload
```

## What each file does here

| File | Contents |
| --- | --- |
| `keybinds.lua` | Unbinds the panels that are not used (games, pet, notes, task board, camera effects). Turns the laptop lid into "screen off" instead of suspend when no second screen is connected. Disables blur, glass and window transparency while a YouTube tab is focused. Polls for a game window and switches the shell's game mode on and off with it. |
| `look.lua` | `xwayland.force_zero_scaling = true`: X11 windows are shown pixel-for-pixel instead of magnified from 1x, so they stay sharp at the 1.25 scale. |
| `env.lua` | The Qt half of the above: `QT_SCALE_FACTOR = 1.25` with the rounding policy that keeps Qt 5 from rounding it back to 1. |

Settings that live in `~/.local/state/quickshell/` (the scratchpads, the key
profile, the theme) are written by the shell and are outside git as well.
