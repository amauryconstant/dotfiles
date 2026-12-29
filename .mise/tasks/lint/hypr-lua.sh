#!/usr/bin/env bash
#MISE description="Verify the Hyprland Lua config tree parses (Hyprland --verify-config)"
#MISE quiet=true
# lint:hypr-lua validates the live Lua tree: it renders the entry point
# (hyprland.lua.tmpl) to a temp path and runs `Hyprland --verify-config` on it;
# everything the entry point requires resolves through package.path against the
# already-deployed ~/.config/hypr.
#
# Proves the tree parses and every require() resolves. Does NOT prove dispatcher
# arguments are semantically correct — the stub types them all as fun(...). For
# that, use a nested Hyprland (.claude/rules/hyprland-lua.md).
#
# Needs the Hyprland binary plus a deployed ~/.config/hypr for package.path to
# resolve. Silent on success; Hyprland's debug log is shown only on failure.
set -euo pipefail

worktree_root=$(git rev-parse --show-toplevel)
# shellcheck source=../../lib/render.sh
source "$worktree_root/.mise/lib/render.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
chezmoi_retry execute-template --source "$worktree_root" \
	--file "$worktree_root/private_dot_config/hypr/hyprland.lua.tmpl" >"$tmp/hyprland.lua"
if ! out=$(Hyprland --verify-config -c "$tmp/hyprland.lua" 2>&1); then
	printf '%s\n' "$out" >&2
	exit 1
fi
