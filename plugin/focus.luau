-- Amriel Focus: a 25/5 Pomodoro timer on the bar.
--   Left click  start or pause
--   Right click reset the current round
--   noctalia msg plugin amriel/amriel:focus all toggle
--   noctalia msg plugin amriel/amriel:focus all reset
-- The timer lives in the plugin state and in focus.json, so it survives a
-- plugin reload and a shell restart.

local FOCUS_MS = 25 * 60 * 1000
local BREAK_MS = 5 * 60 * 1000

local data_dir = noctalia.pluginDataDir()
local state_path = nil
if type(data_dir) == "string" and data_dir ~= "" then
  state_path = data_dir .. "/focus.json"
end

local function duration(mode)
  if mode == "break" then
    return BREAK_MS
  end
  return FOCUS_MS
end

local function read_file()
  if not state_path or not noctalia.fileExists(state_path) then
    return nil
  end
  local text = noctalia.readFile(state_path)
  if type(text) ~= "string" or text == "" then
    return nil
  end
  local value = noctalia.json.decode(text)
  if type(value) ~= "table" then
    return nil
  end
  return value
end

local function write_file(mode, running, remaining, endAt)
  if not state_path then
    return
  end
  local encoded = noctalia.json.encode({
    mode = mode,
    running = running,
    remaining = remaining,
    endAt = endAt,
  })
  if type(encoded) == "string" then
    noctalia.writeFile(state_path, encoded)
  end
end

local function restore()
  if noctalia.state.get("focus.mode") ~= nil then
    return
  end
  local saved = read_file()
  if not saved then
    return
  end
  if saved.mode == "focus" or saved.mode == "break" then
    noctalia.state.set("focus.mode", saved.mode)
  end
  if type(saved.remaining) == "number" and saved.remaining >= 0 then
    noctalia.state.set("focus.remaining", saved.remaining)
  end
  if type(saved.endAt) == "number" then
    noctalia.state.set("focus.endAt", saved.endAt)
  end
  if saved.running == true then
    noctalia.state.set("focus.running", true)
  end
end

local function read()
  local mode = noctalia.state.get("focus.mode")
  if mode ~= "focus" and mode ~= "break" then
    mode = "focus"
  end
  local running = noctalia.state.get("focus.running") == true
  local remaining = noctalia.state.get("focus.remaining")
  if type(remaining) ~= "number" or remaining < 0 then
    remaining = duration(mode)
  end
  local endAt = noctalia.state.get("focus.endAt")
  if type(endAt) ~= "number" then
    endAt = 0
  end
  return mode, running, remaining, endAt
end

local function save(mode, running, remaining, endAt)
  noctalia.state.set("focus.mode", mode)
  noctalia.state.set("focus.running", running)
  noctalia.state.set("focus.remaining", remaining)
  noctalia.state.set("focus.endAt", endAt)
  write_file(mode, running, remaining, endAt)
end

local function fmt(ms)
  local total = math.max(0, math.floor(ms / 1000))
  return string.format("%02d:%02d", math.floor(total / 60), total % 60)
end

local function render()
  local mode, running, remaining, endAt = read()
  local left = remaining
  if running then
    left = math.max(0, endAt - noctalia.nowMs())
  end
  local span = duration(mode)
  local glyph
  if mode == "break" then
    glyph = "coffee"
  elseif running then
    glyph = "flame"
  else
    glyph = "hourglass"
  end

  barWidget.render(ui.row({ gap = 6, align = "center" }, {
    ui.glyph({
      name = glyph,
      size = 14,
      color = running and "primary" or "on_surface_variant",
    }),
    ui.label({
      text = fmt(left),
      fontWeight = "bold",
      color = running and "primary" or "on_surface",
    }),
    ui.progress({
      width = 34,
      height = 4,
      progress = 1 - (left / span),
      fill = "primary",
      track = "outline_variant",
    }),
  }))

  local hint
  if running then
    hint = "click to pause"
  else
    hint = "click to start"
  end
  barWidget.setTooltip({
    { key = (mode == "break" and "Break" or "Focus"), value = fmt(left) },
    { key = "Timer", value = hint .. " · right click resets" },
  })
end

local function finish(mode)
  if mode == "focus" then
    noctalia.notify("Focus done", "Nice work. Take a 5 minute break.")
    save("break", false, BREAK_MS, 0)
  else
    noctalia.notify("Break over", "Ready for the next focus round?")
    save("focus", false, FOCUS_MS, 0)
  end
end

function update()
  local mode, running, remaining, endAt = read()
  if running then
    local left = endAt - noctalia.nowMs()
    if left <= 0 then
      finish(mode)
    else
      remaining = left
    end
  end
  render()
end

function onClick()
  local mode, running, remaining, endAt = read()
  local now = noctalia.nowMs()
  if running then
    running = false
    remaining = math.max(0, endAt - now)
    save(mode, running, remaining, endAt)
  else
    remaining = math.max(remaining, 1000)
    running = true
    endAt = now + remaining
    save(mode, running, remaining, endAt)
  end
  render()
end

function onRightClick()
  local mode = read()
  save(mode, false, duration(mode), 0)
  render()
end

function onIpc(event)
  if event == "toggle" then
    onClick()
  elseif event == "reset" then
    onRightClick()
  end
end

restore()
noctalia.setUpdateInterval(1000)
update()
