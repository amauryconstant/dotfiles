# Sourced, not a task.
#
# chezmoi walks the whole source tree to render anything, .git and .remember
# included, so a temp file that vanishes mid-walk fails an unrelated render.
# .chezmoiignore does not stop the walk.
#
# chezmoi_retry <args...>: `chezmoi <args>`, retried only on that error. Stdout is
# emitted only on success, byte for byte bar NULs, and never touches disk: it may
# hold a decrypted secret. Pass templates with --file: stdin is gone after a try.
chezmoi_retry() {
	local out="" err rc=0
	err=$(mktemp) || return 1
	for _ in {1..10}; do
		rc=0
		# The x keeps the trailing newlines $() would strip.
		out=$(
			chezmoi "$@" 2>"$err"
			r=$?
			printf x
			exit "$r"
		) || rc=$?
		((rc != 0)) || break
		# A vanished file fails lstat, a vanished directory open or readdirent.
		grep -qE '^chezmoi: (lstat|open|readdirent) .*: no such file or directory' "$err" || break
		sleep 0.1
	done
	cat "$err" >&2
	rm -f "$err"
	((rc != 0)) || printf '%s' "${out%x}"
	return "$rc"
}
