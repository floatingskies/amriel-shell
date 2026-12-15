-- Amriel app menu: search, categories, open, pin or remove from the dock,
-- install, remove and update packages, configure.

local query = ""
local category = "All"

local CATEGORIES = {
  { label = "All", match = {} },
  { label = "Internet", match = { "Network", "WebBrowser" } },
  { label = "Development", match = { "Development" } },
  { label = "Media", match = { "AudioVideo", "Audio", "Video", "Graphics" } },
  { label = "Office", match = { "Office" } },
  { label = "Games", match = { "Game" } },
  { label = "System", match = { "System", "Settings" } },
  { label = "Utilities", match = { "Utility" } },
}

local function read_desktop(path, id)
  local text = noctalia.readFile(path)
  if not text then
    return nil
  end

  local name, exec, categories, nodisplay, terminal
  for line in text:gmatch("[^\n]+") do
    local key, value = line:match("^([%w%-]+)%s*=%s*(.+)$")
    if key == "Name" and not name then
      name = value
    elseif key == "Exec" and not exec then
      exec = value
    elseif key == "Categories" and not categories then
      categories = value
    elseif key == "NoDisplay" then
      nodisplay = value == "true"
    elseif key == "Terminal" then
      terminal = value == "true"
    end
  end

  if not name or not exec or nodisplay then
    return nil
  end

  exec = exec:gsub("^%s+", ""):gsub("%s+$", "")
  return { name = name, exec = exec, id = id, categories = categories or "", terminal = terminal }
end

-- Split an Exec line into a real argument list, using the desktop entry rules
-- for single quotes, double quotes and backslash escapes.
local function split_exec(exec)
  local args = {}
  local current = {}
  local quote = nil
  local i = 1
  local len = #exec
  while i <= len do
    local ch = exec:sub(i, i)
    if quote then
      if ch == quote then
        quote = nil
      elseif ch == "\\" and quote == '"' and i < len then
        i = i + 1
        table.insert(current, exec:sub(i, i))
      else
        table.insert(current, ch)
      end
    elseif ch == '"' or ch == "'" then
      quote = ch
    elseif ch == " " or ch == "\t" then
      if #current > 0 then
        table.insert(args, table.concat(current))
        current = {}
      end
    elseif ch == "\\" and i < len then
      i = i + 1
      table.insert(current, exec:sub(i, i))
    else
      table.insert(current, ch)
    end
    i = i + 1
  end
  if #current > 0 then
    table.insert(args, table.concat(current))
  end
  return args
end

-- Drop desktop entry field codes (%f, %F, %u, %U, %i ...), keep a literal %.
local function clean_args(args)
  local clean = {}
  for _, arg in ipairs(args) do
    local value = arg:gsub("%%%%", "\1"):gsub("%%[fFuUdDnNickvm]", ""):gsub("\1", "%%")
    if value ~= "" then
      table.insert(clean, value)
    end
  end
  return clean
end

local function shell_quote(text)
  return "'" .. tostring(text):gsub("'", "'\\''") .. "'"
end

local function load_apps()
  local apps = {}
  local seen = {}
  local dirs = {
    "/usr/share/applications",
    noctalia.expandPath("~/.local/share/applications"),
  }

  for _, dir in ipairs(dirs) do
    local files = noctalia.listDir(dir)
    if files then
      for _, file in ipairs(files) do
        if file:match("%.desktop$") and not seen[file] then
          seen[file] = true
          local app = read_desktop(dir .. "/" .. file, file:gsub("%.desktop$", ""))
          if app then
            table.insert(apps, app)
          end
        end
      end
    end
  end

  table.sort(apps, function(a, b)
    return a.name:lower() < b.name:lower()
  end)
  return apps
end

local apps = load_apps()
local last_load = os.time()

local function pinned_set()
  local set = {}
  local pinned = noctalia.getSetting("dock.pinned")
  if type(pinned) == "table" then
    for _, name in ipairs(pinned) do
      set[tostring(name)] = true
    end
  end
  return set
end

local pinned = pinned_set()

local function save_pinned(set)
  local names = {}
  for name in pairs(set) do
    table.insert(names, name)
  end
  table.sort(names)

  local parts = {}
  for _, name in ipairs(names) do
    table.insert(parts, '"' .. name:gsub('"', '\\"') .. '"')
  end
  noctalia.runAsync({ "noctalia", "msg", "config-set", "dock.pinned", "[" .. table.concat(parts, ",") .. "]" })
end

local function toggle_pin(id)
  if pinned[id] then
    pinned[id] = nil
  else
    pinned[id] = true
  end
  save_pinned(pinned)
end

local function in_category(app, label)
  if label == "All" then
    return true
  end
  for _, entry in ipairs(CATEGORIES) do
    if entry.label == label then
      for _, word in ipairs(entry.match) do
        if app.categories:find(word, 1, true) then
          return true
        end
      end
    end
  end
  return false
end

