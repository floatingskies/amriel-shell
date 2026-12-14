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
  ["toggle-overview"] = "Overview",
  ["quit"] = "Quit niri",
  ["screenshot-screen"] = "Screenshot screen",
  ["screenshot-window"] = "Screenshot window",
  ["consume-window-into-column"] = "Consume into column",
  ["expel-window-from-column"] = "Expel from column",
}

local function readable(body)
  local command = body:match('"(.-)"')
  if command then
    local label = command:match("noctalia msg (.*)")
    if label then
      return label:gsub("%-", " ")
    end
    return command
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
    return action:gsub("%-", " ")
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
  for _, bind in ipairs(binds) do
    table.insert(rows, ui.row({ gap = 12, paddingV = 4, align = "center" }, {
      ui.label({ text = bind.key, width = 158, fontWeight = "bold" }),
      ui.label({ text = bind.label, flexGrow = 1, color = "on_surface_variant" }),
    }))
  end

  panel.render(ui.column({ padding = 14, gap = 10 }, {
    ui.label({ text = "Keybinds", fontSize = 16, fontWeight = "bold", color = "primary" }),
    ui.label({
      text = tostring(#binds) .. " binds from ~/.config/niri/config.kdl",
      fontSize = 12,
      color = "on_surface_variant",
    }),
    ui.scroll({}, rows),
  }))
end

function onOpen(context)
  render()
end
