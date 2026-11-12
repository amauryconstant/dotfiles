---
description: Review _plans, _research, _guides, _ai against the repo; maintain doc statuses and content, propose archives
argument-hint: [dir|file ...]
allowed-tools: Read, Edit, Glob, Grep, Bash(git log:*), Bash(git show:*), Bash(git ls-remote:*), Bash(git mv:*), Bash(git status:*), Bash(ls:*), Bash(mise run lint:*), AskUserQuestion, Task(subagent_type:Explore)
---

# Docs Review

Audit knowledge docs against the actual repo. Edit statuses/content directly; archive moves need confirmation.

Scope: `$ARGUMENTS` (dirs or files). Empty = `_plans`, `_research`, `_guides`, `_ai`.

Today: !`date +%F`

## Rules

- Active docs only. `archive/` is read for two checks: wrongly archived (unarchive?) and missing/malformed banner. Archives are evidence, not backlogs: never take work from them, never edit body beyond the banner.
- **Never edit `_ai/`** (vendored; `git subtree pull` only). Never touch `.age` files.
- Skip `_plans/OMARCHY.md` and `_research/omarchy/` (owned by `/omarchy-changes`).
- Edit minimally: change status/currency framing, stale paths and facts. Never rewrite research findings.
- No commits. Suggest `/commit` at the end.

## Status vocabulary

Line directly under the title: `**Status**: <value> (YYYY-MM-DD) — <evidence: commit hash / path:line>`

Values: `Not started` · `In progress` · `Blocked` · `LIVE reference` · `Decision record` · `Done → archive` · `Superseded → archive`.

Archive banner (replaces Status): `**Status**: **ARCHIVED <date>.** <why> Stale: <what>. Truth now: <path>.` (see `_research/archive/LLM_BACKENDS_RESEARCH.md`).

## Phase 1 — Inventory

List target docs; for each: `git log -1 --format=%cs -- <doc>` and current Status line (or missing).

## Phase 2 — Fan-out (parallel)

One `Explore` task per in-scope dir, all in a single message. Each task is read-only and returns, per doc:

1. current status → proposed status, with dated evidence (commit, `path:line`)
2. stale claims: referenced paths that no longer exist; retired tools (Waybar, swaync, wlogout, Wofi, hyprlock, polkit-gnome, zellij, kitty, opencode→Pi); versions vs `.chezmoidata/packages.yaml` / `mise.yaml`; plan tasks already implemented (grep repo + `git log`)
3. broken cross-links to other knowledge docs (including into `archive/`)
4. archive / unarchive candidate + reason

Prompt each agent with this shape and demand terse output: `doc | status now → proposed | evidence | stale claims (path:line → fix) | archive?`.

`_ai` agent instead checks: dirs vs the table in `_guides/VENDORED_SUBTREES.md`; last squash date per subtree (`git log --grep 'git-subtree-dir: _ai/<name>' -1 --format=%cs`); upstream head via `git ls-remote <remote> <branch>` vs the subtree's recorded `git-subtree-split`; `_ai/...` paths cited in `_research/QUICKSHELL_QML_API.md` and `.claude/rules/quickshell-qml.md` still exist. Report only; no edits.

## Phase 3 — Apply

Main session, sequential: for each finding, `Edit` the doc (status line, stale paths/facts). Replace an outdated "currency note" rather than stacking another. Fix cross-links. Update the `_guides/VENDORED_SUBTREES.md` table if `_ai` drifted (that file is ours).

## Phase 4 — Archive proposals

`AskUserQuestion` (multiSelect): each archive/unarchive candidate with its reason. For approved ones:

1. `git mv <dir>/X.md <dir>/archive/X.md` (reverse for unarchive)
2. write the banner
3. `Grep` the repo (excluding `_ai/`, `.git`) for the old path; fix every inbound reference (CLAUDE.md files, `.claude/rules/`, other docs)

## Phase 5 — Verify and report

Run `mise run lint`. Report per dir: doc · old status → new · edits; archives moved + refs fixed; `_ai` staleness with the `git subtree pull --prefix=_ai/<name> <remote> <branch> --squash` command; items needing user judgment. Point to `git diff` and `/commit`.
