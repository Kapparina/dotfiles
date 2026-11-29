---@type wezterm
local wezterm = require('wezterm')
local act = wezterm.action
local domain_picker = require('domain_picker')
local M = {}

local function map(keys, key, mods, action)
  keys[#keys + 1] = { key = key, mods = mods, action = action }
end

local function edit_scrollback(window, pane)
  local rows = pane:get_dimensions().scrollback_rows
  local text = pane:get_lines_as_text(rows)
  local filename = os.tmpname()
  local file, err = io.open(filename, 'w')
  if not file then
    wezterm.log_error('Cannot create scrollback file: ' .. tostring(err))
    return
  end
  file:write(text)
  file:close()

  local windows = wezterm.target_triple:find('windows', 1, true) ~= nil
  local args
  if windows then
    -- Resolve EDITOR in PowerShell (where the user's profile may set it).
    local escaped_path = filename:gsub("'", "''")
    local command = "$editor = if ($env:EDITOR) { $env:EDITOR } else { 'nvim' }; & $editor '" .. escaped_path .. "'"
    args = { 'pwsh.exe', '-NoLogo', '-Command', command }
  else
    -- A login interactive shell has the same PATH as an ordinary macOS tab.
    -- Quote the temporary filename, which may contain spaces.
    local shell = os.getenv('SHELL') or '/bin/zsh'
    local command = '${EDITOR:-nvim} ' .. wezterm.shell_quote_arg(filename)
    args = { shell, '-lic', command }
  end

  -- Keep the temporary file: process creation is async. Deleting it after a
  -- fixed sleep raced with the editor. The OS can clean its temp directory.
  window:perform_action(act.SpawnCommandInNewWindow { args = args, domain = 'DefaultDomain' }, pane)
end

local function toggle_tab_bar(window)
  local overrides = window:get_config_overrides() or {}
  overrides.enable_tab_bar = not window:effective_config().enable_tab_bar
  window:set_config_overrides(overrides)
end

local open_url = act.QuickSelectArgs {
  label = 'Open URL',
  patterns = { 'https?://\\S+' },
  action = wezterm.action_callback(function(window, pane)
    local url = window:get_selection_text_for_pane(pane)
    if url and url ~= '' then wezterm.open_with(url) end
  end),
}

function M.apply_to_config(config)
  config.leader = { key = 's', mods = 'CTRL', timeout_milliseconds = 1200 }
  config.disable_default_key_bindings = true
  local keys = {}
  -- One shared keymap for Windows and macOS. Avoid SUPER entirely:
  -- Windows intercepts many Win+key combinations.
  -- CTRL/ALT/SHIFT and the Ctrl+S leader work on both platforms.

  -- Pane and tab management, preserving your existing Ctrl+S leader.
  map(keys, '\\', 'LEADER', act.SplitHorizontal { domain = 'CurrentPaneDomain' })
  map(keys, '-', 'LEADER', act.SplitVertical { domain = 'CurrentPaneDomain' })
  -- Fuzzy-select a different domain without leaving the current tab.
  map(keys, 'g', 'LEADER', domain_picker.split_to_domain('Right'))
  map(keys, 'g', 'LEADER|SHIFT', domain_picker.split_to_domain('Down'))
  local dirs = { h = 'Left', j = 'Down', k = 'Up', l = 'Right' }
  for key, dir in pairs(dirs) do
    map(keys, key, 'LEADER', act.ActivatePaneDirection(dir))
    map(keys, key, 'LEADER|SHIFT', act.AdjustPaneSize { dir, 5 })
  end
  for index = 1, 9 do
    map(keys, tostring(index), 'LEADER', act.ActivateTab(index - 1))
  end
  map(keys, '0', 'LEADER', act.ActivateTab(-1))
  map(keys, 'c', 'LEADER', act.SpawnTab('CurrentPaneDomain'))
  map(keys, 'x', 'LEADER', act.CloseCurrentPane { confirm = true })
  map(keys, 't', 'CTRL|SHIFT', act.SpawnTab('CurrentPaneDomain'))
  map(keys, 'w', 'CTRL|SHIFT', act.CloseCurrentTab { confirm = true })
  map(keys, 'n', 'CTRL|SHIFT', act.SpawnWindow)
  map(keys, 'z', 'LEADER', act.TogglePaneZoomState)
  map(keys, 'z', 'LEADER|SHIFT', wezterm.action_callback(toggle_tab_bar))
  map(keys, 'e', 'LEADER', act.RotatePanes('Clockwise'))

  -- Copying, search, pickers, editing scrollback.
  map(keys, 'v', 'LEADER', act.ActivateCopyMode)
  map(keys, 'c', 'CTRL|SHIFT', act.CopyTo('Clipboard'))
  map(keys, 'v', 'CTRL|SHIFT', act.PasteFrom('Clipboard'))
  map(keys, 'f', 'CTRL|SHIFT', act.Search { CaseInSensitiveString = '' })
  map(keys, ' ', 'LEADER', act.QuickSelect)
  map(keys, 'o', 'LEADER', open_url)
  map(keys, 'p', 'LEADER', act.PaneSelect { alphabet = 'asdfghjkl;' })
  -- Preserve the existing SSH/domain launcher for opening new tabs.
  map(keys, 's', 'LEADER', act.ShowLauncherArgs { flags = 'FUZZY|DOMAINS', title = 'Connect to SSH host' })
  map(keys, 'e', 'CTRL', wezterm.action_callback(edit_scrollback))
  map(keys, 'u', 'CTRL|SHIFT', act.CharSelect)
  map(keys, 'p', 'CTRL|SHIFT', act.ActivateCommandPalette)
  map(keys, 'l', 'CTRL|SHIFT', act.ShowDebugOverlay)
  map(keys, 'r', 'CTRL|SHIFT', act.ReloadConfiguration)
  map(keys, 'Enter', 'ALT', act.ToggleFullScreen)

  map(keys, '-', 'CTRL', act.DecreaseFontSize)
  map(keys, '=', 'CTRL', act.IncreaseFontSize)
  -- Leader+0 selects the last tab; Ctrl+0 resets font size on both OSes.
  map(keys, '0', 'CTRL', act.ResetFontSize)

  -- Explicitly escapable resize mode. No infinite leader timeout.
  local resize_mode = act.ActivateKeyTable {
    name = 'resize_mode', one_shot = false, timeout_milliseconds = 10000,
  }
  map(keys, 'r', 'LEADER', resize_mode)
  local resize = {
    { key = 'h', action = act.AdjustPaneSize { 'Left', 2 } },
    { key = 'j', action = act.AdjustPaneSize { 'Down', 1 } },
    { key = 'k', action = act.AdjustPaneSize { 'Up', 1 } },
    { key = 'l', action = act.AdjustPaneSize { 'Right', 2 } },
    { key = 'LeftArrow', action = act.AdjustPaneSize { 'Left', 1 } },
    { key = 'DownArrow', action = act.AdjustPaneSize { 'Down', 1 } },
    { key = 'UpArrow', action = act.AdjustPaneSize { 'Up', 1 } },
    { key = 'RightArrow', action = act.AdjustPaneSize { 'Right', 1 } },
    { key = 'Escape', action = act.PopKeyTable },
    { key = 'Enter', action = act.PopKeyTable },
    { key = 'c', mods = 'CTRL', action = act.PopKeyTable },
  }
  config.key_tables = { resize_mode = resize }
  -- Keep stock copy-mode behaviour, adding the old /, n and N search keys.
  -- The GUI table API is absent in WezTerm's standalone mux context.
  if wezterm.gui and wezterm.gui.default_key_tables then
    local defaults = wezterm.gui.default_key_tables()
    if defaults and defaults.copy_mode then
      local copy_mode = defaults.copy_mode
      copy_mode[#copy_mode + 1] = {
        key = '/', mods = 'NONE', action = act.Search { CaseSensitiveString = '' },
      }
      copy_mode[#copy_mode + 1] = {
        key = 'n', mods = 'NONE', action = act.CopyMode('NextMatch'),
      }
      copy_mode[#copy_mode + 1] = {
        key = 'N', mods = 'SHIFT', action = act.CopyMode('PriorMatch'),
      }
      config.key_tables.copy_mode = copy_mode
    end
  end
  config.keys = keys

  -- Use WezTerm's built-in mouse handling (selection, clickable links, and
  -- alternate screen scrolling) instead of overriding wheel events globally.
end

return M
