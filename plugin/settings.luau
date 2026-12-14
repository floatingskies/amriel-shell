-- Amriel Settings panel: bar, dock, palette, blur, corners and comfort.
--
-- Every control calls a global handler by name, the form Noctalia documents.
-- Each handler changes the real Noctalia or Niri setting.

local status = ""

local function truthy(value)
  return value == true or value == "true"
end

local function num(path, fallback)
  local value = noctalia.getSetting(path)
  if type(value) == "number" then
    return value
  end
  return fallback
end

local function msg(...)
  noctalia.runAsync({ "noctalia", "msg", ... })
end

local function cmd(...)
  noctalia.runAsync({ ... })
end

local thickness = num("bar.main.thickness", 36)
local barOpacity = num("bar.main.background_opacity", 0.85)
local dockSize = num("dock.icon_size", 42)
local dockOpacity = num("dock.background_opacity", 0.82)
local dockOn = noctalia.getSetting("dock.enabled") ~= false
local dockPositions = { "bottom", "top", "left", "right" }
local dockPosition = tostring(noctalia.getSetting("dock.position") or "bottom")
local dockStyle = noctalia.getSetting("dock.auto_hide") == true and "dynamic" or "full"
local nightOn = noctalia.getSetting("nightlight.enabled") == true
local lightMode = noctalia.getSetting("theme.mode") == "light"

local blurPresets = { "off", "soft", "glass", "liquid" }
local blurIndex = 2

local cornerPresets = { "square", "small", "default", "round" }
local cornerIndex = 1

local palettes = {
  { label = "Wallpaper muted", command = { "wallpaper", "muted" } },
  { label = "Wallpaper vivid", command = { "wallpaper", "m3-content" } },
  { label = "Wallpaper vibrant", command = { "wallpaper", "m3-fruit-salad" } },
  { label = "Amriel palette", command = { "custom", "Amriel" } },
  { label = "Noctalia", command = { "builtin", "Noctalia" } },
  { label = "Catppuccin", command = { "builtin", "Catppuccin" } },
  { label = "Nord", command = { "builtin", "Nord" } },
  { label = "Tokyo Night", command = { "builtin", "Tokyo-Night" } },
  { label = "Gruvbox", command = { "builtin", "Gruvbox" } },
}
local paletteIndex = 0

local function heading(text)
  return ui.label({ text = text, fontSize = 12, color = "primary", fontWeight = "bold" })
end

local function note(text)
  return ui.label({ text = text, fontSize = 11, color = "on_surface_variant" })
end

local function control(label, widget)
  return ui.row({ align = "center", gap = 10 }, {
    ui.label({ text = label, flexGrow = 1 }),
    widget,
  })
end

local function palette_labels()
  local labels = {}
  for _, entry in ipairs(palettes) do
    table.insert(labels, entry.label)
  end
  return labels
end

local render

function dockPosition_index()
  for index, name in ipairs(dockPositions) do
    if name == dockPosition then
      return index - 1
    end
  end
  return 0
end

function onLightToggle(value)
  lightMode = truthy(value)
  msg("theme-mode-set", lightMode and "light" or "dark")
  status = "Theme: " .. (lightMode and "light" or "dark")
  render()
end

function onPalette(value)
  paletteIndex = tonumber(value) or 0
  local entry = palettes[paletteIndex + 1]
  if entry then
    msg("color-scheme-set", entry.command[1], entry.command[2])
    status = "Palette: " .. entry.label
  end
  render()
end

function onBarHeight(value)
  local next = tonumber(value)
  if next == nil or math.floor(next) == math.floor(thickness) then
    return
  end
  thickness = next
  msg("config-set", "bar.main.thickness", tostring(math.floor(thickness)))
  status = "Bar height: " .. math.floor(thickness) .. " px"
  render()
end

