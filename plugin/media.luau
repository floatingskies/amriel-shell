-- Amriel Media: now playing from any player it can reach.
--   MPRIS: Spotify, mpv (mpv-mpris), VLC, Audacious, browsers
--   MPD:   MangoAMP, ncmpc, rmpc and other MPD clients through mpc
--   Fallback: Noctalia's own MPRIS media controls
-- playerctl is used when present, gdbus (always on Arch) when it is not.
-- Left click opens the control center. Right click plays or pauses.
-- Scroll up and down moves to the previous and next track.
--   noctalia msg plugin amriel/amriel:media all toggle
--   noctalia msg plugin amriel/amriel:media all next
--   noctalia msg plugin amriel/amriel:media all previous

local SEP = "\t"
local FORMAT = "{{playerName}}\t{{status}}\t{{artist}}\t{{title}}"
local EMPTY = { source = "none", player = "", status = "Stopped", artist = "", title = "" }

-- Read a declared plugin setting. Falls back to the default on old shells.
local function setting_number(read, fallback)
  if type(noctalia.getConfig) == "function" then
    local ok, value = pcall(read)
    if ok and type(value) == "number" and value > 0 then
      return value
    end
  end
  return fallback
end

local POLL_SECONDS = math.max(1, math.floor(setting_number(function()
  return noctalia.getConfig("media_interval")
end, 2)))
-- With nothing playing, look every 8 seconds to keep idle cost low.
local IDLE_TICKS = math.max(1, math.floor(8 / POLL_SECONDS))
local ticks = 0

local has_playerctl = noctalia.commandExists("playerctl")
local has_gdbus = noctalia.commandExists("gdbus")
local has_mpc = noctalia.commandExists("mpc")

local active = EMPTY
local seq = 0

