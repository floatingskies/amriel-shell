-- Amriel Updates: count of pending package updates, like Omarchy's update module.
--   Left click  open a terminal and update the system
--   Right click check again now
--   noctalia msg plugin amriel/amriel:updates all check

local count = 0
local checking = false
local checked = false
local failed = false

local function setting_number(read, fallback)
  if type(noctalia.getConfig) == "function" then
    local ok, value = pcall(read)
    if ok and type(value) == "number" and value > 0 then
      return value
    end
  end
  return fallback
end

local CHECK_MINUTES = math.max(1, math.floor(setting_number(function()
  return noctalia.getConfig("updates_minutes")
end, 30)))

local function count_rows(stdout)
  local total = 0
  for line in tostring(stdout or ""):gmatch("[^\r\n]+") do
    -- pacman and checkupdates print "name old -> new".
    if line:find("%->") then
      total = total + 1
    end
  end
  return total
end

local function render()
  local label
  local glyph
  local color
  if failed then
    label = "?"
    glyph = "alert-triangle"
    color = "error"
  elseif checking and not checked then
    label = "…"
    glyph = "refresh"
    color = "on_surface_variant"
  elseif count > 0 then
    label = tostring(count)
    glyph = "arrow-big-up-lines"
    color = "tertiary"
  else
    label = "ok"
    glyph = "circle-check"
    color = "on_surface_variant"
  end

  barWidget.render(ui.row({ gap = 5, align = "center" }, {
    ui.glyph({ name = glyph, size = 14, color = color }),
    ui.label({ text = label, fontWeight = "bold", color = color }),
  }))

  if failed then
    barWidget.setTooltip({
      { key = "Updates", value = "Could not check for updates" },
      { key = "Check", value = "right click to try again" },
    })
  elseif checking then
    barWidget.setTooltip("Checking for updates…")
  elseif count > 0 then
    barWidget.setTooltip({
      { key = "Updates", value = tostring(count) .. " packages ready" },
      { key = "Install", value = "click to update · right click to check" },
    })
  else
    barWidget.setTooltip({
      { key = "Updates", value = "System is up to date" },
      { key = "Check", value = "right click to check again" },
    })
  end
end

local function check()
  if checking then
    return
  end
  checking = true
  failed = false
  render()

  local use_checkupdates = noctalia.commandExists("checkupdates")
  local cmd
  if use_checkupdates then
    cmd = { "checkupdates" }
  else
    cmd = { "pacman", "-Qu" }
  end

  noctalia.runAsync(cmd, function(result)
    checking = false
    checked = true
    if not result then
      failed = true
      render()
      return
    end
    local code = result.exitCode or 0
    if use_checkupdates and code == 2 then
      -- checkupdates uses exit 2 when there is nothing to update.
      count = 0
      failed = false
    elseif code == 0 or code == 1 then
      -- pacman -Qu exits 1 when no package needs an update.
      count = count_rows(result.stdout)
      failed = false
    else
      failed = true
    end
    render()
  end, 45000)
end

function update()
  check()
end

function onClick()
  noctalia.runInTerminal("sudo pacman -Syu")
end

function onRightClick()
  checked = false
  check()
end

function onIpc(event)
  if event == "check" then
    checked = false
    check()
  end
end

noctalia.setUpdateInterval(CHECK_MINUTES * 60 * 1000)
render()
check()
