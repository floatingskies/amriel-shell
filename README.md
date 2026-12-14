# Amriel shell

Dotfiles for a Niri + Noctalia desktop, based on three reference screenshots:
a dark mauve setup, a light lavender setup, and a Niri bar layout.

## What is in here

| Path | What it is |
| --- | --- |
| `noctalia/config.toml` | Bar, dock, control center, OSD, lock screen and comfort settings |
| `noctalia/palettes/Amriel.json` | Optional palette with dark and light variants, plus terminal colors |
| `plugin/` | Noctalia plugin: bar button, menu, settings panel and keybind cheatsheet |
| `niri/config.kdl` | Niri config: keybinds, window rules, Dual-Kawase blur, BR-ABNT2 keyboard |
| `settings/amriel-blur` | Command line blur preset switch, used by the settings panel |
| `settings/amriel-corners` | Corner preset switch for the whole shell |
| `screenshots/` | The three reference pictures |
| `install.sh` | Copies everything into place and backs up old files |

The shell UI is a Noctalia plugin written in Luau. Noctalia draws it with its own
theme-aware controls, so there is no GTK app and no extra window toolkit.

## Install

```sh
./install.sh
noctalia msg plugins enable amriel/amriel
noctalia config validate
```

Then log in to Niri, or run `noctalia` in your session. Pick a wallpaper in the
wallpaper picker. No wallpaper ships with this repo.

## Menu, settings and keybinds

One plugin, three panels:

| Panel | Open with |
| --- | --- |
| App menu | `Mod+Space`, or the sparkles button (left click) |
| Amriel menu | `Mod+MouseRight`, or the button (middle click) |
| Amriel Settings | `Mod+Shift+S`, or the button (right click) |
| Keybinds | `Mod+Slash` |

- The menu has settings, keybinds, wallpaper, launcher, control center, weather,
  dark/light, night light, Do Not Disturb, screenshots, lock and session.
- The settings panel covers light mode, palette, bar height and background,
  dock visibility, icon size and background, blur preset and night light.
- The keybind panel reads `niri/config.kdl` and lists every bind in plain words.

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
settings, apps, menu, keybinds, dark/light, blur presets, corner presets,
lock, screenshot and Wi-Fi.

## Amriel menu layout

The menu is grouped into Apps, Looks, System, Capture and Session, with one
heading per group, so each thing has one clear place.

`Mod+Space` and a left click on the bar logo open this menu. The full app list
is one click away, under "Browse all apps".

Scripts can change a setting without opening the panel:

```sh
noctalia msg plugin amriel/amriel:settings all config "bar.main.thickness 40"
```

A script can also call the handler a control calls:

```sh
noctalia msg plugin amriel/amriel:settings all apply "onDockToggle false"
```

## App menu

`Mod+Space` opens an Omarchy-style menu inside Noctalia:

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

Hot corners (top-left and top-right) open the overview, over a dark backdrop.
Niri 26.04 cannot blur the overview backdrop itself; the blur settings apply to
windows and layer surfaces only.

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
