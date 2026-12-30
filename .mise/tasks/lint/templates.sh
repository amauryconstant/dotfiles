#!/usr/bin/env bash
#MISE description="Render templates; with no file, or a data or partial file, render all"
#MISE quiet=true
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"
# shellcheck source=../../lib/render.sh
source .mise/lib/render.sh

all=0
[[ $# -gt 0 ]] || all=1
for f in "$@"; do
	case "$f" in .chezmoidata/* | .chezmoitemplates/*) all=1 ;; esac
done

if ((all)); then
	mapfile -d '' -t files < <(git ls-files -z --cached --others --exclude-standard -- '*.tmpl' .chezmoiignore .chezmoiremove)
else
	files=("$@")
fi

# .chezmoi.yaml.tmpl needs init-only functions; modify_ templates need .chezmoi.stdin.
plain=()
for f in "${files[@]}"; do
	case "$f" in
	_ai/* | .chezmoi.yaml.tmpl | modify_* | */modify_* | .chezmoidata/* | .chezmoitemplates/*) ;;
	*.tmpl | .chezmoiignore | .chezmoiremove) [[ ! -f "$f" ]] || plain+=("$f") ;;
	esac
done
((${#plain[@]})) || exit 0

# Output is discarded: a template may decrypt. One process renders them all, so
# the tree is walked once; only a failure goes file by file, to name the culprit.
chezmoi_retry execute-template --source "$root" --file "${plain[@]}" >/dev/null 2>&1 && exit 0

status=0
for f in "${plain[@]}"; do
	err=$(chezmoi_retry execute-template --source "$root" --file "$f" 2>&1 >/dev/null) || {
		printf 'template failed: %s\n%s\n' "$f" "$err" >&2
		status=1
	}
done
exit "$status"
