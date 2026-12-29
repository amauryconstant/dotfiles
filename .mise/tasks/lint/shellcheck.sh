#!/usr/bin/env bash
#MISE description="Shellcheck the given scripts, rendering templates first"
#MISE quiet=true
set -euo pipefail

# Not git: `hk test` runs this from a sandbox.
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)
# shellcheck source=../../lib/render.sh
source "$root/.mise/lib/render.sh"
status=0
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
		shellcheck --severity=warning -f gcc "$f" >&2 || status=1
	fi
done
exit "$status"
