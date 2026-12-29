#!/usr/bin/env python3
# MISE description="Parse the given TOML files"
import sys
import tomllib

status = 0
for path in sys.argv[1:]:
    try:
        with open(path, "rb") as handle:
            tomllib.load(handle)
    except (tomllib.TOMLDecodeError, UnicodeDecodeError) as error:
        print(f"{path}: {error}", file=sys.stderr)
        status = 1
sys.exit(status)
