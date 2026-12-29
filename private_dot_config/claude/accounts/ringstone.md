Shell environment for this account:

- Run a command that leaves the sandbox (`git push`, `gh`, `mise run test`, `mise run verify`) bare: a pipe or `&&` with a sandboxed part puts it back inside.
- The file tools don't expand `$TMPDIR`: use the scratchpad path or the path `echo "$TMPDIR"` prints.
- Filter GitHub output with `gh --jq`, and fetch many items in one GraphQL call.
- If the Grep and Glob tools are missing, use bare `grep` and `find`; prefer `git grep` for tracked files.
- `grep` exiting 2 with only `.claude/*: Permission denied` warnings is fine: the other results are valid.
- Bash is sandboxed. Write scratch files to `$TMPDIR`, not the job directory. Edit `.claude/skills` and `.claude/agents` with the file tools. For npm, pass `--cache "$TMPDIR/npm"`.
- `mise` and `jq` work inside the sandbox. Ask to leave it up front for: `git -C <dir> fetch|push|pull` (SSH); `git commit`, `switch`, `merge`, `rebase`, `stash` and `worktree` (they write `.claude/` or run the hk commit hook, and can fail halfway); tests that need the Firestore emulator or a localhost port, except `mise run test` and `mise run verify`, which already run outside. Otherwise, only after a command failed because of the sandbox.
- Don't narrate routine workarounds. If the environment blocks or degrades the work, say so once in the final report: the command, the error and the setting that would fix it.
