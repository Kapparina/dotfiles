#!/usr/bin/env sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$root/plugins"
destination="$root/plugins/smart-splits-backend-wezterm"
if [ -e "$destination" ]; then
  printf 'Already present: %s\n' "$destination"
  exit 0
fi
command -v git >/dev/null 2>&1 || { printf 'Git is required.\n' >&2; exit 1; }
git clone -- https://github.com/smart-splits-nvim/backend-wezterm.git "$destination"
printf 'Installed optional plugin alongside your config: %s\n' "$destination"