local function launch(app)
  panel.close()
  local args = clean_args(split_exec(app.exec))
  if #args == 0 then
    return
  end
  local parts = {}
  for _, value in ipairs(args) do
    table.insert(parts, shell_quote(value))
  end
  local joined = table.concat(parts, " ")
  if app.terminal then
    noctalia.runInTerminal(joined)
  else
    -- setsid detaches the app. Quoting keeps spaces and symbols safe.
    noctalia.runAsync({ "sh", "-c", "setsid " .. joined .. " >/dev/null 2>&1 &" })
  end
end

local function category_labels()
  local labels = {}
  for _, entry in ipairs(CATEGORIES) do
    table.insert(labels, entry.label)
  end
  return labels
end

local function category_index()
  for index, entry in ipairs(CATEGORIES) do
    if entry.label == category then
      return index - 1
    end
  end
  return 0
end

local function action(glyph, text, command)
  return ui.button({
    key = "action-" .. text,
    text = text,
    glyph = glyph,
    variant = "ghost",
    contentAlign = "start",
    onClick = function()
      panel.close()
      noctalia.runAsync(command)
    end,
  })
end

local function terminal_action(glyph, text, body)
  return ui.button({
    key = "terminal-" .. text,
    text = text,
    glyph = glyph,
    variant = "ghost",
    contentAlign = "start",
    onClick = function()
      panel.close()
      noctalia.runInTerminal(body)
    end,
  })
end

local function render()
  local rows = {}
  local needle = query:lower()
  local count = 0

  for _, app in ipairs(apps) do
    local matches = needle == "" or app.name:lower():find(needle, 1, true)
    if matches and in_category(app, category) then
      count = count + 1
      if count <= 70 then
        table.insert(rows, ui.row({ gap = 4, align = "center" }, {
          ui.button({
            key = "app-" .. app.id,
            text = app.name,
            glyph = "app-window",
            variant = "ghost",
            contentAlign = "start",
            width = 360,
            onClick = function()
              launch(app)
            end,
          }),
          ui.button({
            key = "pin-" .. app.id,
            glyph = pinned[app.id] and "pin-filled" or "pin",
            variant = "ghost",
            tooltip = pinned[app.id] and "Remove from dock" or "Pin to dock",
            onClick = function()
              toggle_pin(app.id)
              render()
            end,
          }),
        }))
      end
    end
  end

  panel.render(ui.column({ gap = 6, padding = 14, flexGrow = 1 }, {
    ui.label({ text = "Amriel", fontSize = 16, fontWeight = "bold", color = "primary" }),
    ui.input({
      key = "search",
      placeholder = "Search apps",
      value = query,
      onChange = function(text)
        query = text or ""
        render()
      end,
    }),

    ui.row({ gap = 8, align = "center" }, {
      ui.label({ text = "Category", color = "on_surface_variant", fontSize = 12 }),
      ui.select({
        options = category_labels(),
        selectedIndex = category_index(),
        onChange = function(value)
          local index = (tonumber(value) or 0) + 1
          local entry = CATEGORIES[index]
          if entry then
            category = entry.label
            render()
          end
        end,
      }),
      ui.label({ text = tostring(count) .. " apps", fontSize = 11, color = "on_surface_variant" }),
    }),

    ui.scroll({ flexGrow = 1 }, rows),

    ui.row({ gap = 6 }, {
      ui.button({
        key = "settings",
        text = "Settings",
        glyph = "adjustments",
        variant = "secondary",
        onClick = function()
          panel.close()
          noctalia.runAsync({ "noctalia", "msg", "panel-toggle", "amriel/amriel:settings" })
        end,
      }),
      ui.button({
        key = "keys",
        text = "Keybinds",
        glyph = "keyboard",
        variant = "secondary",
        onClick = function()
          panel.close()
          noctalia.runAsync({ "noctalia", "msg", "panel-toggle", "amriel/amriel:keys" })
        end,
      }),
    }),

    ui.label({ text = "System", fontSize = 12, color = "primary", fontWeight = "bold" }),
    terminal_action("package", "Install a package", [[read -rp "Package to install: " p; sudo pacman -S --needed "$p"]]),
    terminal_action("trash", "Remove a package", [[read -rp "Package to remove: " p; sudo pacman -Rns "$p"]]),
    terminal_action("refresh", "Update the system", "sudo pacman -Syu"),
    action("terminal", "Terminal", { "alacritty" }),
    action("folder", "Files", { "nautilus" }),
    action("browser", "Browser", { "firefox" }),
    action("layout-grid", "Control center", { "noctalia", "msg", "panel-toggle", "control-center" }),
  }))
end

function onOpen(context)
  local now = os.time()
  if now - last_load >= 30 then
    apps = load_apps()
    last_load = now
  end
  pinned = pinned_set()
  render()
end

-- Scripts can pin or unpin an app by its desktop id:
--   noctalia msg plugin amriel/amriel:apps all pin Alacritty
function onIpc(event, payload)
  if event == "pin" and type(payload) == "string" then
    toggle_pin(payload)
    render()
  end
end
