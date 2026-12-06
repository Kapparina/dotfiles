#!/usr/bin/env python3
from datetime import datetime
import os
from pathlib import Path
import subprocess
import sys

dest_dir: Path = Path.home()
dotfile_dir: Path = dest_dir.joinpath("dotfiles")
config_dir: Path = dest_dir.joinpath(".config")
dotfile_config_dir: Path = dotfile_dir.joinpath(".config")

if os.path.lexists(config_dir):
    if config_dir.resolve() == dotfile_config_dir.resolve():
        print(f"'{config_dir}' already points to '{dotfile_config_dir}'; nothing to do.")
        sys.exit(0)

    timestamp: str = datetime.now().strftime("%Y%m%d%H%M%S")
    backup_path: Path = dest_dir.joinpath(f"{config_dir.name}_{timestamp}")
    print(f"Renaming existing '{config_dir}' to '{backup_path}'")
    config_dir.rename(backup_path)

try:
    config_dir.symlink_to(dotfile_config_dir, target_is_directory=True)
    print(f"Symlinked '{config_dir}' to '{dotfile_config_dir}'")
except OSError:
    if sys.platform == "win32":
        subprocess.run(
            ["cmd", "/c", "mklink", "/J", str(config_dir), str(dotfile_config_dir)],
            check=True,
            stdout=subprocess.DEVNULL,
        )
        print(f"Symlink failed; created junction '{config_dir}' to '{dotfile_config_dir}'")
    else:
        raise
