#!/usr/bin/env bash
#MISE description="Lint the QML tree: render templates, qmllint, qmlformat check"
#MISE quiet=true
set -euo pipefail

# 🚨 /usr/bin/qmllint and /usr/bin/qmlformat are the *Qt5* tools
# (qt5-declarative): a syntax-only verifier that exits 0 on unknown types and
# unknown properties alike, and a qmlformat with no --check. The usable Qt6
# tools ship in qt6-declarative and are NOT on $PATH. Never use the bare names.
QMLLINT=/usr/lib/qt6/bin/qmllint
QMLFORMAT=/usr/lib/qt6/bin/qmlformat

src="private_dot_config/quickshell"
[[ -d "$src" ]] || exit 0

for bin in "$QMLLINT" "$QMLFORMAT"; do
	[[ -x "$bin" ]] || {
		echo "❌ $bin missing — install qt6-declarative" >&2
		exit 1
	}
done

tmp=$(mktemp -d)
shim=$(mktemp -d)
trap 'rm -rf "$tmp" "$shim"' EXIT

# 🚨 qmllint 6.12.1 (qt6-declarative, 2026-11-26) refuses to import a module that
# exports no types of its own. Quickshell.Hyprland is exactly that: an aggregate whose
# qmldir only `import`s _Ipc/_FocusGrab/_GlobalShortcuts/_SurfaceExtensions and whose
# typeinfo is an empty `Module {}`. Every `import Quickshell.Hyprland` then fails and
# Hyprland / HyprlandFocusGrab go unresolved. 6.12.0 imported it fine. The shim is a
# throwaway copy of the installed Quickshell tree with one dummy type added to that
# qmldir, passed via -I; nothing installed is touched. Drop it once qmllint imports
# the unmodified module again (test: `mise run lint:qml` without the -I below).
qmllint_args=()
qs_qml=/usr/lib/qt6/qml/Quickshell
if [[ -d "$qs_qml/Hyprland" ]]; then
	cp -R "$qs_qml" "$shim/"
	printf 'import QtQuick\n\nItem {}\n' >"$shim/Quickshell/Hyprland/HyprlandLintShim.qml"
	printf 'HyprlandLintShim 1.0 HyprlandLintShim.qml\n' >>"$shim/Quickshell/Hyprland/qmldir"
	qmllint_args=(-I "$shim")
fi

# Render the WHOLE tree before linting — see render-qml.sh for why.
# shellcheck source=../../lib/render-qml.sh
source "$(git rev-parse --show-toplevel)/.mise/lib/render-qml.sh"
render_qml_tree "$tmp"

mapfile -t rendered < <(find "$tmp" -name '*.qml' -type f | sort)
[[ ${#rendered[@]} -gt 0 ]] || exit 0

# -W 0 makes warnings fatal. qmllint's --max-warnings defaults to -1, so
# without it every diagnostic prints and the command still exits 0.
#
# --uncreatable-type is the ONLY exemption, and it is structural rather than a
# workaround: Quickshell exports PanelWindow from panelinterface.hpp as
# PanelWindowInterface with `isCreatable: false`, and substitutes the real
# layer-shell window at runtime from a QML file inside the binary's qrc that
# qmllint cannot see. Do NOT widen this list to silence unrelated noise — an
# over-broad exemption turns this whole task back into a no-op.
"$QMLLINT" -W 0 --uncreatable-type disable "${qmllint_args[@]}" "${rendered[@]}"

# qmlformat 6.11 has no --check/--verify, so compare against its own output.
# Source *.qml only: a rendered template has no source to write back to, the
# same reason format:lua is *.lua only.
status=0
while IFS= read -r file; do
	if ! "$QMLFORMAT" "$file" | diff -q - "$file" >/dev/null; then
		echo "❌ $file is not qmlformat-clean" >&2
		"$QMLFORMAT" "$file" | diff -u "$file" - | head -30 >&2
		status=1
	fi
done < <(git ls-files -- "$src/*.qml")

[[ "$status" -eq 0 ]] || echo "Fix with: mise run format:qml" >&2
exit "$status"
