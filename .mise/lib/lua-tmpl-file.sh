#!/usr/bin/env bash
set -euo pipefail

# A *.lua.tmpl cannot be fed to stylua directly — Go template actions
# ({{ if ... }}) are not valid Lua. Render first, then check the result.
# Mirrors the documented shell pattern in .claude/rules/chezmoi-templates.md:
#   chezmoi execute-template < script.sh.tmpl | shellcheck -
#
# Two failure modes are caught: a Go-template error (execute-template exits
# non-zero) and badly formatted Lua inside the template (stylua --check).
#
# Limitation: only the branch that renders for THIS machine is checked; render
# the other with --override-data (.claude/rules/chezmoi-chassis.md).

file="${1:?usage: lua-tmpl-file.sh <file.lua.tmpl>}"

# --stdin-filepath only names the input for diagnostics; strip .tmpl so stylua
# reports a .lua path and applies any .lua-scoped config.
# Assign first: under set -e a failed substitution here aborts, whereas inline
# it would silently render against the *global* chezmoi source dir.
worktree_root=$(git rev-parse --show-toplevel)
# shellcheck source=render.sh
source "$worktree_root/.mise/lib/render.sh"
chezmoi_retry execute-template --source "$worktree_root" --file "$file" | stylua --check --stdin-filepath "${file%.tmpl}" -
