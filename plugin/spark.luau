-- Amriel Spark: one small friendly line for the day.
--   Left click  copy the line
--   Right click next line
--   noctalia msg plugin amriel/amriel:spark all next

local SPARKS = {
  { glyph = "sparkles", short = "spark", text = "Small steps still move the mountain." },
  { glyph = "coffee", short = "brew", text = "A full cup and one clear task." },
  { glyph = "sun", short = "shine", text = "Start with the sun. The rest can wait a minute." },
  { glyph = "feather", short = "breathe", text = "Three slow breaths, then the next thing." },
  { glyph = "star", short = "star", text = "You do not need to be perfect. You need to begin." },
  { glyph = "leaf", short = "grow", text = "Tidy desk, tidy head." },
  { glyph = "flame", short = "burn", text = "One task at a time is fast." },
  { glyph = "moon-stars", short = "rest", text = "Rest is part of the work." },
  { glyph = "heart", short = "kind", text = "Be kind to the person at the keyboard." },
  { glyph = "bolt", short = "spark", text = "Make the next small thing lovely." },
  { glyph = "flower", short = "bloom", text = "Slow is smooth, and smooth is fast." },
  { glyph = "music", short = "tune", text = "Good music is half the setup." },
  { glyph = "compass", short = "focus", text = "Pick one thing and finish it." },
  { glyph = "sunrise", short = "dawn", text = "Today is a clean page." },
}

local offset = 0
local index = 1

local function pick()
  local saved = noctalia.state.get("spark.offset")
  if type(saved) == "number" then
    offset = saved
  end
  local day = math.floor(os.time() / 86400)
  index = ((day + offset) % #SPARKS) + 1
  return SPARKS[index]
end

local function render()
  local spark = pick()
  barWidget.render(ui.row({ gap = 6, align = "center" }, {
    ui.glyph({ name = spark.glyph, size = 14, color = "tertiary" }),
    ui.label({ text = spark.short, color = "on_surface_variant" }),
  }))
  barWidget.setTooltip({
    { key = "Spark", value = spark.text },
    { key = "Actions", value = "click to copy · right click for another" },
  })
end

function update()
  render()
end

function onClick()
  local spark = SPARKS[index]
  if spark then
    noctalia.copyToClipboard(spark.text, "text/plain")
    noctalia.notify("Spark copied", spark.text)
  end
end

function onRightClick()
  offset = offset + 1
  noctalia.state.set("spark.offset", offset)
  render()
end

function onIpc(event)
  if event == "next" then
    onRightClick()
  end
end

noctalia.setUpdateInterval(60000)
render()
