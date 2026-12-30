#!/usr/bin/env python3
# MISE description="Parse TOML files (all, or the given ones)"
# MISE quiet=true
import subprocess
import sys
import tomllib
from pathlib import Path

paths = sys.argv[1:]
if not paths:
    files = Path(__file__).resolve().parents[2] / "lib/files.sh"
    out = subprocess.run([files, "toml"], capture_output=True, text=True, check=True)
    paths = out.stdout.split("\0")[:-1]

status = 0
for path in paths:
    try:
        with open(path, "rb") as handle:
            tomllib.load(handle)
    except (tomllib.TOMLDecodeError, UnicodeDecodeError) as error:
        print(f"{path}: {error}", file=sys.stderr)
        status = 1
sys.exit(status)
