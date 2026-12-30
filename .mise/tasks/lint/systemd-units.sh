#!/usr/bin/env bash
#MISE description="systemd-analyze verify user units (all, or the given ones)"
#MISE quiet=true
set -euo pipefail

# With no file, check the whole tree. A pipe, so a failing files.sh fails the task.
(($#)) || {
	"$(dirname "${BASH_SOURCE[0]}")/../../lib/files.sh" units | xargs -0 -r "$0"; exit
}

# Fails on output: --recursive-errors=no still exits non-zero for a script that
# is not deployed yet, which would block a commit adding a unit and its script.
status=0
for f in "$@"; do
	out=$(systemd-analyze --user --recursive-errors=no verify "$f" 2>&1) || true
	out=$(grep -v 'is not executable: No such file or directory' <<<"$out" || true)
	[[ -z "$out" ]] || {
		printf '%s: %s\n' "$f" "$out" >&2
		status=1
	}
done
exit "$status"
