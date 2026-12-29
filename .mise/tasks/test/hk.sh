#!/usr/bin/env bash
#MISE description="Run every step's samples (hk test), printing only failures"
#MISE quiet=true
set -euo pipefail

# `hk test --quiet` still lists every passing sample.
out=$(hk test 2>&1) || {
	grep -v '^ok - ' <<<"$out" >&2
	exit 1
}
