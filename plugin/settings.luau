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

-- Scripts live in ~/.local/bin. Use the full path, so PATH does not matter.
local function tool(name)
  local path = noctalia.expandPath("~/.local/bin/" .. name)
  if noctalia.fileExists(path) then
    return path
  end
  return name
end

local dockPositions = { "bottom", "top", "left", "right" }

local thickness = 36
local barOpacity = 0.85
local dockSize = 42
local dockOpacity = 0.82
local dockOn = true
local dockPosition = "bottom"
local dockStyle = "full"
local nightOn = false
local lightMode = false
local animationOn = true
local barPosition = "top"
local barAutoHide = false
local dockDots = true
local dockRunning = true
local dockMagnify = true
local nightTemp = 3800
local aeroOn = false
local wallpapers = {}
local wallpaperIndex = 0
local currentWallpaper = ""
local currentWallpaperFile = ""
local visible = false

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
  { label = "Aero palette", command = { "custom", "Aero" } },
}
local paletteIndex = 0

local function note(text)
  return ui.label({ text = text, fontSize = 11, color = "on_surface_variant" })
end

local function control(label, widget)
  return ui.row({ align = "center", gap = 10, paddingV = 2 }, {
    ui.label({ text = label, flexGrow = 1, fontSize = 12 }),
    widget,
  })
end

local function card(title, glyph, rows)
  local children = {
    ui.row({ gap = 6, align = "center" }, {
      ui.glyph({ name = glyph, size = 14, color = "primary" }),
      ui.label({ text = title, fontSize = 11, color = "primary", fontWeight = "bold" }),
    }),
  }
  for _, row in ipairs(rows) do
    table.insert(children, row)
  end
  return ui.column({
    gap = 6,
    padding = 10,
    fill = "surface_container",
    radius = 10,
    border = "outline_variant",
    borderWidth = 1,
  }, children)
end

local function palette_labels()
  local labels = {}
  for _, entry in ipairs(palettes) do
    table.insert(labels, entry.label)
  end
  return labels
end

local function dockPosition_index()
  for index, name in ipairs(dockPositions) do
    if name == dockPosition then
      return index - 1
    end
  end
  return 0
end

local function palette_index()
  local source = tostring(noctalia.getSetting("theme.source") or "wallpaper")
  local scheme = tostring(noctalia.getSetting("theme.wallpaper_scheme") or "muted")
  if source == "custom" then
    local custom = tostring(noctalia.getSetting("theme.custom_palette") or "Amriel")
    for index, entry in ipairs(palettes) do
      if entry.command[1] == "custom" and entry.command[2] == custom then
        return index - 1
      end
    end
    return 3
  end
  if source == "builtin" then
    local builtin = tostring(noctalia.getSetting("theme.builtin") or "Noctalia")
    for index, entry in ipairs(palettes) do
      if entry.command[2] == builtin then
        return index - 1
      end
    end
    return 4
  end
  if scheme == "m3-content" then
    return 1
  end
  if scheme == "m3-fruit-salad" then
    return 2
  end
  return 0
end

local function aero_state()
  local text = noctalia.readFile(noctalia.expandPath("~/.local/state/amriel/aero"))
  return type(text) == "string" and text:match("on") ~= nil
end

local load_wallpapers

local function refresh()
  thickness = num("bar.main.thickness", 36)
  barOpacity = num("bar.main.background_opacity", 0.85)
  dockSize = num("dock.icon_size", 42)
  dockOpacity = num("dock.background_opacity", 0.82)
  dockOn = noctalia.getSetting("dock.enabled") ~= false
  dockPosition = tostring(noctalia.getSetting("dock.position") or "bottom")
  dockStyle = (noctalia.getSetting("dock.auto_hide") == true or noctalia.getSetting("dock.smart_auto_hide") == true)
    and "dynamic" or "full"
  nightOn = noctalia.getSetting("nightlight.enabled") == true
  lightMode = noctalia.getSetting("theme.mode") == "light"
  animationOn = noctalia.getSetting("shell.animation.enabled") ~= false
  barPosition = tostring(noctalia.getSetting("bar.main.position") or "top")
  barAutoHide = noctalia.getSetting("bar.main.auto_hide") == true
  dockDots = noctalia.getSetting("dock.show_dots") ~= false
  dockRunning = noctalia.getSetting("dock.show_running") ~= false
  dockMagnify = noctalia.getSetting("dock.magnification") ~= false
  nightTemp = num("nightlight.temperature_night", 3800)
  aeroOn = aero_state()
  paletteIndex = palette_index()
  load_wallpapers()
