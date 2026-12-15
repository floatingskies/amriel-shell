# Amriel shell changelog

## 1.9.0

### Added

- **Aero mode** (`amriel-aero on|off|toggle|--current`): a Frutiger Aero look in
  the style of Windows 7 and Vista. It uses the assets of
  [diinki/diinki-aero](https://github.com/diinki/diinki-aero): the Diinki Aero
  GTK theme and the Crystal Diinki icon theme, downloaded once and kept in
  `~/.local/share/amriel/aero-src`.
- The Aero wallpaper is `backgrounds/Aero-Fox.jpeg`, installed to
  `~/.local/share/amriel/wallpapers` like the other Amriel wallpapers.
- Aero styling: sky-blue `Aero` palette, light mode, glass panels, a floating
  glass bar and dock with cyan edges, liquid blur, rounder Niri windows and
  cyan window borders.
- Aero mode toggle in **Amriel Settings → Appearance**, in the Amriel menu
  Tools group and in the `/am` launcher actions.
- `amriel-aero off` restores the saved Noctalia, Niri, wallpaper and GTK values,
  so the previous look comes back exactly.
- The installer copies every palette in `noctalia/palettes/` and the
  `amriel-aero` helper.

### Fixed

- Launcher `/am` actions for blur, corners and Aero mode find the helper in
  `~/.local/bin` even when `PATH` does not include it.

## 1.8.0

### Added

- Amriel plugin settings, edited in **Noctalia Settings → Plugins** or in
  `config.toml` under `[plugin_settings."amriel/amriel"]`: focus length, break
  length, media refresh rate, update check interval and net graph points.
- Amriel Settings now has a **Wallpaper** card that lists the Amriel wallpapers
  and sets the chosen one at once.
- New controls in Amriel Settings: top bar position and auto-hide, dock running
  apps, running dots and hover magnification, and night light warmth.
- `amriel-doctor` checks the wallpaper folder.

### Changed

- The media widget slows down to one check every 8 seconds when nothing plays,
  so it costs less while idle.
- The app menu reads the `Exec` line with real argument parsing and quotes every
  argument. App names with spaces and symbols now start correctly.
- The app menu reloads the app list when it opens after 30 seconds, so newly
  installed apps appear without a plugin reload.
- The installer adds `pacman-contrib` for `checkupdates`, copies the plugin
  translations and resets its own checkout when an update fails.

### Fixed

- **Top bar auto-hide and dock Dynamic now hide completely.** The Niri layer
  rule forced `blur true` on every Noctalia surface, so a hidden bar or dock
  left a blur rectangle on the wallpaper. Noctalia publishes its own blur
  regions, so the rule now only sets `xray false`.
- The dock **Dynamic** style also turns `smart_auto_hide` off and reloads the
  dock, so it slides out with the pointer instead of keeping a fixed layer.
- The bar **Auto-hide** toggle turns `smart_auto_hide` off, so the toggle means
  what it says.
- `niri/config.kdl` no longer hard-codes `/home/float`. The config works for
  any user name. Amriel Settings calls the helper scripts by full path.
- The Focus timer starts fresh with the new length after a focus or break
  length change.

## 1.7.0

### Added

- Five wallpapers ship with the shell, in `backgrounds/`. The installer copies
  them to `~/.local/share/amriel/wallpapers` and sets that folder as the folder
  the wallpaper picker reads.
- `Rain-Summer-Fox.jpeg` is the default wallpaper, so a new install starts
  with an Amriel picture and the palette follows it.

## 1.6.1

### Fixed

- The reset warning in the widget shelf shows only after you click **Reset
  widgets**. Opening the panel, closing it, or changing the bar clears that
  state, so an old question cannot appear again.
- The one-line install no longer gives 404. It used the `main` branch, but the
  repo uses `master`. The README link and the installer default now say
  `master`.

## 1.6.0

### Added

- The widget shelf has drag and drop. Grab the grip on a widget row and drop it
  between two rows to change its place.
- Drop a widget on the Start, Center or End button below the list to move it to
  that zone.
- The arrow buttons still sort widgets, so keyboard and click users keep a way
  to move a widget.

## 1.5.0

### Changed

- The Amriel menu has two small pages: **Quick actions** and **Controls**.
  Quick actions holds the daily items (widgets, settings, keybinds, apps,
  capture and session). Controls holds the switches, window actions and the
  health check. This removes the long two-column wall of buttons.
- The widget shelf uses one zone at a time. Start, Center and End are tabs with
  live counts. Only the active zone is shown, so the panel is short and clear.

### Added

- **Add a widget** is a real button. It opens or hides the add list.
- Click any row in the add list to put that widget in the active zone. The
  small + button still works too.
- **Reset widgets** restores Start, Center and End to the Amriel default. It
  asks for a second click (Confirm reset) and has a Cancel button.
- Each zone has an Add button and each widget shows a short description.
- `noctalia msg plugin amriel/amriel:widgets all reset` resets the shelf from a
  script.

## 1.4.2

### Fixed

- The menu scrolls now. Its root column fills the panel, so the scroll area
  has a real height. Before, the column grew past the panel and the wheel had
  nothing to move.
- The menu is 470 px wide, so labels like "Random wallpaper" are not cut.
- The apps, keybinds, settings and widget panels use the same layout, so their
  lists scroll too.
- The installer now disables and enables the plugin. A plain enable kept the
  old panel sizes from the previous manifest.

## 1.4.1

### Fixed

- The media widget is visible on the bar even when nothing plays. It shows
  "No media" instead of hiding.
- The media widget reads MPRIS through `gdbus` when `playerctl` is not
  installed. Spotify, mpv, browsers and other MPRIS players now appear without
  extra packages.
- The Amriel menu scrolls with the mouse wheel, so every group is reachable.
- All panels fit a 1280x720 screen: menu, widgets and settings are capped at
  620 px, apps at 600 px.

## 1.4.0

### Added

- **Amriel Doctor** (`amriel-doctor`): checks the configs, plugin, running
  shell, overview backdrop and media tools. Prints ok, warn or fail and exits
  non-zero on a hard problem. Also in the Amriel menu and Amriel Settings.
- **Saved focus timer**: the timer now survives a plugin reload and a shell
  restart, and it notifies when a round ended while the shell was closed.
- **Animations toggle** in Amriel Settings.
- Menu items for top bar, dock, health check and random wallpaper.
- Launcher `/am` actions for health check, top bar, dock and random wallpaper.
- `--list` and `--help` on `amriel-blur` and `amriel-corners`.

### Changed

- Amriel Settings now uses tidy cards with icons, scrolls when needed, and can
  run the health check.
- Widget shelf marks the active zone and shows the number of widgets on the bar.
- Keybinds panel shows friendly names for Noctalia and Amriel commands, with
  key chips for faster reading.
- Updates widget counts real package rows, shows `?` when a check fails, and
  keeps the old count while it refreshes.

### Fixed

- **Stability**: `amriel-blur` and `amriel-corners` write atomically, check the
  new config with `niri validate` first, and keep the old file if the check
  fails.
- Media controls now use MPD when the track comes from MPD, even if
  `playerctl` is installed.
- Amriel Settings re-reads its values when they change outside the panel.

## 1.3.0

### Added

- **Widget shelf** (`Mod+Alt+Space`): add, remove, sort and move top bar widgets
  between the Start, Center and End zones. Changes save at once.
- **Focus timer** widget: 25/5 Pomodoro with progress bar, click to start or
  pause, right click to reset, `Mod+Shift+G` to toggle.
- **Updates** widget: counts pending package updates (checkupdates or pacman),
  click to update, right click to check.
- **Net speed** widget: live traffic graph from Noctalia system stats.
- **Daily spark** widget: a small friendly line that changes each day, click to
  copy, right click for another.
- **Amriel Media** widget: reads now playing from MPRIS (Spotify, mpv, VLC,
  browsers), MPD through `mpc` (MangoAMP and other MPD clients), and falls back
  to Noctalia media controls. Click opens the control center, right click plays
  or pauses, scroll changes track.
- **Overview blur**: Noctalia backdrop layer with a blurred copy of the
  wallpaper, placed in Niri's overview backdrop.
- **One-line installer** for Arch and CachyOS. Installs missing packages,
  media bridges and the shell files, with a backup of old files.
- **Arch package**: `PKGBUILD` builds `amriel-shell` and installs
  `amriel-install`. Versioning comes from the `VERSION` file.
- Widget shelf catalog for built-in Noctalia widgets (battery, brightness,
  caffeine, power profile, privacy, active window, spectrum, taskbar, tray,
  clipboard, screenshot and more).
- Launcher `/am` actions: widgets, focus, caffeine, color picker, emoji.
- New Niri binds: `Mod+Alt+Space`, `Mod+Shift+G`, `Mod+Shift+I`,
  `Mod+Shift+C`, `Mod+Shift+P`, `Mod+Shift+V`.
- Laptop lid lock and suspend on `lid-close`.

### Changed

- Amriel menu is now two columns of grouped cards: Shelf, Search, Learn,
  Capture, Triggers, Window, Session.
- Amriel Settings has a Widgets button.
- More control center shortcuts: caffeine.
- Overview typing opens the launcher, and launching an app closes the overview.
- Wallpaper changes use smooth fade, zoom and wipe transitions.
- Default top bar shows the Focus timer, Updates and Net speed widgets.

## 1.2.0

- Amriel menu, widget shelf groundwork, settings panel, keybind cheatsheet.
- Dock position and style, window controls in the menu and corner presets.
