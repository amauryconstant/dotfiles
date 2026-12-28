Shell environment for this account:

- In ringstone-site, a hook refuses pipes, `;`, `&&`, `||`, redirects, `$( )`, backticks and a leading `cd`. Run one bare command per call, and independent commands as parallel calls. For several steps, write a script and run it; the file tools don't expand `$TMPDIR`, so use the scratchpad path or the path `echo "$TMPDIR"` prints. In plan mode, a single-quoted `node -e '…'` works for read-only steps.
- Filter GitHub output with `gh --jq`, and fetch many items in one GraphQL call.
- If the Grep and Glob tools are missing, use bare `grep` and `find`; prefer `git grep` for tracked files.
- `grep` exiting 2 with only `.claude/*: Permission denied` warnings is fine: the other results are valid.
- Bash is sandboxed. Write scratch files to `$TMPDIR`, not the job directory. Edit `.claude/skills` and `.claude/agents` with the file tools. For npm, pass `--cache "$TMPDIR/npm"`.
- `mise` and `jq` work inside the sandbox. Ask to leave it up front for: `git -C <dir> fetch|push|pull` (SSH); `git commit`, `switch`, `merge`, `rebase`, `stash` and `worktree` (they write `.claude/` or the pre-commit cache and can fail halfway); tests that need the Firestore emulator or a localhost port. Otherwise, only after a command failed because of the sandbox.
- Don't narrate routine workarounds. If the environment blocks or degrades the work, say so once in the final report: the command, the error and the setting that would fix it.
