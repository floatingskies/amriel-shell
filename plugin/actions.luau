-- Amriel quick actions for the Noctalia launcher.
-- Type /am and a word: widgets, settings, apps, keys, dark, focus, caffeine, lock, shot, wifi.

-- Run an Amriel helper from ~/.local/bin even when PATH does not include it.
local function local_tool(name, argument)
  return { "sh", "-c", 'a="$HOME/.local/bin/' .. name .. '"; [ -x "$a" ] || a=' .. name .. '; exec "$a" ' .. argument }
end

local actions = {
  { id = "widgets", title = "Amriel Widget Shelf", glyph = "layout-dashboard",
    run = { "noctalia", "msg", "panel-toggle", "amriel/amriel:widgets" } },
  { id = "settings", title = "Amriel Settings", glyph = "adjustments",
    run = { "noctalia", "msg", "panel-toggle", "amriel/amriel:settings" } },
  { id = "apps", title = "Amriel Apps", glyph = "apps",
    run = { "noctalia", "msg", "panel-toggle", "amriel/amriel:apps" } },
  { id = "menu", title = "Amriel Menu", glyph = "sparkles",
    run = { "noctalia", "msg", "panel-toggle", "amriel/amriel:menu" } },
  { id = "keys", title = "Keybinds", glyph = "keyboard",
    run = { "noctalia", "msg", "panel-toggle", "amriel/amriel:keys" } },
  { id = "dark", title = "Toggle dark and light", glyph = "contrast",
    run = { "noctalia", "msg", "theme-mode-toggle" } },
  { id = "focus", title = "Focus timer start and pause", glyph = "flame",
    run = { "noctalia", "msg", "plugin", "amriel/amriel:focus", "all", "toggle" } },
  { id = "caffeine", title = "Caffeine on and off", glyph = "coffee",
    run = { "noctalia", "msg", "caffeine-toggle" } },
  { id = "color", title = "Pick a color from the screen", glyph = "color-picker",
    run = { "noctalia", "msg", "color-pick" } },
  { id = "doctor", title = "Amriel health check", glyph = "stethoscope", terminal = true,
    command = "amriel-doctor; printf '\\nPress Enter to close...'; read -r _" },
  { id = "bar", title = "Top bar on and off", glyph = "layout-navbar",
    run = { "noctalia", "msg", "bar-toggle" } },
  { id = "dock", title = "Dock on and off", glyph = "apps",
    run = { "noctalia", "msg", "dock-toggle" } },
  { id = "wallpaper-random", title = "Random wallpaper", glyph = "wallpaper",
    run = { "noctalia", "msg", "wallpaper-random" } },
  { id = "emoji", title = "Emoji picker", glyph = "mood-smile",
    run = { "noctalia", "msg", "panel-open", "launcher", "/emoji" } },
  { id = "lock", title = "Lock the screen", glyph = "lock",
    run = { "noctalia", "msg", "session", "lock" } },
  { id = "shot", title = "Screenshot a region", glyph = "crop",
    run = { "noctalia", "msg", "screenshot-annotate" } },
  { id = "blur-off", title = "Blur: off", glyph = "blur-off",
    run = local_tool("amriel-blur", "off") },
  { id = "blur-soft", title = "Blur: soft", glyph = "blur",
    run = local_tool("amriel-blur", "soft") },
  { id = "blur-glass", title = "Blur: glass", glyph = "blur",
    run = local_tool("amriel-blur", "glass") },
  { id = "blur-liquid", title = "Blur: liquid glass", glyph = "droplet",
    run = local_tool("amriel-blur", "liquid") },
  { id = "corners-square", title = "Corners: square", glyph = "square",
    run = local_tool("amriel-corners", "square") },
  { id = "corners-small", title = "Corners: small", glyph = "square",
    run = local_tool("amriel-corners", "small") },
  { id = "corners-default", title = "Corners: default", glyph = "square",
    run = local_tool("amriel-corners", "default") },
  { id = "aero", title = "Aero mode on and off", glyph = "droplet",
    run = local_tool("amriel-aero", "toggle") },
  { id = "wifi", title = "Wi-Fi on and off", glyph = "wifi",
    run = { "noctalia", "msg", "wifi-toggle" } },
}

function onQuery(text)
  local results = {}
  local needle = (text or ""):lower()
  for _, action in ipairs(actions) do
    if needle == "" or action.title:lower():find(needle, 1, true) then
      table.insert(results, { id = action.id, title = action.title, glyph = action.glyph })
    end
  end
  launcher.setResults(text, results)
end

function onActivate(id)
  for _, action in ipairs(actions) do
    if action.id == id then
      if action.terminal and action.command then
        noctalia.runInTerminal(action.command)
      else
        noctalia.runAsync(action.run)
      end
      return
    end
  end
end
