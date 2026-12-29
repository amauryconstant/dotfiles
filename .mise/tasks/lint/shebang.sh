#!/usr/bin/env bash
#MISE description="executable_* scripts must start with #!"
#MISE quiet=true
set -euo pipefail

status=0
for f in "$@"; do
	line=
	IFS= read -r -n 2 line <"$f" || true
	[[ "$line" == '#!' ]] || {
		echo "❌ $f: executable without a #! first line" >&2
		status=1
	}
done
exit "$status"
