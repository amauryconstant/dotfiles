#!/usr/bin/env bash
#MISE description="stylua --check rendered Hyprland Lua templates (all, or the given ones)"
#MISE quiet=true
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"

all=0
[[ $# -gt 0 ]] || all=1
for f in "$@"; do
	case "$f" in .chezmoidata/* | .chezmoitemplates/*) all=1 ;; esac
done

if ((all)); then
	mapfile -d '' -t files < <(git ls-files -z -- 'private_dot_config/hypr/*.lua.tmpl')
else
	files=("$@")
fi

status=0
for f in "${files[@]}"; do
	[[ "$f" == private_dot_config/hypr/*.lua.tmpl && -f "$f" ]] || continue
	.mise/tasks/lint/lua-tmpl-file.sh "$f" || status=1
done
exit "$status"
