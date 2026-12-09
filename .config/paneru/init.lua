paneru.setup {
  options = {
    auto_center = false,
    focus_follows_mouse = false,
    mouse_follows_focus = false,
    preset_column_widths = { 0.5, 0.66, 0.8, 1.0 },
    animation_speed = 14.0,
  },
  swipe = {
    continuous = false,
    scroll = { modifier = "ctrl + alt" },
  },
  overview = { live_previews = 0 },
  bindings = {
    ["window focus west"] = "ctrl + alt - leftarrow",
    ["window focus east"] = "ctrl + alt - rightarrow",
    ["window swap west"] = "ctrl + alt + shift - leftarrow",
    ["window swap east"] = "ctrl + alt + shift - rightarrow",
    ["window virtual north"] = "ctrl + alt - uparrow",
    ["window virtual south"] = "ctrl + alt - downarrow",
    ["window virtualmove north"] = "ctrl + alt + shift - uparrow",
    ["window virtualmove south"] = "ctrl + alt + shift - downarrow",
    ["window resize"] = "ctrl + alt - r",
    ["window center"] = "ctrl + alt - c",
    ["window fullwidth"] = "ctrl + alt - f",
    ["window manage"] = "ctrl + alt - m",
    ["overview"] = "ctrl + alt - o",
    ["quit"] = "ctrl + alt + shift - q",
  },
}

-- Startup discovery reports existing windows as spawned.
local ignore_spawns_until = os.time() + 2
local new_windows = {}

local function center_new_window(id, workspace)
  local expires_at = new_windows[id]
  if not expires_at or workspace:focused() ~= id then
    return
  end

  new_windows[id] = nil
  local window = workspace:window(id)
  if os.time() <= expires_at and window and window.managed and not window.floating then
    paneru.window.center()
  end
end

paneru.on("window_spawned", function(event, workspace)
  local now = os.time()
  if now < ignore_spawns_until then
    return
  end

  -- Focus can arrive just before or just after the spawn notification.
  new_windows[event.window_id] = now + 2
  center_new_window(event.window_id, workspace)
end)

paneru.on("window_focused", function(event, workspace)
  center_new_window(event.window_id, workspace)
end)

paneru.on("window_destroyed", function(event)
  new_windows[event.window_id] = nil
end)