local function trim(text)
  return (tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function split(line, sep)
  local fields = {}
  local start = 1
  while true do
    local index = line:find(sep, start, true)
    if not index then
      table.insert(fields, line:sub(start))
      break
    end
    table.insert(fields, line:sub(start, index - 1))
    start = index + #sep
  end
  return fields
end

local function render()
  if active.source == "none" or (active.title == "" and active.artist == "") then
    barWidget.setVisible(true)
    barWidget.render(ui.row({ gap = 6, align = "center" }, {
      ui.glyph({ name = "music", size = 14, color = "on_surface_variant" }),
      ui.label({ text = "No media", fontSize = 11, color = "on_surface_variant" }),
    }))
    local hint = "click for the control center"
    if not has_playerctl and not has_gdbus then
      hint = "install playerctl to read MPRIS players"
    end
    barWidget.setTooltip({
      { key = "Media", value = "Nothing is playing" },
      { key = "Hint", value = hint },
    })
    return
  end

  local playing = active.status == "Playing"
  local text
  if active.artist ~= "" and active.title ~= "" then
    text = active.artist .. " — " .. active.title
  elseif active.title ~= "" then
    text = active.title
  else
    text = active.artist
  end

  barWidget.setVisible(true)
  barWidget.render(ui.row({ gap = 6, align = "center" }, {
    ui.glyph({
      name = playing and "music" or "player-pause",
      size = 14,
      color = playing and "primary" or "on_surface_variant",
    }),
    ui.label({
      text = text,
      maxWidth = 190,
      maxLines = 1,
      color = playing and "on_surface" or "on_surface_variant",
    }),
  }))

  local source
  if active.source == "mpd" then
    source = "MPD"
  elseif active.player ~= "" then
    source = active.player:gsub("^org%.mpris%.MediaPlayer2%.", "")
  else
    source = "MPRIS"
  end
  barWidget.setTooltip({
    { key = playing and "Playing" or "Paused", value = source },
    { key = "Track", value = text },
    { key = "Controls", value = "right click play/pause · scroll track" },
  })
end

local function finish(my_seq, state)
  if my_seq ~= seq then
    return
  end
  active = state
  render()
end

local function poll_mpc(my_seq)
  noctalia.runAsync({ "mpc", "status" }, function(result)
    if result and result.exitCode == 0 and result.stdout and result.stdout ~= "" then
      local lines = {}
      for line in result.stdout:gmatch("[^\r\n]+") do
        table.insert(lines, line)
      end
      local title = trim(lines[1])
      local state_line = lines[2] or ""
      local status = "Stopped"
      if state_line:find("%[playing%]") then
        status = "Playing"
      elseif state_line:find("%[paused%]") then
        status = "Paused"
      end
      if title ~= "" and status ~= "Stopped" then
        finish(my_seq, {
          source = "mpd",
          player = "mpd",
          status = status,
          artist = "",
          title = title,
        })
        return
      end
    end
    finish(my_seq, EMPTY)
  end, 5000)
end

-- Read one MPRIS player with gdbus. No playerctl needed.
local function gdbus_state(my_seq, names, index, best)
  if my_seq ~= seq then
    return
  end
  if index > #names then
    if best then
      finish(my_seq, best)
    elseif has_mpc then
      poll_mpc(my_seq)
    else
      finish(my_seq, EMPTY)
    end
    return
  end

  local bus = names[index]
  noctalia.runAsync({
    "gdbus", "call", "--session", "--dest", bus, "--object-path", "/org/mpris/MediaPlayer2",
    "--method", "org.freedesktop.DBus.Properties.GetAll", "org.mpris.MediaPlayer2.Player",
  }, function(result)
    if my_seq ~= seq then
      return
    end
    local state = nil
    if result and result.exitCode == 0 and result.stdout then
      local output = result.stdout
      local status_raw = output:match("'PlaybackStatus':%s*<([^>]*)>")
      local status = status_raw and status_raw:match("'([^']*)'")
      if status == "Playing" or status == "Paused" then
        local title = output:match("'xesam:title':%s*<'([^']*)'>") or ""
        local artist = output:match("'xesam:artist':%s*<%s*[^%[]*%[%s*'([^']*)'")
          or output:match("'xesam:artist':%s*<'([^']*)'>")
          or ""
        if title ~= "" or artist ~= "" then
          state = {
            source = "mpris",
            player = bus,
            status = status,
            artist = trim(artist),
            title = trim(title),
          }
        end
      end
    end

    if state and state.status == "Playing" then
      finish(my_seq, state)
      return
    end
    if state and not best then
      best = state
    end
    gdbus_state(my_seq, names, index + 1, best)
  end, 4000)
end

local function poll_gdbus(my_seq)
  noctalia.runAsync({
    "gdbus", "call", "--session", "--dest", "org.freedesktop.DBus",
    "--object-path", "/org/freedesktop/DBus", "--method", "org.freedesktop.DBus.ListNames",
  }, function(result)
    if my_seq ~= seq then
      return
    end
    local names = {}
    if result and result.exitCode == 0 and result.stdout then
      for name in result.stdout:gmatch("'(org%.mpris%.MediaPlayer2%.[^']+)'") do
        table.insert(names, name)
      end
    end
    if #names == 0 then
      if has_mpc then
        poll_mpc(my_seq)
      else
        finish(my_seq, EMPTY)
      end
      return
    end
    gdbus_state(my_seq, names, 1, nil)
  end, 4000)
end

local function poll()
  seq = seq + 1
  local my_seq = seq

  if has_playerctl then
    noctalia.runAsync({ "playerctl", "-a", "metadata", "--format", FORMAT }, function(result)
      local chosen
      if result and result.stdout then
        for line in result.stdout:gmatch("[^\r\n]+") do
          local fields = split(line, SEP)
          local status = trim(fields[2])
          local state = {
            source = "mpris",
            player = trim(fields[1]),
            status = status,
            artist = trim(fields[3]),
            title = trim(fields[4]),
          }
          if state.title ~= "" or state.artist ~= "" then
            if status == "Playing" then
              chosen = state
              break
            elseif status == "Paused" and not chosen then
              chosen = state
            end
          end
        end
      end
      if chosen then
        finish(my_seq, chosen)
      elseif has_gdbus then
        poll_gdbus(my_seq)
      elseif has_mpc then
        poll_mpc(my_seq)
      else
        finish(my_seq, EMPTY)
      end
    end, 5000)
    return
  end

  if has_gdbus then
    poll_gdbus(my_seq)
    return
  end
  if has_mpc then
    poll_mpc(my_seq)
    return
  end
  finish(my_seq, EMPTY)
end

local function control_mpc(action)
  local verb = "toggle"
  if action == "next" then
    verb = "next"
  elseif action == "previous" then
    verb = "prev"
  end
  noctalia.runAsync({ "mpc", verb }, function()
    poll()
  end, 5000)
end

local function control_mpris(action)
  local verb
  if action == "toggle" then
    verb = "play-pause"
  elseif action == "next" then
    verb = "next"
  else
    verb = "previous"
  end

  if has_playerctl then
    local cmd = { "playerctl" }
    if active.player ~= "" then
      table.insert(cmd, "--player=" .. active.player)
    end
    table.insert(cmd, verb)
    noctalia.runAsync(cmd, function()
      poll()
    end, 5000)
    return
  end

  if has_gdbus then
    local method = "PlayPause"
    if action == "next" then
      method = "Next"
    elseif action == "previous" then
      method = "Previous"
    end
    noctalia.runAsync({
      "gdbus", "call", "--session", "--dest", active.player,
      "--object-path", "/org/mpris/MediaPlayer2",
      "--method", "org.mpris.MediaPlayer2.Player." .. method,
    }, function()
      poll()
    end, 5000)
    return
  end

  noctalia.runAsync({ "noctalia", "msg", "media", action }, function()
    poll()
  end, 5000)
end

local function control(action)
  if active.source == "mpd" and has_mpc then
    control_mpc(action)
  elseif active.source == "mpris" and active.player ~= "" then
    control_mpris(action)
  elseif has_playerctl then
    control_mpris(action)
  elseif has_mpc then
    control_mpc(action)
  else
    noctalia.runAsync({ "noctalia", "msg", "media", action }, function()
      poll()
    end, 5000)
  end
end

function update()
  ticks = ticks + 1
  local every = active.source == "none" and IDLE_TICKS or 1
  if ticks % every == 0 then
    poll()
  end
end

function onClick()
  noctalia.runAsync({ "noctalia", "msg", "panel-toggle", "control-center" })
end

function onRightClick()
  control("toggle")
end

function onScroll(axis, steps)
  if not steps or steps == 0 then
    return
  end
  if steps < 0 then
    control("previous")
  else
    control("next")
  end
end

function onIpc(event)
  if event == "toggle" or event == "next" or event == "previous" then
    ticks = 0
    control(event)
  elseif event == "refresh" then
    ticks = 0
    poll()
  end
end

render()
noctalia.setUpdateInterval(POLL_SECONDS * 1000)
poll()
