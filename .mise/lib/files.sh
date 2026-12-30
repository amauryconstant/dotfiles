#!/usr/bin/env bash
# files.sh <kind>: NUL-separated files of one kind (untracked too), for the mise tasks whose tool
# cannot find them itself. hk.pkl has its own globs for the hooks; keep the two in step.
set -euo pipefail

kind=${1:?usage: files.sh <kind>}
cd "$(git rev-parse --show-toplevel)"

exclude=(':(exclude)_ai')

# Regular files only: a tracked file may be deleted in the worktree.
list() {
	local f
	git ls-files -z --cached --others --exclude-standard -- "$@" "${exclude[@]}" | while IFS= read -r -d '' f; do
		[[ ! -f $f || -L $f ]] || printf '%s\0' "$f"
	done
}

# Files of any name whose first line is a sh or bash shebang.
by_shebang() {
	local f line
	list | while IFS= read -r -d '' f; do
		[[ $f != *.sh && $f != *.bash ]] || continue
		line=
		IFS= read -r -n 128 line 2>/dev/null <"$f" || true
		[[ ! $line =~ ^#!.*[/\ ](ba)?sh([[:space:]]|$) ]] || printf '%s\0' "$f"
	done
}

case $kind in
sh)
	# .chezmoiscripts/ is judged by the pre-commit hook, only when changed.
	exclude+=(':(exclude).chezmoiscripts')
	list ':(glob)**/*.sh' ':(glob)**/*.bash'
	by_shebang
	;;
sh-tmpl)
	exclude+=(':(exclude).chezmoiscripts')
	list ':(glob)**/*.sh.tmpl' ':(glob)**/*.bash.tmpl'
	;;
toml)
	exclude+=(':(exclude,glob)**/symlink_*')
	list ':(glob)**/*.toml'
	;;
hjson)
	exclude+=(':(exclude,glob)**/symlink_*')
	list ':(glob)**/*.hjson'
	;;
zsh)
	list ':(glob)**/*.zsh' ':(glob)private_dot_config/zsh/dot_zfunctions/*' \
		':(glob)private_dot_config/zsh/dot_zcompletions/*' \
		private_dot_config/zsh/dot_{zshrc,zshenv,zlogin,zlogout,zstyles} dot_zshenv
	;;
units)
	list ':(glob)private_dot_config/systemd/user/*.service' \
		':(glob)private_dot_config/systemd/user/*.timer' ':(glob).thermal/*.service'
	;;
*)
	echo "files.sh: unknown kind: $kind" >&2
	exit 2
	;;
esac