function onBarOpacity(value)
  local next = tonumber(value)
  if next == nil or math.floor(next) == math.floor(barOpacity * 100) then
    return
  end
  barOpacity = next / 100
  msg("config-set", "bar.main.background_opacity", string.format("%.2f", barOpacity))
  status = "Bar background: " .. math.floor(barOpacity * 100) .. "%"
  render()
end

function onDockToggle(value)
  dockOn = truthy(value)
  msg("config-set", "dock.enabled", dockOn and "true" or "false")
  status = "Dock: " .. (dockOn and "shown" or "hidden")
  render()
end

function onDockSize(value)
  local next = tonumber(value)
  if next == nil or math.floor(next) == math.floor(dockSize) then
    return
  end
  dockSize = next
  msg("config-set", "dock.icon_size", tostring(math.floor(dockSize)))
  status = "Dock icon size: " .. math.floor(dockSize) .. " px"
  render()
end

function onDockOpacity(value)
  local next = tonumber(value)
  if next == nil or math.floor(next) == math.floor(dockOpacity * 100) then
    return
  end
  dockOpacity = next / 100
  msg("config-set", "dock.background_opacity", string.format("%.2f", dockOpacity))
  status = "Dock background: " .. math.floor(dockOpacity * 100) .. "%"
  render()
end

function onDockPosition(value)
  local index = (tonumber(value) or 0) + 1
  local position = dockPositions[index]
  if position and position ~= dockPosition then
    dockPosition = position
    msg("config-set", "dock.position", '"' .. position .. '"')
    msg("dock-reload")
    status = "Dock position: " .. position
  end
  render()
end

function onDockStyle(value)
  local index = (tonumber(value) or 0) + 1
  local next = index == 2 and "dynamic" or "full"
  if next == dockStyle then
    return
  end
  dockStyle = next
  local auto = dockStyle == "dynamic"
  msg("config-set", "dock.auto_hide", auto and "true" or "false")
  msg("config-set", "dock.reserve_space", auto and "false" or "true")
  msg("dock-reload")
  status = "Dock style: " .. dockStyle
  render()
end

function onBlur(value)
  blurIndex = tonumber(value) or blurIndex
  local name = blurPresets[blurIndex + 1]
  if name then
    cmd("amriel-blur", name)
    status = "Blur: " .. name
  end
  render()
end

function onCorners(value)
  cornerIndex = tonumber(value) or cornerIndex
  local name = cornerPresets[cornerIndex + 1]
  if name then
    cmd("amriel-corners", name)
    status = "Corners: " .. name
  end
  render()
end

function onNightLight(value)
  nightOn = truthy(value)
  msg("config-set", "nightlight.enabled", nightOn and "true" or "false")
  status = "Night light: " .. (nightOn and "on" or "off")
  render()
end

function onKeyboardLayout()
  msg("keyboard-layout-cycle")
  status = "Keyboard layout switched"
  render()
end

function onNoctaliaSettings()
  msg("settings-toggle")
end

function onReload()
  msg("config-reload")
  status = "Shell reloaded"
  render()
end

