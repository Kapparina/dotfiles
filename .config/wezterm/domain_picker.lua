---@type wezterm
local wezterm = require('wezterm')
local act = wezterm.action
local M = {}

-- An InputSelector is the only extra UI needed to spawn a pane in a
-- different local, SSH, WSL, or explicitly configured mux domain.
local function domain_choices()
  local choices = {}
  for _, domain in ipairs(wezterm.mux.all_domains()) do
    local name = domain:name()
    -- SSHMUX needs WezTerm installed on the remote machine; plain SSH does not.
    -- Non-spawnable domains (eg. serial ports) cannot create new panes.
    if domain:is_spawnable() and not name:match('^SSHMUX:') then
      local label
      if name == 'local' then
        label = 'Local shell'
      elseif name:match('^SSH:') then
        label = 'SSH: ' .. name:sub(5)
      elseif name:match('^WSL:') then
        label = 'WSL: ' .. name:sub(5)
      else
        label = name
      end
      choices[#choices + 1] = { id = name, label = label }
    end
  end
  table.sort(choices, function(a, b)
    -- Keep Local ahead of all the remote targets.
    if a.id == 'local' then return true end
    if b.id == 'local' then return false end
    return a.label:lower() < b.label:lower()
  end)
  return choices
end

-- direction must be 'Right' or 'Down', as accepted by SplitPane.
function M.split_to_domain(direction)
  return wezterm.action_callback(function(window, pane)
    local choices = domain_choices()
    if #choices == 0 then
      window:toast_notification('WezTerm', 'No spawnable terminal domains found')
      return
    end

    window:perform_action(act.InputSelector {
      title = direction == 'Right' and 'Split right into domain' or 'Split below into domain',
      choices = choices,
      fuzzy = true,
      action = wezterm.action_callback(function(inner_window, _, id)
        if not id then return end -- Esc: cancel without splitting.
        -- DomainName is required here; bare 'local' is not a SpawnCommand
        -- domain variant. Explicitly targeting local works even from SSH.
        inner_window:perform_action(act.SplitPane {
          direction = direction,
          command = { domain = { DomainName = id } },
        }, pane)
      end),
    }, pane)
  end)
end

return M
