#!/usr/bin/env bash
#MISE description="Syntax-check zsh files (all, or the given ones)"
#MISE quiet=true
set -euo pipefail

# With no file, check the whole tree. A pipe, so a failing files.sh fails the task.
(($#)) || {
	"$(dirname "${BASH_SOURCE[0]}")/../../lib/files.sh" zsh | xargs -0 -r "$0"; exit
}

status=0
for f in "$@"; do
	zsh -n "$f" || status=1
done
exit "$status"
