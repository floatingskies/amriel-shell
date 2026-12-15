-- Amriel Net: live network speed with a small history graph.
-- Click to open the control center.

local function setting_number(read, fallback)
  if type(noctalia.getConfig) == "function" then
    local ok, value = pcall(read)
    if ok and type(value) == "number" and value > 0 then
      return value
    end
  end
  return fallback
end

local HISTORY = math.max(4, math.floor(setting_number(function()
  return noctalia.getConfig("net_history")
end, 28)))
local history = {}

local function rate(bytes)
  if bytes >= 1048576 then
    return string.format("%.1fM", bytes / 1048576)
  elseif bytes >= 1024 then
    return string.format("%.0fK", bytes / 1024)
  end
  return string.format("%.0fB", bytes)
end

local function render(rx, tx, total, peak, graph)
  barWidget.render(ui.row({ gap = 6, align = "center" }, {
    ui.glyph({ name = "activity", size = 14, color = "primary" }),
    ui.graph({
      values = graph,
      width = 44,
      height = 14,
      color = "primary",
      lineWidth = 1.5,
      fillOpacity = 0.25,
    }),
    ui.label({
      text = rate(total) .. "/s",
      fontSize = 11,
      color = "on_surface_variant",
      width = 48,
    }),
  }))
  barWidget.setTooltip({
    { key = "Down", value = rate(rx) .. "/s" },
    { key = "Up", value = rate(tx) .. "/s" },
    { key = "Peak", value = rate(peak) .. "/s" },
    { key = "Network", value = "click for the control center" },
  })
end

function update()
  local rx, tx = 0, 0
  local stats = noctalia.systemStats()
  if stats and stats.net then
    rx = stats.net.rxBytesPerSec or 0
    tx = stats.net.txBytesPerSec or 0
  end
  local total = rx + tx
  table.insert(history, total)
  if #history > HISTORY then
    table.remove(history, 1)
  end

  local peak = 1
  for _, value in ipairs(history) do
    if value > peak then
      peak = value
    end
  end

  local graph = {}
  for index, value in ipairs(history) do
    graph[index] = value / peak
  end

  render(rx, tx, total, peak, graph)
end

function onClick()
  noctalia.runAsync({ "noctalia", "msg", "panel-toggle", "control-center" })
end

function onRightClick()
  noctalia.runAsync({ "noctalia", "msg", "panel-toggle", "control-center" })
end

noctalia.setUpdateInterval(1000)
update()
