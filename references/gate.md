# The quality gate — checks as code, not as a promise

Install it in the first code stage (`stage.md` step 5), unless the owner removed it from the card.
A project without the gate runs the `CLAUDE.md` commands before each commit instead.

## Install

1. `scripts/gate.sh` from `../templates/gate.sh`: one `run` line for each check the stack has
   (format check, lint, typecheck, tests, build), with the exact commands that just worked. Delete
   the other lines. `chmod +x`. Run it: it must print only ✓ lines and exit 0.
2. `.githooks/pre-commit` from `../templates/pre-commit.sh` and `.githooks/pre-merge-commit` from
   `../templates/pre-merge-commit.sh`, both `chmod +x`. Then `git config core.hooksPath
   .githooks`. When `core.hooksPath` is already set to something else (another hook manager), ask
   the owner in one plain line before you change it.
3. `.claude/hooks/solo-guard.sh` from `../templates/solo-guard.sh`, `chmod +x`.
4. `.claude/settings.json`: the hook from `../templates/claude-settings.json`. The file exists →
   merge the `PreToolUse` entry and keep everything else.
5. Test: `.githooks/pre-commit; echo $?` → `0`. The guard:
   `echo '{"tool_name":"Bash","tool_input":{"command":"git commit --no-verify -m x"}}' |
   .claude/hooks/solo-guard.sh` → a JSON line with `"permissionDecision":"ask"`; with `"ls"` as
   the command → no output.
6. Git's hook works at once. Claude Code reads its own hooks when a session starts: the guard is
   active after a restart. Say so in the end block.

## What it does

- Before every commit, git runs `.githooks/pre-commit`: locked QA tests must be committed as QA
  wrote them; the working tree must equal the commit; `scripts/gate.sh` must pass.
- The guard hook asks the owner before `--no-verify`, `SOLO_GATE_SKIP=1`, a change of the hooks
  path, an edit of the gate or of a locked QA test.
- The guard reads the words of each command on the command line. It does not ask for a command
  that only reads or runs a gate file, for the body of a heredoc, or for a text in quotes (a
  commit message). Thus the usual work of a stage runs without a question.
- A fresh clone has the gate files but not the hooks path → `git config core.hooksPath .githooks`.
