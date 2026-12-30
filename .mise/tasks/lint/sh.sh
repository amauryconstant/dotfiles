#!/usr/bin/env bash
#MISE description="Shellcheck every shell script"
#MISE quiet=true
set -euo pipefail

lib=$(dirname "${BASH_SOURCE[0]}")/../../lib
{ "$lib/files.sh" sh && "$lib/files.sh" sh-tmpl; } | xargs -0 -r "$lib/shellcheck.sh"
