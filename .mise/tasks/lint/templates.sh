#!/usr/bin/env bash
#MISE description="Render templates; with no file, or a data or partial file, render all"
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
	mapfile -d '' -t files < <(git ls-files -z -- '*.tmpl' .chezmoiignore .chezmoiremove)
else
	files=("$@")
fi

# .chezmoi.yaml.tmpl needs init-only functions; modify_ templates need .chezmoi.stdin.
# Output is discarded: a template may decrypt.
for f in "${files[@]}"; do
	case "$f" in
	_ai/* | .chezmoi.yaml.tmpl | modify_* | */modify_* | .chezmoidata/* | .chezmoitemplates/*) continue ;;
	*.tmpl | .chezmoiignore | .chezmoiremove) [[ -f "$f" ]] && printf '%s\0' "$f" ;;
	esac
done | xargs -0 -r -P8 -I{} bash -c '
	err=$(chezmoi execute-template --source "$1" <"$2" 2>&1 >/dev/null) ||
		{ printf "template failed: %s\n%s\n" "$2" "$err" >&2; exit 1; }' _ "$root" {}
