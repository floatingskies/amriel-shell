# Amriel shell

Dotfiles for a Niri + Noctalia desktop, based on three reference screenshots:
a dark mauve setup, a light lavender setup, and a Niri bar layout.

## What is in here

| Path | What it is |
| --- | --- |
| `noctalia/config.toml` | Bar, dock, control center, OSD, lock screen and comfort settings |
| `noctalia/palettes/Amriel.json` | Optional palette with dark and light variants, plus terminal colors |
| `noctalia/palettes/Aero.json` | Sky-blue Frutiger Aero palette used by Aero mode |
| `plugin/` | Noctalia plugin: bar button, menu, widget shelf, settings panel, keybind cheatsheet and fun bar widgets |
| `niri/config.kdl` | Niri config: keybinds, window rules, Dual-Kawase blur, BR-ABNT2 keyboard |
| `settings/amriel-blur` | Command line blur preset switch, used by the settings panel |
| `settings/amriel-corners` | Corner preset switch for the whole shell |
| `settings/amriel-aero` | Aero mode: Frutiger Aero (Windows 7/Vista) glass look, on and off |
| `settings/amriel-doctor` | Health check for configs, plugin, overview blur and media |
| `backgrounds/` | Five fox wallpapers, installed as the shell wallpapers |
| `screenshots/` | The three reference pictures |
| `install.sh` | One-line installer: packages, files, backup, reload. Works from a checkout, a pipe or the package |
| `PKGBUILD` | Arch and CachyOS package recipe for `amriel-shell` |
| `VERSION`, `CHANGELOG.md` | Version number and release notes |

The shell UI is a Noctalia plugin written in Luau. Noctalia draws it with its own
theme-aware controls, so there is no GTK app and no extra window toolkit.

Amriel is not the stock Noctalia setup. None of the default layout is used:
`noctalia/config.toml` replaces it, and the `amriel/amriel` plugin draws the
menu, the widget shelf, the settings panel and the bar widgets. Noctalia stays
underneath only for the bar, notifications, lock screen and wallpaper.

## Install

### One line (Arch and CachyOS)

```sh
curl -fsSL https://raw.githubusercontent.com/floatingskies/amriel-shell/master/install.sh | bash
```

The installer finds Arch or CachyOS, adds missing packages with pacman, copies
the files and backs up old ones to `~/.dotfiles-backup`. It reloads Noctalia
when it is running.

| Option | Effect |
| --- | --- |
| `--with-browser` | Also install `plasma-browser-integration` for YouTube MPRIS |
| `--no-packages` | Skip pacman and only copy files |
| `--dry-run` | Print the plan and change nothing |
| `--version` | Print the Amriel version |

From a checkout, run `./install.sh`. Then check the config:

```sh
noctalia config validate
niri validate
```

Then log in to Niri, or run `noctalia` in your session.

### Wallpapers

The installer copies the five pictures in `backgrounds/` to
`~/.local/share/amriel/wallpapers`, and sets that folder as the picker folder.
`Rain-Summer-Fox.jpeg` is the default wallpaper. Pick another picture in the
wallpaper picker to change it.

### Aero mode

Aero mode changes the shell to a Frutiger Aero look, in the style of Windows 7
and Vista. Turn it on or off in **Amriel Settings → Appearance → Aero mode**,
in **Amriel menu → Controls → Tools → Aero mode on and off**, or in the
launcher with `/am aero`. From a terminal:

```sh
amriel-aero on        # switch to Aero mode
amriel-aero off       # put the previous look back
amriel-aero toggle    # switch between the two
amriel-aero --current # print on or off
```

