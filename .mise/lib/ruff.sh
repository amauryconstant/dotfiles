#!/usr/bin/env bash
# hk ruff step: lint and format check of the given Python files; --fix rewrites them.
set -euo pipefail

# --no-cache: a .ruff_cache would be one more tree for chezmoi to walk.
if [[ ${1:-} == --fix ]]; then
	shift
	# Format runs even when findings remain that only a human can fix.
	status=0
	ruff check --no-cache --quiet --fix "$@" || status=1
	ruff format --no-cache --quiet "$@"
	exit "$status"
fi
status=0
ruff check --no-cache --quiet "$@" || status=1
ruff format --no-cache --quiet --diff "$@" || status=1
exit "$status"
