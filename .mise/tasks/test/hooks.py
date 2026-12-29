#!/usr/bin/env python3
# MISE description="Feed sample inputs to the Claude guard hooks and the commit-msg check"
# MISE quiet=true
"""Nothing in the samples is executed: each is only text handed to a hook."""

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SECRET = "~/.config/claude/profiles/glm.json"
SESSION = "hooktest"

COMMITS = [
    (0, 'git commit -m "Fix a thing"'),
    (0, 'git commit -m "Block --no-verify and -n in the guard"'),
    (0, "git commit -m 'Mention HK=0 and HK_SKIP_STEPS'"),
    (
        0,
        "git commit -q -F - <<'EOF'\nBlock it\n\ngit commit --no-verify is refused\nEOF",
    ),
    (0, 'git commit -m "$(cat <<\'EOF\'\nSay --no-verify, don\'t "skip"\nEOF\n)"'),
    (0, "git commit -am 'x' && git log -n 3"),
    (0, "git commit -uno -m x"),
    (2, "git commit --no-verify -m x"),
    (2, "git commit -m x --no-verify"),
    (2, "git commit -n -m x"),
    (2, "git commit -nm 'x'"),
    (2, "git add a && git -C . commit -qn -m x"),
    (2, "HK=0 git commit -m x"),
    (2, "HK_SKIP_STEPS=qml git commit -m x"),
    (2, "export HK=0; git commit -m x"),
]

CATS = [
    (2, f"chezmoi cat {SECRET}"),
    (2, f"chezmoi cat {SECRET} 2>/dev/null"),
    (2, f"chezmoi cat {SECRET} > /tmp/x"),
    (2, f"chezmoi cat {SECRET}; echo x >/dev/null"),
    (2, f"chezmoi cat {SECRET} | wc -c"),
    (2, f"chezmoi cat {SECRET} >&2"),
    (2, f"echo a >/dev/null && chezmoi cat {SECRET}"),
    (0, f"chezmoi cat {SECRET} >/dev/null"),
    (0, f"chezmoi cat {SECRET} > /dev/null 2>&1"),
    (0, f"chezmoi cat {SECRET} &>/dev/null"),
    (0, f"chezmoi cat {SECRET} 1>/dev/null; echo $?"),
    (0, "chezmoi cat ~/.gitconfig"),
    (0, "git status"),
]

MESSAGES = [
    (0, "Add a thing"),
    (0, "Merge branch 'a long name " + "x" * 80 + "'"),
    (1, "Add a thing."),
    (1, "x" * 81),
]

failures = []


def expect(want, argv, label, payload=None, env=None):
    got = subprocess.run(
        argv,
        input=json.dumps(payload) if payload else "",
        text=True,
        capture_output=True,
        cwd=ROOT,
        env=env,
        check=False,
    ).returncode
    if got != want:
        failures.append(f"exit {got}, wanted {want}: {label!r}")


def bash(command):
    return {"session_id": SESSION, "tool_input": {"command": command}}


with tempfile.TemporaryDirectory() as tmp:
    # A private TMPDIR: the commit-skill marker must not leak into the real one.
    env = {**os.environ, "TMPDIR": tmp}
    guard = [str(ROOT / ".claude/hooks/require-commit-skill.sh")]
    cat = [str(ROOT / ".claude/hooks/guard-chezmoi-cat.sh")]

    expect(
        2, [*guard, "guard"], "commit before the skill", bash("git commit -m x"), env
    )
    mark = {"session_id": SESSION, "tool_input": {"skill": "commit"}}
    expect(0, [*guard, "mark"], "mark", mark, env)
    for want, command in COMMITS:
        expect(want, [*guard, "guard"], command, bash(command), env)
    for want, command in CATS:
        expect(want, cat, command, bash(command), env)

    message = Path(tmp) / "message"
    for want, subject in MESSAGES:
        message.write_text(subject + "\n")
        expect(
            want, [str(ROOT / ".mise/tasks/lint/commit-msg.sh"), str(message)], subject
        )

print("\n".join(failures), end="\n" if failures else "", file=sys.stderr)
sys.exit(bool(failures))
