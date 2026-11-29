#!/usr/bin/env sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repository="https://github.com/smart-splits-nvim/backend-wezterm.git"
destination="$root/smart-splits-backend-wezterm"

if ! command -v git >/dev/null 2>&1; then
    printf 'Git is required to install or update the plugin.\n' >&2
    exit 1
fi

if [ -e "$destination" ]; then
    if [ ! -d "$destination/.git" ]; then
        printf 'Destination exists but is not a Git repository: %s\n' "$destination" >&2
        exit 1
    fi

    printf 'Updating plugin: %s\n' "$destination"

    git -C "$destination" pull --ff-only
else
    printf 'Installing plugin: %s\n' "$destination"

    git clone -- "$repository" "$destination"
fi

printf 'Plugin is up to date.\n'
