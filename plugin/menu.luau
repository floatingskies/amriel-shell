-- Amriel Menu panel: grouped quick actions, drawn by Noctalia.

local function heading(text)
  return ui.label({ text = text, fontSize = 11, color = "primary", fontWeight = "bold" })
end

local function item(label, glyph, command)
  return ui.button({
    key = label,
    text = label,
    glyph = glyph,
    variant = "ghost",
    contentAlign = "start",
    onClick = function()
      panel.close()
      noctalia.runAsync(command)
    end,
  })
end

function onOpen(context)
  panel.render(ui.column({ gap = 10, padding = 14 }, {
    ui.column({ gap = 2 }, {
      ui.label({ text = "Amriel", fontSize = 17, fontWeight = "bold", color = "primary" }),
      ui.label({
        text = "Everything in one place",
        fontSize = 11,
        color = "on_surface_variant",
      }),
    }),

    ui.column({ gap = 2 }, {
      heading("Search"),
      item("Open an app", "search", "noctalia msg panel-toggle launcher"),
      item("Browse all apps", "apps", "noctalia msg panel-toggle amriel/amriel:apps"),
    }),

    ui.column({ gap = 2 }, {
      heading("Looks"),
      item("Settings", "adjustments", "noctalia msg panel-toggle amriel/amriel:settings"),
      item("Keybinds", "keyboard", "noctalia msg panel-toggle amriel/amriel:keys"),
      item("Wallpaper", "wallpaper", "noctalia msg panel-toggle wallpaper"),
      item("Noctalia settings", "settings", "noctalia msg settings-toggle"),
    }),

    ui.column({ gap = 2 }, {
      heading("System"),
      item("Control center", "layout-grid", "noctalia msg panel-toggle control-center"),
      item("Weather", "cloud-sun", "noctalia msg panel-toggle control-center weather"),
      item("Dark / light", "contrast", "noctalia msg theme-mode-toggle"),
      item("Night light", "moon-stars", "noctalia msg nightlight-force-toggle"),
      item("Do not disturb", "bell-off", "noctalia msg notification-dnd-toggle"),
    }),

    ui.column({ gap = 2 }, {
      heading("Window"),
      item("Maximize", "maximize", "niri msg action maximize-window-to-edges"),
      item("Fullscreen", "arrows-maximize", "niri msg action fullscreen-window"),
      item("Float or tile", "app-window", "niri msg action toggle-window-floating"),
      item("Next window", "layout-grid", "noctalia msg window-switcher hold"),
      item("Close window", "x", "niri msg action close-window"),
    }),

    ui.column({ gap = 2 }, {
      heading("Capture"),
      item("Screenshot area", "crop", "noctalia msg screenshot-annotate"),
      item("Screenshot screen", "screenshot", "noctalia msg screenshot-fullscreen"),
    }),

    ui.column({ gap = 2 }, {
      heading("Session"),
      item("Lock", "lock", "noctalia msg session lock"),
      item("Session menu", "logout", "noctalia msg panel-toggle session"),
    }),
  }))
end
