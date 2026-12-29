#!/usr/bin/env bash
# PostToolUse(Write|Edit): run hk's `check` steps on the edited file.
# The QML tree lint takes seconds, so it waits for the Stop hook.
set -u

file=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)
root=${CLAUDE_PROJECT_DIR:-$PWD}
[[ "$file" == "$root"/* && -f "$file" ]] || exit 0
rel=${file#"$root"/}
case "$rel" in
_ai/* | .claude/worktrees/* | *.age) exit 0 ;;
esac

cd "$root" || exit 0
out=$(mise x -- hk check --safe --stash none --quiet --skip-step qml "$rel" 2>&1) && exit 0
printf '%s\n' "$out" >&2
exit 2
