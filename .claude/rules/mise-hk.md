---
paths:
  - ".mise/**"
  - "hk.pkl"
---

# mise + hk

mise pins the tools. Hand-run tasks and hooks are separate: **no mise task calls hk**.

| Trigger | Runs | Scope | Defined in |
|---|---|---|---|
| `mise run lint` | linters and parsers, no formatting | whole tree | `.mise/` |
| `mise run format` | formatters, rewrites | whole tree | `.mise/` |
| `git commit` | hk `pre-commit`, check-only | index; tree-wide steps always run | `hk.pkl` |
| `git commit` | hk `commit-msg` | subject ≤80 chars, no trailing period | `hk.pkl` |
| Claude edit / Stop | `.claude/hooks/hk-edit.sh`, `hk-stop.sh` | edited file / uncommitted files | `hk.pkl` |
| by hand | `hk check --safe`, `hk fix` | uncommitted files | `hk.pkl` |

Only hk checks `*.age` headers, shebangs, formatting and hygiene (whitespace, BOM, line
endings, merge markers, case conflicts).

A Stop finding in a file the session did not touch is reported, not fixed: it may be the
user's or another session's work.

## Adding a check

A linter goes in both places, a formatter too: a mise task and an hk step.

- **Logic** of more than one command → one script both call: `.mise/tasks/lint/` when it is also
  a task (with no file argument it checks the whole tree), `.mise/lib/` when only hk or another
  script runs it. Shared scripts never call hk.
- **File selection**: a mise task lets the tool find its own files and puts excludes in the
  tool's config (`.ruff.toml`, `.taplo.toml`, `.editorconfig` for `shfmt`, `.styluaignore`, `.prettierignore`).
  `.mise/lib/files.sh` only for a tool that cannot. `hk.pkl` has its own globs: keep them in step.
  A new root config must be a dotfile, or chezmoi deploys it.
- **Check what a formatter picks up** before running it (`shfmt -f .`, `taplo fmt --check`):
  on its own `shfmt` takes zsh and `ruff` takes Markdown code blocks.
- **mise**: add the task to `depends` of `lint` or `format` in `.mise/config.toml`. A linter
  never checks formatting.

### hk step

- `run(cmd)` or `on(globs, cmd)`: both declare `effect = "read"`. A step without an effect
  makes `--safe` refuse the whole run.
- A check that can also rewrite → `formatters`, with `formatter(checkCmd, fixCmd)`. Its
  `unfixable` excludes keep fixers off anything a changed byte would re-run or corrupt.
- One file at a time → `perFile`. Judges the tree (a deleted file or renamed data key can
  break an untouched one) → `treeWide` (no glob, commit) **and** `treeWideOnChange` (glob).
- Reads the git index instead of its file arguments → `pre-commit` only.
- Binary files are skipped unless `allow_binary = true` (ciphertext needs it).
- `.chezmoiscripts/` is judged only when changed: editing one re-runs it on every machine.
- Check the coverage with `hk check --all --plan --safe`.

## Rendering

chezmoi walks the whole source tree (`.git`, `.remember` included) to render anything, so a
temp file vanishing mid-walk fails it. Scripts here call `chezmoi_retry` from
`.mise/lib/render.sh`, with `--file` rather than stdin.
