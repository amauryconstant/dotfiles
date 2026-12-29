#!/usr/bin/env bash
#MISE description="Syntax-check the given zsh files"
#MISE quiet=true
set -euo pipefail

status=0
for f in "$@"; do
	zsh -n "$f" || status=1
done
exit "$status"
