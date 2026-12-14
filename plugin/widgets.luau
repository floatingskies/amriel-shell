-- Amriel Widgets panel: a shelf for the top bar.
-- Pick a zone, add or sort widgets, or put the bar back to the Amriel default.
-- Changes are saved to bar.main.start, bar.main.center and bar.main.end.

local ZONES = { "start", "center", "end" }
local ZONE_LABEL = { start = "Start", center = "Center", ["end"] = "End" }

-- One drag type for every widget on the shelf. A drop carries the widget name.
local DRAG_TYPE = "amriel-widget"

-- Names match [widget.<name>] in config.toml or a bare type name.
local CATALOG = {
  { name = "amriel", label = "Amriel", glyph = "sparkles", desc = "Menu button" },
  { name = "launcher", label = "Launcher", glyph = "search", desc = "Open the app launcher" },
  { name = "workspaces", label = "Workspaces", glyph = "layout-grid", desc = "Switch workspace" },
  { name = "active_window", label = "Active window", glyph = "app-window", desc = "Focused window title" },
  { name = "taskbar", label = "Taskbar", glyph = "layout-navbar", desc = "Running and pinned apps" },
  { name = "clock", label = "Clock", glyph = "clock", desc = "Time and date" },
  { name = "weather", label = "Weather", glyph = "cloud-sun", desc = "Forecast and temperature" },
  { name = "media", label = "Media", glyph = "music", desc = "Now playing: Spotify, mpv, MPD, YouTube" },
  { name = "audio_visualizer", label = "Spectrum", glyph = "wave-sine", desc = "Live audio bars" },
  { name = "focus", label = "Focus timer", glyph = "flame", desc = "Pomodoro 25/5 timer" },
  { name = "updates", label = "Updates", glyph = "package", desc = "Pending package updates" },
  { name = "net", label = "Net speed", glyph = "activity", desc = "Live traffic graph" },
  { name = "spark", label = "Daily spark", glyph = "star", desc = "A small line each day" },
  { name = "sysmon-cpu", label = "CPU usage", glyph = "cpu", desc = "Processor load" },
  { name = "sysmon-temp", label = "CPU temp", glyph = "temperature", desc = "Processor heat" },
  { name = "battery", label = "Battery", glyph = "battery", desc = "Charge and state" },
  { name = "brightness", label = "Brightness", glyph = "sun", desc = "Screen brightness" },
  { name = "caffeine", label = "Caffeine", glyph = "coffee", desc = "Block idle and sleep" },
  { name = "nightlight", label = "Night light", glyph = "moon-stars", desc = "Warm screen light" },
  { name = "theme_mode", label = "Dark / light", glyph = "contrast", desc = "Toggle theme mode" },
  { name = "volume", label = "Volume", glyph = "volume", desc = "Output volume" },
  { name = "network", label = "Network", glyph = "wifi", desc = "Wi-Fi and wired state" },
  { name = "bluetooth", label = "Bluetooth", glyph = "bluetooth", desc = "Adapter and devices" },
  { name = "power_profile", label = "Power profile", glyph = "plug", desc = "Performance and battery" },
  { name = "privacy", label = "Privacy", glyph = "eye", desc = "Mic, camera and capture" },
  { name = "keyboard_layout", label = "Layout", glyph = "keyboard", desc = "BR or US layout" },
  { name = "lock_keys", label = "Lock keys", glyph = "lock", desc = "Caps, Num and Scroll" },
  { name = "tray", label = "System tray", glyph = "inbox", desc = "Tray icons" },
  { name = "notifications", label = "Notifications", glyph = "bell", desc = "Unread, with DND" },
  { name = "clipboard", label = "Clipboard", glyph = "clipboard", desc = "Clipboard history" },
  { name = "screenshot", label = "Screenshot", glyph = "camera", desc = "Capture from the bar" },
  { name = "control-center", label = "Control center", glyph = "adjustments", desc = "Quick settings" },
  { name = "settings", label = "Settings", glyph = "settings", desc = "Noctalia settings" },
  { name = "wallpaper", label = "Wallpaper", glyph = "wallpaper", desc = "Wallpaper picker" },
  { name = "session", label = "Session", glyph = "logout", desc = "Lock, logout, reboot" },
}

