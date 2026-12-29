#!/usr/bin/env bash
# Stop: run hk's `check` steps over the uncommitted files. Catches what the edit hook
# cannot: files changed through Bash, and breakage across files. It blocks once.
set -u

input=$(cat)
# Nothing can be fixed in plan mode.
[[ "$(jq -r '.permission_mode // empty' <<<"$input" 2>/dev/null)" == plan ]] && exit 0

cd "${CLAUDE_PROJECT_DIR:-$PWD}" || exit 0
exec mise x -- hk agent stop-hook --target claude-code --timeout 110 <<<"$input"
