#!/usr/bin/env bash
# hk shellcheck step and lint:sh: shellcheck the given scripts, rendering templates first.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
# shellcheck source=render.sh
source "$root/.mise/lib/render.sh"
status=0
plain=()
for f in "$@"; do
	if [[ "$f" == *.tmpl ]]; then
		# Piped, never written to disk: a rendered template may hold a secret,
		# and stdin keeps the repo's .shellcheckrc in effect.
		if ! out=$(chezmoi_retry execute-template --source "$root" --file "$f" |
			shellcheck --rcfile "$root/.shellcheckrc" --severity=warning -f gcc - 2>&1); then
			printf '%s\n' "$out" | sed "s|^-:|$f:|" >&2
			status=1
		fi
	else
		plain+=("$f")
	fi
done
# One shellcheck per core, a few files each: one at a time took most of `mise run lint`.
if ((${#plain[@]})); then
	printf '%s\0' "${plain[@]}" |
		xargs -0 -n 8 -P "$(nproc)" shellcheck --severity=warning -f gcc >&2 || status=1
fi
exit "$status"