local DEFAULT = {
  start = { "amriel", "weather", "media" },
  center = { "workspaces", "focus" },
  ["end"] = {
    "updates", "net", "tray", "network", "bluetooth", "volume",
    "keyboard_layout", "clock", "theme_mode", "notifications", "session",
  },
}

local by_name = {}
for _, entry in ipairs(CATALOG) do
  by_name[entry.name] = entry
end

local lanes = { start = {}, center = {}, ["end"] = {} }
local activeZone = "end"
local addOpen = false
local resetArmed = false
local query = ""
local status = ""

local function entry_for(name)
  if by_name[name] then
    return by_name[name]
  end
  return { name = name, label = name, glyph = "puzzle", desc = "Custom widget" }
end

local function total()
  return #lanes.start + #lanes.center + #lanes["end"]
end

local function load()
  for _, zone in ipairs(ZONES) do
    local list = noctalia.getSetting("bar.main." .. zone)
    lanes[zone] = {}
    if type(list) == "table" then
      for _, name in ipairs(list) do
        table.insert(lanes[zone], tostring(name))
      end
    end
  end
end

local function save(zone)
  local parts = {}
  for _, name in ipairs(lanes[zone]) do
    table.insert(parts, '"' .. name:gsub('"', '\\"') .. '"')
  end
  noctalia.runAsync({
    "noctalia", "msg", "config-set", "bar.main." .. zone,
    "[" .. table.concat(parts, ",") .. "]",
  })
end

local function find(name)
  for _, zone in ipairs(ZONES) do
    for index, item in ipairs(lanes[zone]) do
      if item == name then
        return zone, index
      end
    end
  end
  return nil, nil
end

local function move(zone, index, delta)
  local list = lanes[zone]
  local other = index + delta
  if other < 1 or other > #list then
    return
  end
  list[index], list[other] = list[other], list[index]
  save(zone)
  resetArmed = false
  render()
end

local function remove(name)
  local zone, index = find(name)
  if not zone then
    return
  end
  table.remove(lanes[zone], index)
  save(zone)
  status = "Removed " .. entry_for(name).label
  resetArmed = false
  render()
end

local function add(name)
  local zone = find(name)
  if zone then
    status = entry_for(name).label .. " is already on the bar"
    resetArmed = false
    render()
    return
  end
  table.insert(lanes[activeZone], name)
  save(activeZone)
  status = "Added " .. entry_for(name).label .. " to " .. ZONE_LABEL[activeZone]
  resetArmed = false
  render()
end

local function drop(payload, value)
  -- value looks like "before|start|clock" or "zone|end|".
  local place, zone, anchor = string.match(value, "^(%a+)|(%a+)|(.*)$")
  if not place or not zone or not lanes[zone] then
    return
  end
  local from_zone, from_index = find(payload)
  if not from_zone then
    return
  end
  if from_zone == zone and place == "before" and anchor == payload then
    return
  end
  table.remove(lanes[from_zone], from_index)
  local list = lanes[zone]
  local target = #list + 1
  if place == "before" then
    for index, item in ipairs(list) do
      if item == anchor then
        target = index
        break
      end
    end
  end
  table.insert(list, target, payload)
  if from_zone ~= zone then
    save(from_zone)
  end
  save(zone)
  activeZone = zone
  status = entry_for(payload).label
    .. (from_zone == zone
      and (" moved to position " .. tostring(target))
      or (" moved to " .. ZONE_LABEL[zone] .. ", position " .. tostring(target)))
  resetArmed = false
  render()
end

