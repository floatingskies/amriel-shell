# Amriel shell

Dotfiles for a Niri + Noctalia desktop, based on three reference screenshots:
a dark mauve setup, a light lavender setup, and a Niri bar layout.

## What is in here

| Path | What it is |
| --- | --- |
| `noctalia/config.toml` | Noctalia v5 config: floating top bar, pill widgets, dock, control center, OSD, lock screen |
| `noctalia/palettes/Amriel.json` | Optional hand-made palette with a dark and a light variant, plus terminal colors |
| `niri/config.kdl` | Niri config with Noctalia keybinds, window rules and blur rules |
| `settings/amriel-settings` | GTK4 settings app for the bar, dock, colours and blur |
| `settings/amriel-menu` | Right-click menu for the desktop (`Mod+MouseRight`) |
| `settings/amriel-blur` | Command line blur preset switch |
| `settings/amriel-keys` | Keybind cheatsheet, read from the niri config |
| `screenshots/` | The three reference pictures |
| `install.sh` | Copies the files into `~/.config` and backs up old ones |

## Install

```sh
./install.sh
noctalia config validate
```

Then log in to Niri, or run `noctalia` in your running session.
Set a wallpaper in the wallpaper picker (bar click or `noctalia msg panel-toggle wallpaper`).
The screenshots use your own pictures, so this repo does not ship one.

## Look

- One floating top bar with a gap at both screen ends.
- Pills (capsules) around each widget.
- Left: weather, now playing, CPU temperature, CPU usage.
- Center: workspaces. Right: tray, Wi-Fi, Bluetooth, volume, clock, notifications, session.
- Bottom dock with magnification and running dots.
- Control center with the media visualizer and round shortcuts.

## Amriel Settings

`amriel-settings` (or `Mod+Shift+S`) opens one small window for both shells:

- Light and dark mode, and the palette source (muted wallpaper, vivid wallpaper, Amriel).
- Top bar: height, background strength, pill widgets, auto hide.
- Dock: show or hide, magnification, auto hide, icon size, background strength.
- Glass blur: Off, Soft, Glass, Liquid glass.
- Weather: shows the resolved location and opens the weather panel.
- Buttons to open the full Noctalia Settings and to reload the shell.

The app is also in the application menu as **Amriel Settings**.

## Desktop menu

`Mod+MouseRight` opens a small menu on any empty part of the desktop. It has:
Amriel Settings, Noctalia Settings, the wallpaper picker, the control center, the
launcher, dark/light, the weather panel, the blur presets, lock and session.
It closes on Escape or on a click outside.

Niri cannot put a menu on the bare desktop by itself, so the menu opens as a small
floating window near the center of the screen.

## Cheatsheet and palettes

- `Mod+Slash` opens **Amriel Keys**. It lists every bind from `niri/config.kdl`.
- Amriel Settings also offers the built-in Noctalia palettes: Noctalia,
  Catppuccin, Nord, Tokyo Night, Gruvbox and Rosé Pine, next to the wallpaper
  palettes and the Amriel palette.

## Comfort

- Night light is on, with a warm 3800 K in the evening. Set it in Amriel Settings.
- Shadows are soft (alpha 0.38) and corners are lightly rounded.
- Motion is calm (speed 0.9).
- The wallpaper palette gives soft, muted colours that match the picture.

## Glass blur

The look uses Niri's Dual-Kawase blur: `blur` in `niri/config.kdl` sets `passes`
(quality), `offset` (radius), `noise` and `saturation`. Noctalia panels run in
`transparency_mode = "glass"`, and the bar and dock are slightly see-through.
Niri 26.04 has no `liquid-glass` keyword; the Liquid glass preset adds a fourth
pass and a small colour lift instead.

## Colours from the wallpaper

`[theme]` uses `source = "wallpaper"` with `wallpaper_scheme = "m3-content"`.
Noctalia reads the current wallpaper and builds the dark or light palette from it.
When you change the wallpaper, the colours change with it.

To use the hand-made Amriel palette instead, set `source = "custom"` and
`custom_palette = "Amriel"`, then reload Noctalia.

## Switch dark and light

Both modes work with the wallpaper palette, so you can check them fast:

- Press `Mod+Shift+T`, or run `noctalia msg theme-mode-toggle`.
- Click the sun/moon button on the right end of the bar.
- Or set `mode = "light"` in the `[theme]` table of `noctalia/config.toml`.

## Two bars after install

The old bar name can stay in Noctalia's GUI state file
(`~/.local/state/noctalia/settings.toml`) and show next to the new `main` bar.
Turn the old one off:

```sh
noctalia msg config-set bar.default.enabled false
```

## Keyboard

The main layout is `br-abnt2`, with `us` as the second layout.

- `Alt+Shift` switches between them.
- `Mod+Alt+K`, the `BR`/`US` bar button, or the Keyboard row in Amriel Settings also switch.
- Change the layouts in `niri/config.kdl` in the `xkb` block.

## Weather location

`[location]` has `auto_locate = true`, so Noctalia gets your approximate position from
your IP address (through noctalia.dev) and sends it to Open-Meteo for the forecast.
If the city is wrong, set `auto_locate = false` and `address = "Your City, CC"`
in `noctalia/config.toml`.

## Keys

| Key | Action |
| --- | --- |
| `Mod+Space` | Launcher |
| `Mod+S` | Control center |
| `Mod+V` | Clipboard |
| `Mod+Shift+W` | Wallpaper picker |
| `Mod+Shift+Comma` | Noctalia settings |
| `Mod+Shift+T` | Toggle dark and light palette |
| `Mod+Shift+S` | Amriel Settings app |
| `Mod+MouseRight` | Desktop menu (settings, wallpaper, blur, session) |
| `Mod+Slash` | Keybind cheatsheet |
| `Mod+Shift+N` | Night light on and off |
| `Mod+Alt+K` | Next keyboard layout |
| `Print` | Screenshot the screen |
| `Mod+Print` | Screenshot the window |
| `Mod+Alt+L` | Lock screen |
| `Mod+Shift+Q` | Session menu |
| `Mod+Return` | Terminal (Alacritty) |
| `Mod+Q` | Close window |
| `Mod+O` | Overview |

## Terminal colours

Alacritty imports the file Noctalia writes (`~/.config/alacritty/themes/noctalia.toml`),
so the terminal colours follow the wallpaper palette too. Do not set colours
in `alacritty.toml`, or they will override the import.

## Repository

This folder is a git repository. Start with:

```sh
git log --oneline
```

## Fonts

The config asks for `Noto Sans` and `DejaVu Sans Mono`. Install them if your system
does not have them, then reload Noctalia.
