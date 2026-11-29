---@type wezterm
local wezterm = require('wezterm')
local M = {}

-- Native WezTerm events replace the archived wezterm-bar plugin.
-- Keeping the status bar in its own module avoids mixing events with keys.
function M.apply_to_config(config)
  wezterm.on('update-status', function(window, _pane)
    local parts = {}
    if window:leader_is_active() then parts[#parts + 1] = 'LEADER' end
    local mode = window:active_key_table()
    if mode then parts[#parts + 1] = mode:upper() end
    window:set_left_status(#parts > 0 and (' ' .. table.concat(parts, ' | ') .. ' ') or '')
    window:set_right_status(' ' .. wezterm.strftime('%H:%M') .. ' ')
  end)
  -- No extra configuration is required; simple retro tabs are set in wezterm.lua.
end

return M