render = function()
  panel.render(ui.column({ gap = 8, padding = 14 }, {
    ui.label({ text = "Amriel Settings", fontSize = 16, fontWeight = "bold", color = "primary" }),
    note(status ~= "" and status or "Changes apply at once. Noctalia keeps them."),

    heading("Appearance"),
    control("Light mode", ui.toggle({
      checked = lightMode,
      onChange = "onLightToggle",
    })),
    control("Palette", ui.select({
      options = palette_labels(),
      selectedIndex = paletteIndex,
      onChange = "onPalette",
    })),

    heading("Top bar"),
    control("Height", ui.slider({
      min = 26, max = 52, step = 2, value = thickness,
      onChange = "onBarHeight",
      onDragEnd = "onBarHeight",
    })),
    control("Background", ui.slider({
      min = 40, max = 100, step = 5, value = math.floor(barOpacity * 100),
      onChange = "onBarOpacity",
      onDragEnd = "onBarOpacity",
    })),

    heading("Dock"),
    control("Show dock", ui.toggle({
      checked = dockOn,
      onChange = "onDockToggle",
    })),
    control("Position", ui.select({
      options = { "Bottom", "Top", "Left", "Right" },
      selectedIndex = dockPosition_index(),
      onChange = "onDockPosition",
    })),
    control("Style", ui.select({
      options = { "Full", "Dynamic" },
      selectedIndex = dockStyle == "dynamic" and 1 or 0,
      onChange = "onDockStyle",
    })),
    control("Icon size", ui.slider({
      min = 28, max = 64, step = 2, value = dockSize,
      onChange = "onDockSize",
      onDragEnd = "onDockSize",
    })),
    control("Background", ui.slider({
      min = 40, max = 100, step = 5, value = math.floor(dockOpacity * 100),
      onChange = "onDockOpacity",
      onDragEnd = "onDockOpacity",
    })),

    heading("Glass and colour"),
    control("Blur preset", ui.select({
      options = { "Off", "Soft", "Glass", "Liquid glass" },
      selectedIndex = blurIndex,
      onChange = "onBlur",
    })),
    control("Corners", ui.select({
      options = { "Square", "Small", "Default", "Round" },
      selectedIndex = cornerIndex,
      onChange = "onCorners",
    })),

    heading("Comfort"),
    control("Night light", ui.toggle({
      checked = nightOn,
      onChange = "onNightLight",
    })),

    ui.row({ gap = 8 }, {
      ui.button({
        text = "Keyboard layout",
        glyph = "keyboard",
        variant = "secondary",
        onClick = "onKeyboardLayout",
      }),
      ui.button({
        text = "Noctalia settings",
        glyph = "settings",
        variant = "secondary",
        onClick = "onNoctaliaSettings",
      }),
      ui.button({
        text = "Reload",
        glyph = "refresh",
        variant = "secondary",
        onClick = "onReload",
      }),
    }),
  }))
end

-- Read the starting values.
local source = tostring(noctalia.getSetting("theme.source") or "wallpaper")
local scheme = tostring(noctalia.getSetting("theme.wallpaper_scheme") or "muted")
if source == "custom" then
  paletteIndex = 3
elseif source == "builtin" then
  local builtin = tostring(noctalia.getSetting("theme.builtin") or "Noctalia")
  for index, entry in ipairs(palettes) do
    if entry.command[2] == builtin then
      paletteIndex = index - 1
    end
  end
elseif scheme == "m3-content" then
  paletteIndex = 1
elseif scheme == "m3-fruit-salad" then
  paletteIndex = 2
end

-- Power users and scripts can change a setting without opening the panel:
--   noctalia msg plugin amriel/amriel:settings all config "bar.main.thickness 40"
-- They can also call the same handler a control calls:
--   noctalia msg plugin amriel/amriel:settings all apply onDockToggle false
function onIpc(event, payload)
  if type(payload) ~= "string" then
    return
  end

  if event == "apply" then
    local name, value = payload:match("^(%S+)%s*(.*)$")
    local handlers = {
      onLightToggle = onLightToggle,
      onPalette = onPalette,
      onBarHeight = onBarHeight,
      onBarOpacity = onBarOpacity,
      onDockToggle = onDockToggle,
      onDockPosition = onDockPosition,
      onDockStyle = onDockStyle,
      onDockSize = onDockSize,
      onDockOpacity = onDockOpacity,
      onBlur = onBlur,
      onCorners = onCorners,
      onNightLight = onNightLight,
      onKeyboardLayout = onKeyboardLayout,
    }
    local handler = name and handlers[name]
    if type(handler) == "function" then
      handler(value)
    end
    return
  end

  if event ~= "config" then
    return
  end
  local key, value = payload:match("^(%S+)%s+(.+)$")
  if key and value then
    msg("config-set", key, value)
    status = key .. " = " .. value
    render()
  end
end

function onOpen(context)
  render()
end

function onConfigChanged()
  render()
end
