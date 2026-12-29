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
| `mise run format` | `fix` hook (`hk fix --all`) | whole tree, rewrites |
| `mise run test` | `hk test`, `.mise/tasks/test/` | samples, not the tree |
| by hand | `hk check --safe` | uncommitted files |
| Claude edit / Stop | `.claude/hooks/hk-edit.sh`, `hk-stop.sh` | edited file / uncommitted files, wired in `.claude/settings.json` |

A Stop finding in a file the session did not touch is reported, not fixed: it may be the
user's or another session's work.

## Adding a step

- `run(cmd)` or `on(globs, cmd)`: both declare `effect = "read"`. A step without an effect
  makes `--safe` refuse the whole run.
- A check that can also rewrite → `formatters`, with `formatter(checkCmd, fixCmd)`. Its
  `unfixable` excludes keep fixers off anything a changed byte would re-run or corrupt.
- Add a good and a bad sample in `.mise/hk-tests.pkl`. A refusing sample alone also passes
  when the script merely crashes. Samples run in a sandbox: scripts are called through
  `{{root}}` and must not ask git where the repo is.
- One file at a time → `perFile`. Judges the tree (a deleted file or renamed data key can
  break an untouched one) → `treeWide` (no glob, commit) **and** `treeWideOnChange` (glob).
- Reads the git index instead of its file arguments → `pre-commit` only.
- More than one command → a script in `.mise/tasks/lint/`.
- Binary files are skipped unless `allow_binary = true` (ciphertext needs it).
- `.chezmoiscripts/` is judged only when changed: editing one re-runs it on every machine.
- `hypr-lua` needs the deployed `~/.config/hypr`, so it sits behind the `full` profile.
- Check the coverage with `hk check --all --plan --safe --profile full`.

## Rendering

chezmoi walks the whole source tree (`.git`, `.remember` included) to render anything, so a
temp file vanishing mid-walk fails it. Scripts here call `chezmoi_retry` from
`.mise/lib/render.sh`, with `--file` rather than stdin.
