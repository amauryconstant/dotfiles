#!/usr/bin/env bash
# Stop hook: refuse to end a session while a Claude worktree holds work not on main.
#
# The chezmoi source tree is the single source of truth; chezmoi diff/apply read it,
# not .claude/worktrees/*. Worktrees/branches are fine for research or testing
# (branch names research/* or test/*), everything else is merged into main
# before the session ends. See CLAUDE.md "Worktrees & branches".
set -u

root=${CLAUDE_PROJECT_DIR:-$PWD}

# Loop guard: a second Stop after we already blocked once must pass.
[[ $(jq -r '.stop_hook_active // false' 2>/dev/null) == true ]] && exit 0

flagged=""
path=""
while IFS= read -r line; do
  case $line in
    "worktree "*) path=${line#worktree } ;;
    "branch "*)
      branch=${line#branch refs/heads/}
      [[ $path == "$root"/.claude/worktrees/* ]] || continue
      [[ $branch == research/* || $branch == test/* ]] && continue
      ahead=$(git -C "$root" rev-list --count "main..$branch" 2>/dev/null || echo 0)
      dirty=$(git -C "$path" status --porcelain 2>/dev/null | wc -l)
      if ((ahead > 0 || dirty > 0)); then
        flagged+=$'\n'"  $path ($branch): $ahead commit(s) not on main, $dirty dirty file(s)"
      fi
      ;;
  esac
done < <(git -C "$root" worktree list --porcelain 2>/dev/null)

[[ -z $flagged ]] && exit 0

cat >&2 <<EOF
Unmerged worktree work:$flagged
Merge into main before ending (git merge --ff-only, or cherry-pick if main moved), then
git worktree remove <path> && git branch -d <branch>. Keep a worktree only for research/test
(branch research/* or test/*), or tell the user why it stays.
EOF
exit 2
