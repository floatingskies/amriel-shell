-- Amriel Keys panel: reads the binds block from the niri config.

local path = noctalia.expandPath("~/.config/niri/config.kdl")
local text = noctalia.readFile(path) or ""

local ACTIONS = {
  ["close-window"] = "Close window",
  ["focus-column-left"] = "Focus left",
  ["focus-column-right"] = "Focus right",
  ["focus-window-down"] = "Focus down",
  ["focus-window-up"] = "Focus up",
  ["move-column-left"] = "Move column left",
  ["move-column-right"] = "Move column right",
  ["move-window-down"] = "Move window down",
  ["move-window-up"] = "Move window up",
  ["switch-preset-column-width"] = "Cycle column width",
  ["maximize-column"] = "Maximize column",
  ["fullscreen-window"] = "Fullscreen",
  ["toggle-window-floating"] = "Float or tile",
  ["maximize-window-to-edges"] = "Maximize to edges",
  ["toggle-overview"] = "Overview",
  ["quit"] = "Quit niri",
  ["screenshot-screen"] = "Screenshot screen",
  ["screenshot-window"] = "Screenshot window",
  ["consume-window-into-column"] = "Consume into column",
  ["expel-window-from-column"] = "Expel from column",
}

-- Friendly names for Noctalia commands, including Amriel plugin actions.
local MESSAGES = {
  ["panel-toggle amriel/amriel:widgets"] = "Widget shelf",
  ["panel-toggle amriel/amriel:menu"] = "Amriel menu",
  ["panel-toggle amriel/amriel:settings"] = "Amriel settings",
  ["panel-toggle amriel/amriel:keys"] = "Keybind list",
  ["panel-toggle amriel/amriel:apps"] = "App menu",
  ["panel-toggle launcher"] = "App launcher",
  ["panel-toggle control-center"] = "Control center",
  ["panel-toggle wallpaper"] = "Wallpaper picker",
  ["panel-toggle session"] = "Session menu",
  ["panel-toggle clipboard"] = "Clipboard",
  ["settings-toggle"] = "Noctalia settings",
  ["theme-mode-toggle"] = "Dark and light",
  ["nightlight-force-toggle"] = "Night light on and off",
  ["keyboard-layout-cycle"] = "Next keyboard layout",
  ["screenshot-annotate"] = "Screenshot an area",
  ["screenshot-fullscreen"] = "Screenshot the screen",
  ["window-switcher hold"] = "Window switcher",
  ["window-switcher hold reverse"] = "Window switcher (reverse)",
  ["plugin amriel/amriel:focus all toggle"] = "Focus timer on and off",
  ["caffeine-toggle"] = "Caffeine on and off",
  ["color-pick"] = "Pick a color from the screen",
  ["power-cycle"] = "Next power profile",
  ["session lock"] = "Lock the screen",
  ["session lock-and-suspend"] = "Lock and suspend",
  ["volume-up"] = "Volume up",
  ["volume-down"] = "Volume down",
  ["volume-mute"] = "Mute volume",
  ["media-toggle"] = "Play or pause",
  ["media-next"] = "Next track",
  ["media-previous"] = "Previous track",
  ["brightness-up"] = "Brightness up",
  ["brightness-down"] = "Brightness down",
  ["wifi-toggle"] = "Wi-Fi on and off",
  ["bluetooth-toggle"] = "Bluetooth on and off",
  ["notification-dnd-toggle"] = "Do not disturb",
  ["wallpaper-random"] = "Random wallpaper",
}

local function sentence(text)
  if text == "" then
    return text
  end
  return text:sub(1, 1):upper() .. text:sub(2)
end

local function readable(body)
  local command = body:match('"(.-)"')
  if command then
    local message = command:match("^noctalia msg (.*)$")
    if message then
      if MESSAGES[message] then
        return MESSAGES[message]
      end
      return sentence((message:gsub("%-", " ")))
    end
    local action = command:match("^niri msg action (.*)$")
    if action then
      return sentence((action:gsub("%-", " ")))
    end
    if command:match("^https?://") then
      return "Open " .. command
    end
    return "Open " .. command
  end
  local action = body:match("^([%w%-]+)")
  if action then
    if ACTIONS[action] then
      return ACTIONS[action]
    end
    local workspace = action:match("focus%-workspace%s+(%d+)")
    if workspace then
      return "Workspace " .. workspace
    end
    local moved = action:match("move%-column%-to%-workspace%s+(%d+)")
    if moved then
      return "Send column to workspace " .. moved
    end
    return sentence((action:gsub("%-", " ")))
  end
  return ""
end

local function read_binds()
  local binds = {}
  local inside = false
  for line in text:gmatch("[^\n]+") do
    if not inside and line:match("^binds%s*{") then
      inside = true
    elseif inside and line:match("^%}") then
      break
    elseif inside then
      local key, body = line:match("^%s+([%w%+]+)%s+{(.*)}%s*$")
      if key then
        table.insert(binds, { key = key, label = readable(body) })
      end
    end
  end
  return binds
end

local binds = read_binds()

local function render()
  local rows = {}
  if #binds == 0 then
    table.insert(rows, ui.label({
      text = "No keybinds found. Check ~/.config/niri/config.kdl.",
      fontSize = 12,
      color = "on_surface_variant",
    }))
  end
  for _, bind in ipairs(binds) do
    table.insert(rows, ui.row({ key = "bind-" .. bind.key, gap = 10, paddingV = 2, align = "center" }, {
      ui.row({
        width = 172,
        paddingH = 8,
        paddingV = 4,
        fill = "surface_container",
        radius = 6,
        border = "outline_variant",
        borderWidth = 1,
        align = "center",
      }, {
        ui.label({ text = bind.key, fontWeight = "bold", fontSize = 12 }),
      }),
      ui.label({
        text = bind.label,
        flexGrow = 1,
        color = "on_surface_variant",
        fontSize = 12,
        maxLines = 1,
      }),
    }))
  end

  panel.render(ui.column({ padding = 14, gap = 10, flexGrow = 1 }, {
    ui.row({ gap = 10, align = "center" }, {
      ui.column({ gap = 0, flexGrow = 1 }, {
        ui.label({ text = "Keybinds", fontSize = 17, fontWeight = "bold", color = "primary" }),
        ui.label({
          text = tostring(#binds) .. " binds from ~/.config/niri/config.kdl",
          fontSize = 11,
          color = "on_surface_variant",
        }),
      }),
      ui.label({ text = "Mod", fontSize = 11, color = "primary", fontWeight = "bold" }),
      ui.glyph({ name = "keyboard", size = 22, color = "primary" }),
    }),
    ui.scroll({ gap = 2, flexGrow = 1 }, rows),
  }))
end

function onOpen(context)
  text = noctalia.readFile(path) or ""
  binds = read_binds()
  render()
end
