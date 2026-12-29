---
paths:
  - ".mise/**"
  - "hk.pkl"
---

# mise + hk

`hk.pkl` is the only list of checks. Do not add a check anywhere else.

| Trigger | Runs | Scope |
|---|---|---|
| `git commit` | `pre-commit` hook | index; tree-wide steps always run |
| `git commit` | `commit-msg` hook | subject ≤80 chars, no trailing period |
| `mise run lint` | `hk check --all --profile full` | whole tree, silent on success |
| by hand | `hk check --safe` | uncommitted files |
| Claude edit / Stop | `.claude/hooks/hk-edit.sh`, `hk-stop.sh` | edited file / uncommitted files — only where `.claude/settings.json` wires them |

A Stop finding in a file the session did not touch is reported, not fixed: it may be the
user's or another session's work.

## Adding a step

- `run(cmd)` or `on(globs, cmd)`: both declare `effect = "read"`. A step without an effect
  makes `--safe` refuse the whole run.
- One file at a time → `perFile`. Judges the tree (a deleted file or renamed data key can
  break an untouched one) → `treeWide` (no glob, commit) **and** `treeWideOnChange` (glob).
- Reads the git index instead of its file arguments → `pre-commit` only.
- More than one command → a script in `.mise/tasks/lint/`.
- Binary files are skipped unless `allow_binary = true` (ciphertext needs it).
- `.chezmoiscripts/` is judged only when changed: editing one re-runs it on every machine.
- `hypr-lua` needs the deployed `~/.config/hypr`, so it sits behind the `full` profile.
- Check the coverage with `hk check --all --plan --safe --profile full`.
