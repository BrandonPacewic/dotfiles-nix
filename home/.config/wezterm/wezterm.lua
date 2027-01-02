local wezterm = require("wezterm")

local config = wezterm.config_builder()

config.color_scheme = "Tokyo Night"
config.font = wezterm.font("Hack Nerd Font")
config.font_size = 15.0
config.window_background_opacity = 0.9
config.text_background_opacity = 1.0
config.macos_window_background_blur = 50
config.inactive_pane_hsb = {
  saturation = 1.0,
  brightness = 1.0,
}
config.colors = {
  background = "#16161e",
  foreground = "#c0caf5",
  -- Brighter than stock Tokyo Night so dim text stays readable.
  ansi = {
    "#24283b",
    "#f7768e",
    "#9ece6a",
    "#e0af68",
    "#7aa2f7",
    "#bb9af7",
    "#7dcfff",
    "#c0caf5",
  },
  brights = {
    "#7f8dbb",
    "#ff8f9f",
    "#b8e37c",
    "#f2c878",
    "#9ab8ff",
    "#d2b7ff",
    "#a8e7ff",
    "#e5e9ff",
  },
  cursor_bg = "#7aa2f7",
  cursor_fg = "#16161e",
  cursor_border = "#7aa2f7",
  selection_bg = "#33467c",
  selection_fg = "#c0caf5",
}
config.hide_tab_bar_if_only_one_tab = true
config.window_decorations = "RESIZE"
config.keys = {
  {
    key = "Backspace",
    mods = "CMD",
    action = wezterm.action.SendString("\x15"),
  },
}

-- Clear the per-window dimming overrides from the previous focus callback.
wezterm.on("window-config-reloaded", function(window)
  local overrides = window:get_config_overrides() or {}

  if overrides.foreground_text_hsb ~= nil
    or overrides.window_background_opacity ~= nil then
    overrides.foreground_text_hsb = nil
    overrides.window_background_opacity = nil
    window:set_config_overrides(overrides)
  end
end)

return config