end

local render

local WALL_DIR = "~/.local/share/amriel/wallpapers"

local function pretty_name(file)
  return (file:gsub("%.[^%.]+$", ""):gsub("[_%-]+", " "))
end

load_wallpapers = function()
  local dir = noctalia.expandPath(WALL_DIR)
  local list = {}
  local found = false
  for _, file in ipairs(noctalia.listDir(dir) or {}) do
    local lower = file:lower()
    if lower:match("%.jpe?g$") or lower:match("%.png$") or lower:match("%.webp$") then
      table.insert(list, { file = file, label = pretty_name(file), path = dir .. "/" .. file })
      if file == currentWallpaperFile then
        found = true
      end
    end
  end
  table.sort(list, function(a, b)
    return a.label:lower() < b.label:lower()
  end)
  -- A wallpaper from another folder stays visible as "Current picture".
  if not found and currentWallpaperFile ~= "" then
    table.insert(list, 1, {
      file = currentWallpaperFile,
      label = "Current picture",
      path = currentWallpaper,
    })
  end
  wallpapers = list
  wallpaperIndex = 0
  for index, entry in ipairs(wallpapers) do
    if entry.file == currentWallpaperFile then
      wallpaperIndex = index - 1
      break
    end
  end
end

local function wallpaper_labels()
  local labels = {}
  for _, entry in ipairs(wallpapers) do
    table.insert(labels, entry.label)
  end
  return labels
end

local function sync_wallpaper()
  noctalia.runAsync({ "noctalia", "msg", "wallpaper-get" }, function(result)
    if not result or not result.stdout then
      return
    end
    local path = result.stdout:match("[^\r\n]+") or ""
    path = path:gsub("^%s+", ""):gsub("%s+$", "")
    local file = path:match("([^/]+)$") or ""
    if path ~= currentWallpaper or file ~= currentWallpaperFile then
      currentWallpaper = path
      currentWallpaperFile = file
      load_wallpapers()
      if visible then
        render()
      end
    end
  end, 4000)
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

function onAero(value)
  aeroOn = truthy(value)
  cmd(tool("amriel-aero"), aeroOn and "on" or "off")
  status = "Aero mode: " .. (aeroOn and "on" or "off") .. " (applying...)"
  render()
end

function onWallpaper(value)
  local index = tonumber(value) or 0
  local entry = wallpapers[index + 1]
  if entry then
    currentWallpaper = entry.path
    currentWallpaperFile = entry.file
    wallpaperIndex = index
    msg("wallpaper-set", entry.path)
    status = "Wallpaper: " .. entry.label
  end
  render()
end

function onBarHeight(value)
  local wanted = tonumber(value)
  if wanted == nil or math.floor(wanted) == math.floor(thickness) then
    return
  end
  thickness = wanted
  msg("config-set", "bar.main.thickness", tostring(math.floor(thickness)))
  status = "Bar height: " .. math.floor(thickness) .. " px"
  render()
end

function onBarOpacity(value)
  local wanted = tonumber(value)
  if wanted == nil or math.floor(wanted) == math.floor(barOpacity * 100) then
    return
  end
  barOpacity = wanted / 100
  msg("config-set", "bar.main.background_opacity", string.format("%.2f", barOpacity))
  status = "Bar background: " .. math.floor(barOpacity * 100) .. "%"
  render()
end

function onBarPosition(value)
  local index = (tonumber(value) or 0) + 1
  local position = index == 2 and "bottom" or "top"
  if position ~= barPosition then
    barPosition = position
    msg("config-set", "bar.main.position", '"' .. position .. '"')
    status = "Bar position: " .. position
  end
  render()
end

function onBarAutoHide(value)
  barAutoHide = truthy(value)
  msg("config-set", "bar.main.auto_hide", barAutoHide and "true" or "false")
  msg("config-set", "bar.main.smart_auto_hide", "false")
  -- Auto-hide on an overlay (no gap): the bar retracts with no reserved strip.
  msg("config-set", "bar.main.reserve_space", barAutoHide and "false" or "true")
  status = "Bar auto-hide: " .. (barAutoHide and "on" or "off")
  render()
end