local function move_zone(name)
  local zone, index = find(name)
  if not zone then
    return
  end
  local next_zone
  for i, item in ipairs(ZONES) do
    if item == zone then
      next_zone = ZONES[(i % #ZONES) + 1]
    end
  end
  table.remove(lanes[zone], index)
  table.insert(lanes[next_zone], name)
  save(zone)
  save(next_zone)
  status = entry_for(name).label .. " moved to " .. ZONE_LABEL[next_zone]
  resetArmed = false
  render()
end

local function reset_now()
  for _, zone in ipairs(ZONES) do
    lanes[zone] = {}
    for _, name in ipairs(DEFAULT[zone]) do
      table.insert(lanes[zone], name)
    end
    save(zone)
  end
  activeZone = "end"
  addOpen = true
  resetArmed = false
  status = "Widgets reset to the Amriel default"
  render()
end

local function heading(text)
  return ui.label({ text = text, fontSize = 11, color = "primary", fontWeight = "bold" })
end

local function zone_tabs()
  local buttons = {}
  for _, zone in ipairs(ZONES) do
    table.insert(buttons, ui.button({
      key = "zone-tab-" .. zone,
      text = ZONE_LABEL[zone] .. "  " .. tostring(#lanes[zone]),
      controlSize = "sm",
      variant = activeZone == zone and "primary" or "secondary",
      flexGrow = 1,
      onClick = function()
        activeZone = zone
        resetArmed = false
        status = ""
        render()
      end,
    }))
  end
  return ui.row({ gap = 6, align = "center" }, buttons)
end

local function widget_row(zone, index, name)
  local entry = entry_for(name)
  local last = #lanes[zone]
  return ui.row({ key = zone .. "-" .. name, gap = 4, align = "center" }, {
    ui.dragSource({
      key = "grip-" .. zone .. "-" .. name,
      dragType = DRAG_TYPE,
      payload = name,
      previewAncestor = 1,
      liftFromLayout = true,
      width = 24,
      height = 28,
      align = "center",
      justify = "center",
      tooltip = "Drag to reorder, or drop on another zone",
    }, {
      ui.glyph({ name = "grip-vertical", size = 15, color = "on_surface_variant" }),
    }),
    ui.glyph({ name = entry.glyph, size = 15, color = "primary" }),
    ui.column({ gap = 0, flexGrow = 1 }, {
      ui.label({ text = entry.label, maxLines = 1 }),
      ui.label({ text = entry.desc, fontSize = 10, color = "on_surface_variant", maxLines = 1 }),
    }),
    ui.button({
      key = "up-" .. zone .. "-" .. name,
      glyph = "arrow-up",
      controlSize = "sm",
      variant = "ghost",
      enabled = index > 1,
      tooltip = "Move left",
      onClick = function()
        move(zone, index, -1)
      end,
    }),
    ui.button({
      key = "down-" .. zone .. "-" .. name,
      glyph = "arrow-down",
      controlSize = "sm",
      variant = "ghost",
      enabled = index < last,
      tooltip = "Move right",
      onClick = function()
        move(zone, index, 1)
      end,
    }),
    ui.button({
      key = "zone-" .. zone .. "-" .. name,
      glyph = "switch-horizontal",
      controlSize = "sm",
      variant = "ghost",
      tooltip = "Move to the next zone",
      onClick = function()
        move_zone(name)
      end,
    }),
    ui.button({
      key = "remove-" .. zone .. "-" .. name,
      glyph = "trash",
      controlSize = "sm",
      variant = "ghost",
      tooltip = "Remove from the bar",
      onClick = function()
        remove(name)
      end,
    }),
  })
end

-- A thin line between rows. It grows while a widget is over it.
local function insert_zone(zone, place, anchor)
  return ui.dropZone({
    key = "gap-" .. zone .. "-" .. place .. "-" .. (anchor ~= "" and anchor or "tail"),
    accepts = { DRAG_TYPE },
    value = place .. "|" .. zone .. "|" .. anchor,
    onDrop = drop,
    height = 4,
    expandOnDrag = true,
    hitSlop = 18,
    fill = "primary/0.15",
    radius = 2,
  })
end

local function zone_list(zone)
  local list = lanes[zone]
  local items = {}
  for index, name in ipairs(list) do
    table.insert(items, insert_zone(zone, "before", name))
    table.insert(items, widget_row(zone, index, name))
  end
  if #list > 0 then
    table.insert(items, insert_zone(zone, "end", ""))
  else
    table.insert(items, ui.label({
      text = "This zone is empty. Drop a widget here, or press Add.",
      fontSize = 11,
      color = "on_surface_variant",
    }))
  end
  return ui.dropZone({
    key = "list-" .. zone,
    accepts = { DRAG_TYPE },
    value = "zone|" .. zone .. "|",
    onDrop = drop,
    direction = "column",
    gap = 4,
    minHeight = 44,
    paddingV = 2,
  }, items)
end

local function zone_targets()
  local items = {
    ui.label({ text = "Drop on a zone:", fontSize = 10, color = "on_surface_variant" }),
  }
  for _, zone in ipairs(ZONES) do
    table.insert(items, ui.dropZone({
      key = "dropzone-" .. zone,
      accepts = { DRAG_TYPE },
      value = "zone|" .. zone .. "|",
      onDrop = drop,
      direction = "column",
      align = "center",
      justify = "center",
      flexGrow = 1,
      minHeight = 26,
      paddingV = 4,
      radius = 8,
      fill = "surface_container_high",
    }, {
      ui.label({
        text = ZONE_LABEL[zone] .. "  " .. tostring(#lanes[zone]),
        fontSize = 11,
        textAlign = "center",
        color = activeZone == zone and "primary" or "on_surface",
        fontWeight = "bold",
      }),
    }))
  end
  return ui.row({ gap = 6, align = "center" }, items)
end

local function zone_card(zone)
  return ui.column({
    gap = 6,
    padding = 10,
    fill = "surface_container",
    radius = 10,
    border = "primary",
    borderWidth = 1,
  }, {
    ui.row({ gap = 8, align = "center" }, {
      ui.glyph({
        name = zone == "start" and "align-left" or (zone == "center" and "align-center" or "align-right"),
        size = 15,
        color = "primary",
      }),
      ui.label({ text = ZONE_LABEL[zone], fontWeight = "bold", flexGrow = 1 }),
      ui.label({ text = tostring(#lanes[zone]) .. " here", fontSize = 11, color = "on_surface_variant" }),
      ui.button({
        key = "add-here-" .. zone,
        text = "Add",
        glyph = "plus",
        controlSize = "sm",
        variant = "primary",
        onClick = function()
          activeZone = zone
          addOpen = true
          status = "Pick a widget from the list above"
          render()
        end,
      }),
    }),
    zone_list(zone),
    zone_targets(),
  })
end

local function available_rows()
  local needle = query:lower()
  local rows = {}
  local count = 0

  for _, entry in ipairs(CATALOG) do
    if not find(entry.name) then
      local matches = needle == ""
        or entry.label:lower():find(needle, 1, true)
        or entry.desc:lower():find(needle, 1, true)
      if matches then
        count = count + 1
        table.insert(rows, ui.row({
          key = "pick-" .. entry.name,
          gap = 8,
          align = "center",
          onClick = function()
            add(entry.name)
          end,
        }, {
          ui.glyph({ name = entry.glyph, size = 15, color = "on_surface_variant" }),
          ui.column({ gap = 0, flexGrow = 1 }, {
            ui.label({ text = entry.label, fontWeight = "medium" }),
            ui.label({ text = entry.desc, fontSize = 10, color = "on_surface_variant", maxLines = 1 }),
          }),
          ui.button({
            key = "add-" .. entry.name,
            glyph = "plus",
            controlSize = "sm",
            variant = "secondary",
            tooltip = "Add to " .. ZONE_LABEL[activeZone],
            onClick = function()
              add(entry.name)
            end,
          }),
        }))
      end
    end
  end

  if count == 0 then
    table.insert(rows, ui.label({
      text = needle == "" and "Every widget is already on the bar." or "No widget matches your search.",
      fontSize = 11,
      color = "on_surface_variant",
    }))
  end

  return rows, count
end

local function add_section()
  local rows = {
    ui.row({ gap = 8, align = "center" }, {
      ui.button({
        key = "add-toggle",
        text = addOpen and "Hide add list" or "Add a widget",
        glyph = addOpen and "chevron-up" or "plus",
        variant = "primary",
        contentAlign = "start",
        flexGrow = 1,
        onClick = function()
          addOpen = not addOpen
          resetArmed = false
          render()
        end,
      }),
      ui.label({
        text = "to " .. ZONE_LABEL[activeZone],
        fontSize = 11,
        color = "primary",
        fontWeight = "bold",
      }),
    }),
  }

  if addOpen then
    local available, count = available_rows()
    table.insert(rows, ui.input({
      key = "widget-search",
      placeholder = "Find a widget",
      value = query,
      controlSize = "sm",
      onChange = function(text)
        query = text or ""
        render()
      end,
    }))
    table.insert(rows, ui.row({ gap = 6, align = "center" }, {
      heading("Available"),
      ui.label({ text = tostring(count) .. " widgets", fontSize = 11, color = "on_surface_variant", flexGrow = 1 }),
      ui.label({ text = "Click a row to add", fontSize = 10, color = "on_surface_variant" }),
    }))
    for _, row in ipairs(available) do
      table.insert(rows, row)
    end
  end

  return ui.column({ gap = 6 }, rows)
end

local function reset_prompt()
  if not resetArmed then
    return ""
  end
  return "Reset puts every widget back in its default zone. Click Confirm reset or Cancel."
end

local function footer()
  local items = {}
  if resetArmed then
    table.insert(items, ui.button({
      key = "reset-confirm",
      text = "Confirm reset",
      glyph = "alert-triangle",
      controlSize = "sm",
      variant = "destructive",
      onClick = function()
        reset_now()
      end,
    }))
    table.insert(items, ui.button({
      key = "reset-cancel",
      text = "Cancel",
      controlSize = "sm",
      variant = "ghost",
      onClick = function()
        resetArmed = false
        status = ""
        render()
      end,
    }))
  else
    table.insert(items, ui.button({
      key = "reset-bar",
      text = "Reset widgets",
      glyph = "refresh",
      controlSize = "sm",
      variant = "secondary",
      tooltip = "Restore Start, Center and End to the Amriel default",
      onClick = function()
        resetArmed = true
        status = ""
        render()
      end,
    }))
  end
  table.insert(items, ui.spacer({ flexGrow = 1 }))
  table.insert(items, ui.button({
    key = "bar-settings",
    text = "Settings",
    glyph = "adjustments",
    controlSize = "sm",
    variant = "secondary",
    onClick = function()
      panel.close()
      noctalia.runAsync({ "noctalia", "msg", "panel-toggle", "amriel/amriel:settings" })
    end,
  }))
  table.insert(items, ui.button({
    key = "done",
    text = "Done",
    glyph = "check",
    controlSize = "sm",
    variant = "primary",
    onClick = function()
      panel.close()
    end,
  }))
  return ui.row({ gap = 6, align = "center" }, items)
end

function render()
  local prompt = reset_prompt()
  local note = prompt ~= "" and prompt or status
  panel.render(ui.column({ gap = 10, padding = 14, flexGrow = 1 }, {
    ui.row({ gap = 10, align = "center" }, {
      ui.column({ gap = 0, flexGrow = 1 }, {
        ui.label({ text = "Widget shelf", fontSize = 17, fontWeight = "bold", color = "primary" }),
        ui.label({
          text = "Drag the grip to move a widget. The arrows still work.",
          fontSize = 11,
          color = "on_surface_variant",
        }),
      }),
      ui.column({ gap = 0, align = "end" }, {
        ui.label({
          text = tostring(total()) .. " on the bar",
          fontSize = 11,
          color = "primary",
          fontWeight = "bold",
        }),
        ui.label({ text = "noctalia", fontSize = 10, color = "on_surface_variant" }),
      }),
      ui.glyph({ name = "layout-dashboard", size = 22, color = "primary" }),
    }),

    zone_tabs(),

    ui.label({
      text = note ~= "" and note or "Changes apply at once. Noctalia keeps them.",
      fontSize = 11,
      color = note ~= "" and "primary" or "on_surface_variant",
    }),

    ui.scroll({ gap = 10, flexGrow = 1 }, {
      add_section(),
      ui.separator({ spacing = 2 }),
      zone_card(activeZone),
    }),

    footer(),
  }))
end

function onOpen(context)
  load()
  status = ""
  resetArmed = false
  render()
end

function onClose()
  resetArmed = false
  status = ""
end

function onConfigChanged()
  load()
  -- A saved change closes any open reset question, so it never shows by itself.
  resetArmed = false
  render()
end

-- Scripts can add, remove or reset widgets:
--   noctalia msg plugin amriel/amriel:widgets all add focus
--   noctalia msg plugin amriel/amriel:widgets all remove weather
--   noctalia msg plugin amriel/amriel:widgets all reset
function onIpc(event, payload)
  load()
  if event == "reset" then
    reset_now()
    return
  end
  if type(payload) ~= "string" or payload == "" then
    return
  end
  if event == "add" then
    add(payload)
  elseif event == "remove" then
    remove(payload)
  end
end