Aero mode uses the free assets of [diinki/diinki-aero](https://github.com/diinki/diinki-aero)
(MIT license). On the first turn-on it downloads the repo once into
`~/.local/share/amriel/aero-src`, then copies:

- the **Diinki Aero** GTK theme to `~/.themes/diinki-aero`
- the **Crystal Diinki** icon theme to `~/.local/share/icons`

The Aero wallpaper is `Aero-Fox.jpeg` from `backgrounds/`. The installer copies
it to `~/.local/share/amriel/wallpapers`, and Aero mode sets it with
`noctalia msg wallpaper-set`.

The script sets the Aero palette, light mode, glass panels, a floating glass
bar and dock with cyan edges, the liquid blur preset, rounder Niri windows and
cyan window borders. It also sets the GTK and icon themes with `gsettings`.
Before it changes anything it saves the current Noctalia, Niri, wallpaper and
GTK values to `~/.local/state/amriel/aero.json`. `amriel-aero off` puts all of
them back. Open new app windows to see the GTK theme and icons.

### Package

```sh
makepkg -si          # build and install amriel-shell from PKGBUILD
amriel-install       # apply the installed files to your user account
```

The package installs the files to `/usr/share/amriel-shell`, plus the commands
`amriel-install`, `amriel-blur` and `amriel-corners`. The version comes from the
`VERSION` file, which also feeds `plugin.toml` and the PKGBUILD.

## Menu, settings and keybinds

One plugin, four panels:

| Panel | Open with |
| --- | --- |
| App menu | `Mod+Space`, or the sparkles button (left click) |
| Amriel menu | `Mod+MouseRight`, or the button (middle click) |
| Widget shelf | `Mod+Alt+Space` |
| Amriel Settings | `Mod+Shift+S`, or the button (right click) |
| Keybinds | `Mod+Slash` |

- The menu has two pages: **Quick actions** (shelf, apps, capture, session) and
  **Controls** (system switches, window actions, health check). Each page is
  small, so nothing is hard to find.
- The widget shelf has zone tabs, a click-to-add list and a confirmed reset.
- The settings panel is made of cards for appearance, wallpaper, top bar, dock,
  glass and comfort. It covers light mode, palette, animations, the Amriel
  wallpaper, bar height, background, position and auto-hide, dock position,
  style, running apps, dots and magnification, blur preset, corners, night
  light and night light warmth.
- The keybind panel reads `niri/config.kdl` and lists every bind in plain words.
  Noctalia and Amriel commands get friendly names.

## Health check

```sh
amriel-doctor
```

The health check tests the Niri and Noctalia configs, the plugin files and its
enabled state, the wallpaper folder, the overview backdrop layer, the media
tools and the daily commands. It prints `ok`, `warn` or `fail` for each item and exits non-zero on a
hard problem. Open it from **Amriel Settings → Health**, from **Learn → Health
check** in the menu, or with `/am doctor` in the launcher.

## Safe config edits

`amriel-blur` and `amriel-corners` write the Niri config to a temporary file
first. They run `niri validate` on the new file. If the check fails, they keep
the old config and print the reason. A broken preset can no longer leave Niri
without a valid config.

## Widget shelf

The widget shelf controls the top bar. Open it with `Mod+Alt+Space`, or pick
**Widgets** in the Amriel menu, or press the **Widgets** button in Amriel Settings.

Use the Start, Center and End tabs to pick a zone. The add list shows the
widgets that are not on the bar yet. Click any row to add it to the active
zone. The **Add a widget** button opens or hides that list.

- The bar has three zones: Start, Center and End. Each zone shows its widgets.
- Drag the grip on a row to move that widget. Drop it between two rows to set
  its place, or drop it on one of the three zone buttons below the list to move
  it to Start, Center or End.
- Press **+** on a zone, then pick a widget from the list to add it there.
- Use the arrows to sort a widget inside its zone if you do not want to drag.
- Use the swap button to move a widget to the next zone.
- Use the trash button to remove a widget from the bar.
- **Reset widgets** brings back the Amriel default layout. It asks for a second
  click, so a mistake cannot wipe your bar.

Every change is saved to `bar.main.start`, `bar.main.center` and
`bar.main.end` and shows on the bar at once.

Scripts can add or remove a widget:

```sh
noctalia msg plugin amriel/amriel:widgets all add spark
noctalia msg plugin amriel/amriel:widgets all remove weather
```

## Fun widgets

New Amriel widgets join the shelf:

| Widget | What it does |
| --- | --- |
| **Focus timer** | A 25/5 Pomodoro timer with a progress bar. Click to start or pause, right click to reset, `Mod+Shift+G` to toggle. |
| **Updates** | Counts pending package updates, like Omarchy's update module. Click to update, right click to check again. |
| **Net speed** | Live download and upload speed with a tiny graph. Click for the control center. |
| **Daily spark** | A small friendly line that changes each day. Click to copy it, right click for another. |
| **Media** | Now playing from MPRIS, MPD and Noctalia controls. Left click opens the control center, right click plays or pauses, scroll changes track. |

## Media widget

The Amriel media widget reads the current track from three places:

- **MPRIS** through `playerctl`: Spotify, mpv (with `mpv-mpris`), VLC,
  Audacious, Rhythmbox and browsers that publish a media session.
- **MPRIS through `gdbus`** when `playerctl` is missing. `gdbus` is part of
  glib, so this works on a normal Arch or CachyOS install.
- **MPD** through `mpc`: MangoAMP, ncmpc, rmpc and other MPD clients.
- **Noctalia** media controls as a fallback when no player tool is found.

It shows the artist and title, shows "No media" when nothing plays, and picks
a playing player over a paused one. The installer adds `playerctl`, `mpc`, `mpv-mpris`
and `mpd-mpris` from the Arch repos. For local files, `mpv-mpris` lets mpv show
up in the bar. For YouTube in Firefox or Chrome, install the Plasma Integration
browser extension (and `plasma-browser-integration` with `--with-browser`).

Scripts can control it:

```sh
noctalia msg plugin amriel/amriel:media all toggle
noctalia msg plugin amriel/amriel:media all next
noctalia msg plugin amriel/amriel:media all previous
```

## Overview blur

Noctalia draws a blurred, tinted copy of the current wallpaper as its backdrop
layer. Niri places that layer behind the workspaces in the overview:

```kdl
layer-rule {
    match namespace="^noctalia-backdrop$"
    place-within-backdrop true
}
```

`[backdrop]` in `noctalia/config.toml` sets `enabled = true`,
`blur_intensity = 0.65` and `tint_intensity = 0.35`. Change the wallpaper and
the overview backdrop follows it.

The shelf also offers the built-in Noctalia widgets: battery, brightness,
caffeine, power profile, privacy, active window, spectrum, taskbar, lock keys,
system tray, notifications, clipboard, screenshot, launcher, control center and
more.

## Omarchy-style triggers

Some ideas from Omarchy's Hyprland setup now live in Niri and Noctalia:

- An updates widget and a network speed graph on the bar.
- **Triggers** group in the Amriel menu: control center, weather, dark/light,
  night light, Do Not Disturb, caffeine (block idle), focus timer, colour picker.
- **Learn** group with the Niri manual and Noctalia docs.
- Emoji picker from the menu, on the launcher's `/emoji` page.
- Caffeine, power profile, battery and privacy widgets in the shelf.
- Quick keys for caffeine, focus, colour pick and power profile.
- `Mod+Shift+V` floats or tiles the window; the menu has the same action.

## Corners

The shell starts with small corners for a plain, useful look.
Four presets set the Niri window radius and the Noctalia radii together:

```sh
amriel-corners square    # no rounding
amriel-corners small     # the default here
amriel-corners default   # the earlier soft look
amriel-corners round     # extra round
amriel-corners --current
```

Amriel Settings also has a Corners row. The preset edits
`geometry-corner-radius` in `niri/config.kdl` and the Noctalia corner keys.

## Launcher actions

The Noctalia launcher has a new provider. Type `/am` to see quick actions:
widgets, settings, apps, menu, keybinds, dark/light, focus, caffeine, color
picker, emoji, blur presets, corner presets, lock, screenshot and Wi-Fi.

## Amriel menu layout

The menu has two columns of groups, so each thing has one clear place: Shelf,
Search, Learn and Triggers on one side; Window, Capture and Session on the
other. The full app list is one click away, under "Browse all apps".

## Plugin settings

Amriel declares five settings in `plugin.toml`. Edit them in **Noctalia
Settings → Plugins** (the gear on the Amriel row), or in `config.toml`:

```toml
[plugin_settings."amriel/amriel"]
focus_minutes = 25     # one focus round, 5 to 120
break_minutes = 5      # one break, 1 to 60
media_interval = 2     # media check, seconds, 1 to 30
updates_minutes = 30   # update check, minutes, 5 to 720
net_history = 28       # net graph points, 8 to 60
```

Changes apply at once and save to Noctalia's state file. The media widget
checks every 8 seconds when nothing plays, even if `media_interval` is lower.

Scripts can change a Noctalia setting without opening the panel:

```sh
noctalia msg plugin amriel/amriel:settings all config "bar.main.thickness 40"
```

A script can also call the handler a control calls:

```sh
noctalia msg plugin amriel/amriel:settings all apply "onDockToggle false"
```

## App menu

`Mod+Space` opens an Omarchy-style menu inside Noctalia. The menu scrolls with
the mouse wheel, and every panel fits a 1280x720 screen:

- Search field, and the full list of installed apps. Click one to open it.
- Category filter: All, Internet, Development, Media, Office, Games, System,
  Utilities. It reads the `Categories` field of each desktop file.
- A pin button on every app: pin to the dock, or remove from the dock.
  Scripts can do the same: `noctalia msg plugin amriel/amriel:apps all pin Alacritty`.
- Settings and Keybinds buttons.
- Install a package, remove a package and update the system. These open the
  terminal with pacman and ask for the package name.
- Open a terminal, Files, the browser, and the control center.

## Keys

| Key | Action |
| --- | --- |
| `Mod+Space` | Amriel menu |
| `Mod+D` | Noctalia launcher |
| `Mod+S` | Control center |
| `Mod+V` | Clipboard |
| `Mod+Shift+W` | Wallpaper picker |
| `Mod+Shift+Comma` | Noctalia settings |
| `Mod+Alt+L` | Lock screen |
| `Mod+Shift+Q` | Session menu |
| `Mod+Shift+T` | Toggle dark and light palette |
| `Mod+Shift+S` | Amriel Settings panel |
| `Mod+Alt+Space` | Widget shelf |
| `Mod+Shift+G` | Focus timer start and pause |
| `Mod+Shift+I` | Caffeine on and off |
| `Mod+Shift+C` | Pick a color from the screen |
| `Mod+Shift+P` | Next power profile |
| `Mod+Shift+V` | Float or tile the window |
| `Mod+MouseRight` | Amriel menu |
| `Mod+Slash` | Keybind cheatsheet |
| `Mod+Shift+N` | Night light on and off |
| `Mod+Alt+K` | Next keyboard layout |
| `Mod+Shift+R` | Screenshot a region and annotate |
| `Print` | Screenshot the screen |
| `Mod+Print` | Screenshot the window |
| `Mod+Return` | Terminal (Alacritty) |
| `Mod+Q` | Close window |
| `Mod+M` | Maximize the window to the screen edges |
| `Mod+F` | Maximize the column |
| `Mod+Shift+F` | Fullscreen the window |
| `Mod+Tab`, `Alt+Tab` | Window switcher (bring a window back) |
| `Mod+O` | Overview |

## Keyboard

The main layout is `br-abnt2`, with `us` as the second layout.

- `Alt+Shift` switches between them.
- `Mod+Alt+K`, the `BR`/`US` bar button, or the settings panel also switch.
- Change the layouts in `niri/config.kdl` in the `xkb` block.

## Colours

`[theme]` uses `source = "wallpaper"` with `wallpaper_scheme = "muted"`, so the
palette follows the picture. The settings panel also offers wallpaper vivid and
the built-in Noctalia, Catppuccin, Nord and Gruvbox palettes, plus the Amriel one.

Alacritty imports `~/.config/alacritty/themes/noctalia.toml`, which Noctalia writes,
so the terminal follows the palette. Do not set colours in `alacritty.toml`.

## Glass blur

Niri 26.04 uses Dual-Kawase blur: `blur` in `niri/config.kdl` sets `passes`,
`offset`, `noise` and `saturation`. Noctalia panels run in
`transparency_mode = "glass"`, and the bar and dock are slightly see-through.
The `amriel-blur` script owns the presets: `amriel-blur --current`,
`amriel-blur soft|glass|liquid|off`.

Niri 26.04 has no `liquid-glass` keyword. The presets lift saturation instead:
soft 1.1, glass 1.25, liquid 1.35. The Noctalia surfaces also ask Niri for that
saturation, so the glass keeps the wallpaper colours bright.

Hot corners (top-left and top-right) open the overview. The overview backdrop
is Noctalia's blurred copy of the wallpaper, placed there by the
`noctalia-backdrop` layer rule (see **Overview blur** above).

## Window controls

Niri draws no titlebar, and it has no minimize. Apps that draw their own
titlebar (Firefox, Nautilus and most GTK apps) keep their buttons.

The Amriel menu has a Window group for the focused window: Maximize,
Fullscreen, Float or tile, Next window, and Close window.

Running apps stay in the dock. Click one there to bring its window back, or use
`Mod+Tab` / `Alt+Tab` to pick it from the Noctalia window switcher.

## Dock

The Settings panel has a Dock group:

- Position: bottom, top, left or right.
- Style: Full keeps the dock in place; Dynamic hides it until you point at the
  screen edge.
- Show dock, icon size and background, as before.

## Weather

`[location]` has `auto_locate = true`, so Noctalia gets your approximate position
from your IP address and sends it to Open-Meteo for the forecast. If the city is
wrong, set `auto_locate = false` and `address = "Your City, CC"`.

## Two bars

An old bar can stay in Noctalia's state file and show next to the new `main` bar.
Turn it off with:

```sh
noctalia msg config-set bar.default.enabled false
```

## Repository

```sh
git log --oneline
```
