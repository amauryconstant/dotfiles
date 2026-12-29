#!/usr/bin/env bash
#MISE description="chezmoi_retry retries a vanished file and nothing else (stub chezmoi)"
#MISE quiet=true
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# A chezmoi that fails $STUB_FAILS times with $STUB_ERROR, then succeeds.
cat >"$tmp/chezmoi" <<'EOF'
#!/usr/bin/env bash
echo x >>"$STUB_CALLS"
if (($(wc -l <"$STUB_CALLS") <= STUB_FAILS)); then
	echo partial
	echo "$STUB_ERROR" >&2
	exit 1
fi
printf 'rendered\n\n'
EOF
chmod +x "$tmp/chezmoi"

# shellcheck source=../../lib/render.sh
source "$root/.mise/lib/render.sh"

vanished='chezmoi: lstat /src/.remember/tmp/a: no such file or directory'
status=0

# check <label> <fails> <error> <want rc> <want calls> <want stdout>
check() {
	local rc=0 out calls
	: >"$tmp/calls"
	out=$(
		PATH="$tmp:$PATH" STUB_CALLS="$tmp/calls" STUB_FAILS=$2 STUB_ERROR=$3 \
			chezmoi_retry execute-template 2>/dev/null
		rc=$?
		printf x
		exit "$rc"
	) || rc=$?
	calls=$(wc -l <"$tmp/calls")
	if [[ "$rc $calls ${out%x}" != "$4 $5 $6" ]]; then
		printf '%s: got rc=%s calls=%s stdout=%q\n' "$1" "$rc" "$calls" "${out%x}" >&2
		status=1
	fi
}

check "succeeds at once, newlines kept" 0 "" 0 1 $'rendered\n\n'
check "retries a vanished file" 2 "$vanished" 0 3 $'rendered\n\n'
check "retries a directory vanishing before the open" 1 "${vanished/lstat/open}" 0 2 $'rendered\n\n'
check "retries a directory vanishing mid-read" 1 "${vanished/lstat/readdirent}" 0 2 $'rendered\n\n'
check "gives up after ten tries" 99 "$vanished" 1 10 ""
check "does not retry a template error" 9 "chezmoi: template: a:1: boom" 1 1 ""
exit "$status"
