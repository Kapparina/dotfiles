# Local WezTerm plugins

`setup-plugins.ps1` (Windows) or `setup-plugins.sh` (macOS) clones the optional
smart-splits WezTerm backend into this directory:

`plugins/smart-splits-backend-wezterm/`

The main config **works without the plugin**. When present, the plugin is loaded
using a `file://` URL based on `wezterm.config_dir`, without machine-specific
absolute paths. WezTerm may create its own runtime cache from the local Git repo;
the upstream checkout itself stays here alongside the dotfiles.

This is the **v3** backend. It is still labelled unstable by its maintainers
(checked November 2026), and requires matching Neovim-side configuration for
seamless Neovim-to-WezTerm pane navigation. See the root README.

To make plugins part of a tracked dotfiles repository, commit the clone as a
Git submodule or vendor the source, rather than accidentally committing a nested
Git repository. The setup scripts intentionally never overwrite an existing
checkout.