function onDockToggle(value)
  dockOn = truthy(value)
  msg("config-set", "dock.enabled", dockOn and "true" or "false")
  -- A new dock.saved settings.toml value only shows after a dock reload.
  msg("dock-reload")
  status = "Dock: " .. (dockOn and "shown" or "hidden")
  render()
end

function onDockSize(value)
  local wanted = tonumber(value)
  if wanted == nil or math.floor(wanted) == math.floor(dockSize) then
    return
  end
  dockSize = wanted
  msg("config-set", "dock.icon_size", tostring(math.floor(dockSize)))
  status = "Dock icon size: " .. math.floor(dockSize) .. " px"
  render()
end

function onDockOpacity(value)
  local wanted = tonumber(value)
  if wanted == nil or math.floor(wanted) == math.floor(dockOpacity * 100) then
    return
  end
  dockOpacity = wanted / 100
  msg("config-set", "dock.background_opacity", string.format("%.2f", dockOpacity))
  status = "Dock background: " .. math.floor(dockOpacity * 100) .. "%"
  render()
end

function onDockRunning(value)
  dockRunning = truthy(value)
  msg("config-set", "dock.show_running", dockRunning and "true" or "false")
  status = "Dock running apps: " .. (dockRunning and "shown" or "hidden")
  render()
end

function onDockDots(value)
  dockDots = truthy(value)
  msg("config-set", "dock.show_dots", dockDots and "true" or "false")
  status = "Dock running dots: " .. (dockDots and "on" or "off")
  render()
end

function onDockMagnify(value)
  dockMagnify = truthy(value)
  msg("config-set", "dock.magnification", dockMagnify and "true" or "false")
  status = "Dock magnification: " .. (dockMagnify and "on" or "off")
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
  local style = index == 2 and "dynamic" or "full"
  if style == dockStyle then
    return
  end
  dockStyle = style
  local auto = dockStyle == "dynamic"
  -- Dynamic is pointer auto-hide. Smart auto-hide wins over it if both are on,
  -- so turn smart off and keep the bar gap only while the dock is hidden.
  msg("config-set", "dock.auto_hide", auto and "true" or "false")
  msg("config-set", "dock.smart_auto_hide", "false")
  msg("config-set", "dock.reserve_space", auto and "false" or "true")
  msg("dock-reload")
  status = "Dock style: " .. dockStyle
  render()
end

function onBlur(value)
  blurIndex = tonumber(value) or blurIndex
  local name = blurPresets[blurIndex + 1]
  if name then
    cmd(tool("amriel-blur"), name)
    status = "Blur: " .. name
  end
  render()
end

function onCorners(value)
  cornerIndex = tonumber(value) or cornerIndex
  local name = cornerPresets[cornerIndex + 1]
  if name then
    cmd(tool("amriel-corners"), name)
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

function onNightTemp(value)
  local wanted = tonumber(value)
  if wanted == nil or math.floor(wanted) == math.floor(nightTemp) then
    return
  end
  nightTemp = wanted
  msg("config-set", "nightlight.temperature_night", tostring(math.floor(nightTemp)))
  status = "Night light temperature: " .. math.floor(nightTemp) .. " K"
  render()
end

function onAnimations(value)
  animationOn = truthy(value)
  msg("config-set", "shell.animation.enabled", animationOn and "true" or "false")
  status = "Animations: " .. (animationOn and "on" or "off")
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

function onWidgets()
  msg("panel-toggle", "amriel/amriel:widgets")
end

function onDoctor()
  noctalia.runInTerminal("amriel-doctor; printf '\\nPress Enter to close...'; read -r _")
end

function onReload()
  msg("config-reload")
  status = "Shell reloaded"
  render()
end

