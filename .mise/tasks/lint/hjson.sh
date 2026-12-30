#!/usr/bin/env bash
#MISE description="Parse HJSON files (all, or the given ones)"
#MISE quiet=true
set -euo pipefail

# With no file, check the whole tree. A pipe, so a failing files.sh fails the task.
(($#)) || {
	"$(dirname "${BASH_SOURCE[0]}")/../../lib/files.sh" hjson | xargs -0 -r "$0"; exit
}

status=0
for f in "$@"; do
	hjson -j "$f" >/dev/null || {
		echo "❌ $f" >&2
		status=1
	}
done
exit "$status"
