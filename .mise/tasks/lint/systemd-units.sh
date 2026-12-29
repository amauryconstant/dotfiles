#!/usr/bin/env bash
#MISE description="systemd-analyze verify the given user units"
#MISE quiet=true
set -euo pipefail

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
