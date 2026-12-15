-- Amriel Menu panel: two small pages of cards, drawn by Noctalia.
-- Page 1: the things used every day. Page 2: system switches and windows.

local page = "main"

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
    controlSize = "sm",
    onClick = function()
      panel.close()
      noctalia.runAsync(command)
    end,
  })
end

local function terminal_item(label, glyph, body)
  return ui.button({
    key = label,
    text = label,
    glyph = glyph,
    variant = "ghost",
    contentAlign = "start",
    controlSize = "sm",
    onClick = function()
      panel.close()
      noctalia.runInTerminal(body)
    end,
  })
end

local function group(title, glyph, items)
  local rows = {
    ui.row({ gap = 6, align = "center" }, {
      ui.glyph({ name = glyph, size = 13, color = "primary" }),
      heading(title),
    }),
  }
  for _, it in ipairs(items) do
    table.insert(rows, item(it[1], it[2], it[3]))
  end
  return ui.column({
    gap = 1,
    padding = 8,
    fill = "surface_container",
    radius = 10,
    border = "outline_variant",
    borderWidth = 1,
  }, rows)
end

local function main_page()
  local shelf = group("Shelf", "layout-dashboard", {
    { "Widgets", "layout-dashboard", "noctalia msg panel-toggle amriel/amriel:widgets" },
    { "Settings", "adjustments", "noctalia msg panel-toggle amriel/amriel:settings" },
    { "Keybinds", "keyboard", "noctalia msg panel-toggle amriel/amriel:keys" },
  })

  local apps = group("Apps", "apps", {
    { "Open an app", "search", "noctalia msg panel-toggle launcher" },
    { "Browse all apps", "apps", "noctalia msg panel-toggle amriel/amriel:apps" },
    { "Emoji picker", "mood-smile", "noctalia msg panel-open launcher /emoji" },
  })

  local capture = group("Capture", "camera", {
    { "Screenshot area", "crop", "noctalia msg screenshot-annotate" },
    { "Screenshot screen", "screenshot", "noctalia msg screenshot-fullscreen" },
  })

  local session = group("Session", "logout", {
    { "Lock", "lock", "noctalia msg session lock" },
    { "Session menu", "logout", "noctalia msg panel-toggle session" },
  })

  return ui.row({ gap = 8, align = "start" }, {
    ui.column({ gap = 8, flexGrow = 1 }, { shelf, apps }),
    ui.column({ gap = 8, flexGrow = 1 }, { capture, session }),
  })
end

local function controls_page()
  local system = group("System", "adjustments", {
    { "Control center", "layout-grid", "noctalia msg panel-toggle control-center" },
    { "Top bar", "layout-navbar", "noctalia msg bar-toggle" },
    { "Dock", "apps", "noctalia msg dock-toggle" },
    { "Dark / light", "contrast", "noctalia msg theme-mode-toggle" },
    { "Night light", "moon-stars", "noctalia msg nightlight-force-toggle" },
    { "Do not disturb", "bell-off", "noctalia msg notification-dnd-toggle" },
  })

  local tools = group("Tools", "bolt", {
    { "Weather", "cloud-sun", "noctalia msg panel-toggle control-center weather" },
    { "Caffeine", "coffee", "noctalia msg caffeine-toggle" },
    { "Focus timer", "flame", "noctalia msg plugin amriel/amriel:focus all toggle" },
    { "Aero mode on and off", "droplet", "$HOME/.local/bin/amriel-aero toggle" },
    { "Color picker", "color-picker", "noctalia msg color-pick" },
    { "Clipboard", "clipboard", "noctalia msg panel-toggle clipboard" },
    { "Random wallpaper", "wallpaper", "noctalia msg wallpaper-random" },
  })

  local window = group("Window", "app-window", {
    { "Maximize", "maximize", "niri msg action maximize-window-to-edges" },
    { "Fullscreen", "arrows-maximize", "niri msg action fullscreen-window" },
    { "Float or tile", "app-window", "niri msg action toggle-window-floating" },
    { "Next window", "layout-grid", "noctalia msg window-switcher hold" },
    { "Close window", "x", "niri msg action close-window" },
  })

  local learn = group("Learn", "book", {
    { "Niri manual", "book", { "xdg-open", "https://github.com/YaLTeR/niri/wiki/Configuration:-Introduction" } },
    { "Noctalia docs", "book-2", { "xdg-open", "https://docs.noctalia.dev" } },
  })
  table.insert(learn.children, terminal_item("Health check", "stethoscope", "amriel-doctor; printf '\\nPress Enter to close...'; read -r _"))

  return ui.row({ gap = 8, align = "start" }, {
    ui.column({ gap = 8, flexGrow = 1 }, { system, tools }),
    ui.column({ gap = 8, flexGrow = 1 }, { window, learn }),
  })
end

local function render()
  local isMain = page == "main"
  panel.render(ui.column({ gap = 8, padding = 12, flexGrow = 1 }, {
    ui.row({ gap = 10, align = "center" }, {
      ui.glyph({ name = "sparkles", size = 22, color = "primary" }),
      ui.column({ gap = 0, flexGrow = 1 }, {
        ui.label({ text = "Amriel", fontSize = 17, fontWeight = "bold", color = "primary" }),
        ui.label({
          text = isMain and "Everyday actions" or "System switches and windows",
          fontSize = 11,
          color = "on_surface_variant",
        }),
      }),
    }),

    ui.row({ gap = 6, align = "center" }, {
      ui.button({
        key = "tab-main",
        text = "Quick actions",
        glyph = "sparkles",
        controlSize = "sm",
        flexGrow = 1,
        variant = isMain and "primary" or "secondary",
        onClick = function()
          page = "main"
          render()
        end,
      }),
      ui.button({
        key = "tab-controls",
        text = "Controls",
        glyph = "adjustments",
        controlSize = "sm",
        flexGrow = 1,
        variant = isMain and "secondary" or "primary",
        onClick = function()
          page = "controls"
          render()
        end,
      }),
    }),

    ui.scroll({ gap = 8, flexGrow = 1, align = "stretch" }, {
      isMain and main_page() or controls_page(),
    }),
  }))
end

function onOpen(context)
  page = "main"
  render()
end
