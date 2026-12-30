#!/usr/bin/env bash
# hk qmlformat step: report QML files qmlformat would change.
set -euo pipefail

# The Qt6 tool: the qmlformat on $PATH is Qt5's and passes everything.
QMLFORMAT=/usr/lib/qt6/bin/qmlformat
[[ -x "$QMLFORMAT" ]] || {
	echo "❌ $QMLFORMAT missing — install qt6-declarative" >&2
	exit 1
}

# qmlformat 6.11 has no --check/--verify, so compare against its own output.
status=0
for f in "$@"; do
	if ! "$QMLFORMAT" "$f" | diff -q - "$f" >/dev/null; then
		echo "❌ $f is not qmlformat-clean (mise run format:qml)" >&2
		"$QMLFORMAT" "$f" | diff -u "$f" - | head -30 >&2
		status=1
	fi
done
exit "$status"
