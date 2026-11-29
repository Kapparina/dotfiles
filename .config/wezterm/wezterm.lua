---@type wezterm
local wezterm = require('wezterm')
local config = wezterm.config_builder()
config:set_strict_mode(true)

local windows = wezterm.target_triple:find('windows', 1, true) ~= nil
local macos = wezterm.target_triple:find('darwin', 1, true) ~= nil

config.front_end = 'WebGpu'
config.font = wezterm.font('JetBrains Mono')
config.font_size = 12
config.line_height = 1.0
config.default_cursor_style = 'BlinkingBar'
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.window_padding = {
  left = '0.5cell',
  right = '0.5cell',
  top = '0.25cell',
  bottom = '0.25cell',
}
config.scrollback_lines = 20000

-- macOS keeps native traffic-light controls and a real title bar.
-- Windows retains the former integrated window buttons.
if macos then
  config.window_decorations = 'TITLE | RESIZE'
elseif windows then
  config.window_decorations = 'INTEGRATED_BUTTONS | RESIZE'
end

-- Catppuccin follows the operating system, including after theme changes.
-- This is evaluated repeatedly by WezTerm; do not spawn processes here.
local appearance = (wezterm.gui and wezterm.gui.get_appearance()) or 'Dark'
config.color_scheme = appearance:find('Dark', 1, true) and 'Catppuccin Mocha' or 'Catppuccin Latte'
config.set_environment_variables = { OS_THEME = appearance }

if windows then
  -- Local PowerShell 7 is primary. WSL remains available via WezTerm's
  -- automatically discovered WSL domains in the launcher.
  config.default_domain = 'local'
  config.default_prog = { 'pwsh.exe', '-NoLogo' }
  config.launch_menu = {
    { label = 'PowerShell 7', args = { 'pwsh.exe', '-NoLogo' }, domain = 'DefaultDomain' },
    { label = 'Windows PowerShell', args = { 'powershell.exe', '-NoLogo' }, domain = 'DefaultDomain' },
    { label = 'Command Prompt', args = { 'cmd.exe' }, domain = 'DefaultDomain' },
  }
end
-- On macOS, leave default_prog unset to use the user's default login shell.

require('keys').apply_to_config(config)
require('tab_status').apply_to_config(config)

-- Optional smart-splits v3 backend. `plugins/setup-plugins.*` installs this Git
-- repository under the dotfiles tree, not C:/Applications/WezTerm.
-- Deliberately do not download software during config evaluation.
local plugin_dir = wezterm.config_dir .. '/plugins/smart-splits-backend-wezterm'
local plugin_entry = io.open(plugin_dir .. '/plugin/init.lua', 'r')
if plugin_entry then
  plugin_entry:close()
  local normalized = plugin_dir:gsub('\\', '/')
  local url = (normalized:match('^%a:/') and 'file:///' or 'file://') .. normalized
  local ok, plugin = pcall(wezterm.plugin.require, url)
  if ok and plugin then
    -- These keys are independent of the existing Ctrl+S leader bindings.
    plugin.apply_to_config(config, {
      direction_keys = { 'h', 'j', 'k', 'l' },
      modifiers = { move = 'CTRL', resize = 'ALT' },
      at_edge = 'stop',
    })
  else
    wezterm.log_warn('Could not load the local smart-splits plugin: ' .. tostring(plugin))
  end
end

return config
