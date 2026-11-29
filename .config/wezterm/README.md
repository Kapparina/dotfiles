# WezTerm dotfiles: Windows + macOS

This is a revised version of the supplied configuration. It is designed for a
recent stable WezTerm (documented APIs checked 2026-11-08). No live WezTerm
instance was available in the build environment for GUI acceptance testing.

## Layout

- `wezterm.lua`: cross-platform appearance, shell/domain, optional plugin loader
- `keys.lua`: Ctrl+S leader, panes, tabs, copy/search, editor, resize mode
- `tab_status.lua`: compact native clock/leader/mode display, replacing `wezterm-bar`
- `.luarc.json`: Lua language server settings; not loaded by WezTerm
- `plugins/`: local third-party plugin source, next to the configuration
  - `setup-plugins.ps1`, `setup-plugins.sh`: optional local smart-splits installer
`utils.lua` was removed because OS detection is trivial and the unused table
helpers did not justify another module.

## Installation

Place the contents of this directory at **`~/.config/wezterm/`** on macOS or
`%USERPROFILE%\.config\wezterm\` on Windows. If you keep dotfiles in a separate
Git repository, symlink/junction **the entire directory** into that location.
This keeps Lua modules and plugins together; do not link `wezterm.lua` alone.

If you have `%USERPROFILE%\.wezterm.lua`, a `WEZTERM_CONFIG_FILE` override, or
an executable-adjacent `wezterm.lua`, check which file WezTerm is actually
loading. These can take precedence over the directory above.

The optional plugin can be installed into this same tree in one command:

Windows (PowerShell):

```powershell
pwsh -File "$HOME\.config\wezterm\plugins\setup-plugins.ps1"
```

macOS:

```sh
sh ~/.config/wezterm/plugins/setup-plugins.sh
```

A Git checkout is fetched **into your dotfiles tree** only when running the
script. The base configuration works without it, even offline. After
updating local plugin sources, use `wezterm.plugin.update_all()` in the debug
overlay’s Lua REPL to refresh WezTerm’s cached plugin clone. For portable,
tracked dotfiles, add the checkout as a submodule or vendor it. If you manage
other plugins, follow this directory layout and local file URL technique.

## Platform defaults

- **Windows**: PowerShell 7 (`pwsh.exe -NoLogo`) in the `local` mux domain.
  WSL is **not** the default, but WezTerm's launcher still discovers installed
  WSL distributions by itself. Right-click the new-tab `+` or open launcher.
- **macOS**: the user's default login shell, native title bar/window buttons.
- Both: JetBrains Mono at 12 pt, Catppuccin light/dark based on OS appearance,
  bottom retro tab bar, clock and leader/mode status. An `OS_THEME`
  environment variable is still exported, as in your original config.

JetBrains Mono and PowerShell 7 must be installed independently on the machines
that need them. The config does not silently install shells or fonts.

## Selected keybindings

1. `Ctrl+S` is the **leader**, and now times out after 1200 ms rather than waiting
forever.
2. `Leader+\` / `Leader+-` split the pane.
3. `Leader+h/j/k/l` navigates panes.
4. `Leader+Shift+h/j/k/l` resizes.
5. `Leader+r` enters resize mode, which exits via Escape, Enter, Ctrl+C or after 10 seconds.
6. `Leader+c` creates a tab.
7. `Leader+x` closes a pane.
8. `Leader+z` zooms.
9. `Leader+Shift+z` toggles the tab bar.
10. Copy mode retains the earlier `/` search, `n` next-match and `N` previous-match
bindings, along with WezTerm’s other default copy-mode keys.
11. `Ctrl+E` opens the current scrollback in `$EDITOR` or `nvim` in a separate
window. 
  - Using `pwsh` on Windows and the configured interactive login shell on
  macOS. 
  - The temporary file is deliberately **not deleted after one second**,
  because the editor process starts asynchronously. Standard OS temp cleanup can
  remove these files; or delete them when convenient.
12. `Ctrl+Shift+R` reloads the configuration. 
13. `Ctrl+Shift+L` opens the debug overlay.
14. `Ctrl+Shift+P` opens the command palette. 
15. `Alt+Enter` toggles fullscreen.

## Smart splits (optional)

The upstream v3 backend is labelled unstable as of November 2026 and requires
Neovim 0.11+ plus both `smart-splits.nvim` v3 and the matching
`smart-splits-nvim/backend-wezterm` **Neovim** plugin for seamless navigation.
Installing the local checkout only activates the **WezTerm half**. You must
configure the Neovim half separately:

```lua
{
  'smart-splits-nvim/smart-splits.nvim',
  version = '^3.0.0',
  opts = { mux = { backend = 'smart-splits-backend-wezterm' } },
  dependencies = {
    { 'smart-splits-nvim/backend-wezterm' },
  },
}
```

When enabled, the WezTerm plugin adds `Ctrl+h/j/k/l` for movement and
`Alt+h/j/k/l` for resizing. Existing `Leader+h/j/k/l` bindings work regardless
of the plugin. If you do not want experimental code, skip the installer.

## Notes and changes from the old configuration

- Fixed contradictory `pwsh.exe` default + `WSL:Ubuntu` default domain.
- Removed hard-coded `C:/Applications/WezTerm/plugins` paths.
- Removed the archived `wezterm-bar` dependency; native `tab_status.lua` replaces
  its clock and leader/mode indicators, not the original full tab graphics.
- Avoided the old `smart-splits.nvim` plugin URL, which changed architecture.
- Fixed scrollback editing to use platform-appropriate shells and to retain its
  temp file long enough for the editor to read it.
- Removed unresolved `switch-font` event (no handler existed).
- Fixed tab-bar toggling so other config overrides are preserved.
- Removed problematic global mouse-wheel remapping and added an escapable
  resize key table.
- Kept strict mode, with no eager plugin installs or process launches in the
  main config evaluation path.
- Kept `WebGpu` as an optional renderer instead of forcing it on every machine;
  WezTerm's documented default is currently `OpenGL`.

## Reference

- https://wezterm.org/config/files.html
- https://wezterm.org/config/plugins.html
- https://wezterm.org/config/lua/wezterm.plugin/require.html
- https://wezterm.org/config/lua/config/default_domain.html
- https://wezterm.org/config/lua/wezterm.gui/get_appearance.html
- https://github.com/smart-splits-nvim/backend-wezterm