render = function()
  local body = {
    card("Appearance", "palette", {
      control("Light mode", ui.toggle({
        checked = lightMode,
        onChange = "onLightToggle",
      })),
      control("Palette", ui.select({
        options = palette_labels(),
        selectedIndex = paletteIndex,
        onChange = "onPalette",
      })),
      control("Animations", ui.toggle({
        checked = animationOn,
        onChange = "onAnimations",
      })),
      control("Aero mode", ui.toggle({
        checked = aeroOn,
        onChange = "onAero",
      })),
      note("Frutiger Aero: glass, sky-blue palette, diinki-aero theme, icons and wallpaper."),
    }),

    card("Wallpaper", "wallpaper", (function()
      if #wallpapers == 0 then
        return { note("No wallpapers in ~/.local/share/amriel/wallpapers") }
      end
      return {
        control("Picture", ui.select({
          options = wallpaper_labels(),
          selectedIndex = math.max(0, wallpaperIndex),
          onChange = "onWallpaper",
        })),
        note("Changes the wallpaper and the palette that follows it."),
      }
    end)()),

    card("Top bar", "layout-navbar", {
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
      control("Position", ui.select({
        options = { "Top", "Bottom" },
        selectedIndex = barPosition == "bottom" and 1 or 0,
        onChange = "onBarPosition",
      })),
      control("Auto-hide", ui.toggle({
        checked = barAutoHide,
        onChange = "onBarAutoHide",
      })),
    }),

    card("Dock", "apps", {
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
      control("Show running apps", ui.toggle({
        checked = dockRunning,
        onChange = "onDockRunning",
      })),
      control("Running dots", ui.toggle({
        checked = dockDots,
        onChange = "onDockDots",
      })),
      control("Magnify on hover", ui.toggle({
        checked = dockMagnify,
        onChange = "onDockMagnify",
      })),
    }),

    card("Glass and colour", "droplet", {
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
    }),

    card("Comfort", "moon-stars", {
      control("Night light", ui.toggle({
        checked = nightOn,
        onChange = "onNightLight",
      })),
      control("Night warmth", ui.slider({
        min = 2500, max = 5000, step = 100, value = nightTemp,
        onChange = "onNightTemp",
        onDragEnd = "onNightTemp",
      })),
      note("Lower kelvin is warmer. 3800 K matches the config."),
    }),
  }

  panel.render(ui.column({ gap = 10, padding = 14, flexGrow = 1 }, {
    ui.row({ gap = 10, align = "center" }, {
      ui.column({ gap = 0, flexGrow = 1 }, {
        ui.label({ text = "Amriel Settings", fontSize = 17, fontWeight = "bold", color = "primary" }),
        ui.label({
          text = status ~= "" and status or "Changes apply at once. Noctalia keeps them.",
          fontSize = 11,
          color = status ~= "" and "primary" or "on_surface_variant",
        }),
      }),
      ui.glyph({ name = "adjustments", size = 22, color = "primary" }),
    }),

    ui.scroll({ gap = 8, flexGrow = 1 }, body),

    ui.row({ gap = 6, align = "center" }, {
      ui.button({
        key = "widgets",
        text = "Widgets",
        glyph = "layout-dashboard",
        controlSize = "sm",
        variant = "secondary",
        onClick = "onWidgets",
      }),
      ui.button({
        key = "health",
        text = "Health",
        glyph = "stethoscope",
        controlSize = "sm",
        variant = "secondary",
        onClick = "onDoctor",
      }),
      ui.spacer({ flexGrow = 1 }),
      ui.button({
        key = "layout",
        glyph = "keyboard",
        controlSize = "sm",
        variant = "secondary",
        tooltip = "Next keyboard layout",
        onClick = "onKeyboardLayout",
      }),
      ui.button({
        key = "noctalia",
        glyph = "settings",
        controlSize = "sm",
        variant = "secondary",
        tooltip = "Noctalia settings",
        onClick = "onNoctaliaSettings",
      }),
      ui.button({
        key = "reload",
        glyph = "refresh",
        controlSize = "sm",
        variant = "secondary",
        tooltip = "Reload the shell",
        onClick = "onReload",
      }),
    }),
  }))
end

refresh()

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
      onAero = onAero,
      onWallpaper = onWallpaper,
      onBarHeight = onBarHeight,
      onBarOpacity = onBarOpacity,
      onBarPosition = onBarPosition,
      onBarAutoHide = onBarAutoHide,
      onDockToggle = onDockToggle,
      onDockPosition = onDockPosition,
      onDockStyle = onDockStyle,
      onDockSize = onDockSize,
      onDockOpacity = onDockOpacity,
      onDockRunning = onDockRunning,
      onDockDots = onDockDots,
      onDockMagnify = onDockMagnify,
      onBlur = onBlur,
      onCorners = onCorners,
      onNightLight = onNightLight,
      onNightTemp = onNightTemp,
      onAnimations = onAnimations,
      onKeyboardLayout = onKeyboardLayout,
      onWidgets = onWidgets,
      onDoctor = onDoctor,
      onNoctaliaSettings = onNoctaliaSettings,
      onReload = onReload,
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
  visible = true
  refresh()
  sync_wallpaper()
  render()
end

function onClose()
  visible = false
end

function onConfigChanged()
  refresh()
  render()
end
