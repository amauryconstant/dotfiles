#!/usr/bin/env bash
#MISE description="Commit subject: at most 80 characters, no trailing period"
#MISE quiet=true
set -euo pipefail

file="${1:?usage: mise run lint:commit-msg -- <message-file>}"
subject=$(grep -m1 -v -e '^#' -e '^$' "$file" || true)

case "$subject" in
Merge\ * | Revert\ * | fixup!\ * | squash!\ * | amend!\ *) exit 0 ;;
esac

status=0
if ((${#subject} > 80)); then
	echo "❌ commit subject is ${#subject} characters (max 80): $subject" >&2
	status=1
fi
if [[ "$subject" == *. ]]; then
	echo "❌ commit subject ends with a period: $subject" >&2
	status=1
fi
exit "$status"
