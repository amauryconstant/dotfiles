#!/usr/bin/env bash
#MISE description="Parse the given HJSON files"
#MISE quiet=true
set -euo pipefail

status=0
for f in "$@"; do
	hjson -j "$f" >/dev/null || {
		echo "❌ $f" >&2
		status=1
	}
done
exit "$status"
