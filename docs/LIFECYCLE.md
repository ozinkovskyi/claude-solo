# How Solo decides, step by step

[← Back to the README](../README.md) · [User guide](GUIDE.md)

This page uses [ASD-STE100](https://www.asd-ste100.org/) Simplified Technical English.

## 1. In one session

- One session does one stage. In the build loop, one session does one slice.
- Each stage does these steps:
  1. It reads the files on the disk.
  2. It does the work and asks you a small number of questions. The recommended option is first.
  3. It makes one commit.
  4. It prints `self-check: N/N` and then the handoff. The handoff is always last.
- After the handoff, type `/clear`. Then type the command from the handoff.
- Exception: a slice that stays red after 3 attempts stops. Do not type `/clear`. Tell Claude
  what to do in the same session.

## 2. Across sessions

- The skill keeps no state in the chat. All the state is on the disk: `docs/SPEC.md`,
  `docs/PLAN.md`, `docs/DECISIONS.md`, `CLAUDE.md`, the git history and `.git/solo-qa/`.
- Because of this, `/clear`, a restart or a new day loses nothing. Type `/solo`. It reads the
  disk and runs the next stage.
- A slice that stopped before its end has the mark `[~]`. `/solo` continues it. If the QA tests
  are already locked, it continues after the QA step.
- A slice whose commit did not occur (the row is `[x]` only in the working tree) also continues,
  at the commit step.

## 3. Nuances

- **After `skeleton`, restart Claude Code once** (`/exit`, then `claude`). The restart loads the
  guard hook. The git hook works immediately.
- **Use one session for one project at a time.** Two sessions read the same state and can select
  the same slice.
- You can run any stage by its name: `/solo slice S07`, `/solo tidy`.
- You can edit the docs at any time. The next stage reads the new text.
- Do not change the commit prefixes: `spec:`, `skeleton:`, `plan:`, `slice(Sxx):`, `tidy:`,
  `fix:`. `/solo` uses them to find the next stage.
- The skill does not push. You push.
- When Claude Code asks «solo guard: …», Claude wants to bypass the gate. Approve only what you
  asked for.
- For your own partial commits (`git add -p`), use `git commit --no-verify`.
- After a fresh clone, the git setting `core.hooksPath` is not there, so the gate is off. The next
  `/solo slice` finds this and offers a repair.
- With `review_with: codex`, the diff and the docs go to OpenAI. For private code, set
  `review_with: claude` in `docs/PLAN.md`.
- Use auto mode (`Shift+Tab`). Then a slice does not stop for permission prompts.
- You can write to the skill in any language. The skill always writes in ASD-STE100 English.

## 4. How `/solo` selects the next stage

The skill does these checks in this sequence. The first true check gives the stage.

1. `docs/SPEC.md` is missing → `spec`.
2. No commit subject starts with `skeleton:` → `skeleton`.
3. `docs/PLAN.md` is missing → `plan`.
4. A slice is `[~]`, or is `[x]` only in the working tree → `slice` (it continues that slice).
5. The tidy counter is equal to or more than `tidy_every` (default 4) → `tidy`.
   - The counter is the number of `slice(` commits after the last `tidy:` commit.
   - Before the first tidy, the counter starts at the first `plan:` commit.
6. An open `[ ]` slice is in the plan → `slice`.
7. No open slice is in the plan:
   - A slice commit is after the last tidy → `tidy` (the milestone tidy).
   - Otherwise, the version is done → the skill recommends `/solo plan` for the next version.

## 5. The lifecycle of a project

1. **`spec`** — Claude asks 1–3 rounds of questions and writes `docs/SPEC.md` (one page). You
   reject the wrong assumptions.
2. **`skeleton`** — You confirm the stack. If the spec does not give a stack, the architect gives
   options. Claude builds the smallest app that runs end to end, a smoke test and the gate.
3. **`plan`** — Claude writes slices `S01…`. Each slice has a size (`S` ≤ 1 h, `M` ≤ 3 h),
   «Done when» checks, and the 🔴 mark when it touches auth, money, user data or security. You
   accept or change the plan.
4. **`slice`** — one slice in each session (section 6).
5. **`tidy`** — after each 4 slices and at the end of the version (section 7).
6. **«v1 done»** — You use the product for real. Then `/solo plan` starts `## v2`.
7. **`fix <bug>`** — at any time. Then the loop continues.

## 6. The lifecycle of one slice

1. **Select.** Claude takes, in this sequence: the slice that you named, a slice to continue, or
   the first open slice whose `after` slices are done. If all open slices wait for other slices,
   Claude asks you.
2. **Select the roles.** The `roles` setting in `docs/PLAN.md` is `auto`, `off` or `full`. With
   `auto`, the size and the 🔴 mark decide:

   | Slice | Architect | QA tests first | Review | QA run | Your acceptance |
   |---|---|---|---|---|---|
   | `S` | — | — | in `tidy` | — | — |
   | `M` | only if research is necessary | ✓ | ✓ | — | — |
   | 🔴 | ✓ with options | ✓ | ✓ | ✓ | ✓ |

3. **Plan.**
   - `S` without 🔴: Claude writes a short plan and starts. It asks no question.
   - `M`: Claude writes a plan with the interface for the tests, and asks one question: go,
     change, or split.
   - 🔴: The architect gives 1–3 options. You select one.
   - A slice that is larger than `M`: Claude splits it and builds only the first part.
4. **Mark** the slice `[~]`.
5. **QA tests** (`M` and 🔴).
   1. Claude makes a snapshot of the changed files.
   2. QA writes the tests from the spec, before the code exists.
   3. Claude makes sure that QA changed only test files, and that each test fails for the
      correct reason.
   4. Claude asks you the «PO decisions» that QA found.
   5. Claude locks the tests.
6. **Build.** Claude writes the code until the tests and the gate pass. Claude designs the code
   by the SOLID principles, at solo scale: one responsibility for each module, and external
   services behind small interfaces. Claude cannot change a locked test. If a test looks wrong, Claude asks you: send it back to QA, keep it, or remove it.
7. **Verify.** `scripts/gate.sh` must pass. Claude also starts the app and checks each «Done when»
   item. After 3 failed attempts, Claude stops and asks you.
8. **Review and QA run.** `M` gets the review. 🔴 gets the review and the QA run, at the same time.
   - Claude verifies each finding and removes the false ones.
   - You select the findings to fix now.
   - Claude writes the other high and medium findings in `## Chores`.
9. **Acceptance** (🔴). You see the evidence. You accept the slice, or you tell Claude what is wrong.
10. **Record.** The row becomes `[x]`. Decisions that are difficult to change go into
    `docs/DECISIONS.md`.
11. **Commit.** Git does the checks in section 8. Then Claude removes the lock.
12. **Handoff.** Claude counts the slices after the last tidy. If the count is `tidy_every` or
    more, the handoff gives `/solo tidy`. If not, it gives the next slice.

## 7. The lifecycle of `tidy`

1. The range is all the commits after the last `tidy:` commit. Before the first tidy, it starts at
   the first `plan:` commit.
2. Codex (or the Claude reviewer) reads the range and gives a maximum of 10 findings.
3. Claude verifies each finding. You select the findings to fix.
4. Claude fixes them. Claude makes sure that the `CLAUDE.md` commands work and that the spec is
   still correct.
5. Claude makes a `tidy:` commit. This commit is the mark for the tidy counter, so it is an empty
   commit if nothing changed.

## 8. What git checks before each commit

1. **Locked QA tests.** Each test must be in the commit, exactly as QA wrote it, as a regular file.
   This check always runs.
2. **The working tree.** It must be equal to the commit: no unstaged changes and no untracked files.
3. **The gate.** `scripts/gate.sh` must pass.

`SOLO_GATE_SKIP=1` skips checks 2 and 3 for one commit. The guard asks you before Claude uses it.

## 9. Who decides

| You decide | The skill decides, and tells you |
|---|---|
| What to build, and what to remove from v1 | The next stage |
| The stack | The roles for each slice |
| The plan: the sequence, the cuts, the splits | To start an `S` slice without a question |
| The option for an `M` or 🔴 slice | To split a slice that is larger than `M` |
| The PO decisions that QA finds | To stop after 3 failed attempts |
| The findings to fix now | To remove false findings (it names them) |
| The acceptance of a 🔴 slice | To put unfixed findings in `## Chores` and new ideas in `## Later` |
| Each bypass of the gate | When `tidy` is necessary |
