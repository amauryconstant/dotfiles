#!/usr/bin/env bash
# hk age-header step: every *.age file starts with an age header (plaintext saved as .age).
set -euo pipefail

# Reads the first line only and prints the path, never the content.
status=0
for f in "$@"; do
	line=
	IFS= read -r -n 64 line <"$f" 2>/dev/null || true
	case "$line" in
	"age-encryption.org/v1" | "-----BEGIN AGE ENCRYPTED FILE-----") ;;
	*)
		echo "❌ $f: not age-encrypted (no age header)" >&2
		status=1
		;;
	esac
done
exit "$status"
