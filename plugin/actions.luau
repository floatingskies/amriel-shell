-- Amriel quick actions for the Noctalia launcher.
-- Type /am and a word: settings, apps, keys, dark, blur, lock, shot, wifi.

local actions = {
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
  { id = "lock", title = "Lock the screen", glyph = "lock",
    run = { "noctalia", "msg", "session", "lock" } },
  { id = "shot", title = "Screenshot a region", glyph = "crop",
    run = { "noctalia", "msg", "screenshot-annotate" } },
  { id = "blur-off", title = "Blur: off", glyph = "blur-off",
    run = { "amriel-blur", "off" } },
  { id = "blur-soft", title = "Blur: soft", glyph = "blur",
    run = { "amriel-blur", "soft" } },
  { id = "blur-glass", title = "Blur: glass", glyph = "blur",
    run = { "amriel-blur", "glass" } },
  { id = "blur-liquid", title = "Blur: liquid glass", glyph = "droplet",
    run = { "amriel-blur", "liquid" } },
  { id = "corners-square", title = "Corners: square", glyph = "square",
    run = { "amriel-corners", "square" } },
  { id = "corners-small", title = "Corners: small", glyph = "square",
    run = { "amriel-corners", "small" } },
  { id = "corners-default", title = "Corners: default", glyph = "square",
    run = { "amriel-corners", "default" } },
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
      noctalia.runAsync(action.run)
      return
    end
  end
end
