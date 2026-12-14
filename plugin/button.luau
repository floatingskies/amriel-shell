-- Amriel bar button. Gestures are set in plugin.toml.

barWidget.render(ui.row({ gap = 6, align = "center" }, {
  ui.glyph({ name = "sparkles", size = 15 }),
  ui.label({ text = "Amriel", fontWeight = "bold" }),
}))

barWidget.setTooltip("Amriel menu")
