# Command: qa — a review by another model, then the fix

The QA has two forms:

- **In the loop** — phase 3 of `loop.md`, after each stage, with no owner. The reviewer reads the
  commits of the stage. A fresh `solo-developer` verifies the findings, fixes the true ones and
  makes the `qa:` commit («The fix in the loop», below).
- **On request** — `/solo qa`, «review the last stages». The owner selects the findings to fix
  («On request», below). Use it for commits that ran outside the loop, for example after
  `/solo build` or `/solo fix`.

`/solo tidy` (solo ≤ 0.7) is an alias. This command is not the QA role (`solo-qa`, «QA on this
stage»): the role writes and runs the tests of one stage (`roles.md`).

## Gate

- `docs/PLAN.md` missing → «Tell the plan first (`/solo plan`).»
- Dirty working tree → the same plain-line question as in `stage.md`. In the loop, the agent stops
  with `RESULT: BLOCKED` instead.
- No `stage(` or `slice(` commits since the last `qa:` or `tidy:` commit → say so and stop.

## On request — the protocol

1. **Range.** `base` = the newest `qa:` or `tidy:` commit (`tidy:` is from solo ≤ 0.7), else
   `root`: all of the commits, the first commit too. Show `git log --oneline <base>..HEAD` and
   `git diff --stat <base>..HEAD` (for `root`: `git log --oneline HEAD`, and
   `git diff --stat $(git hash-object -t tree /dev/null) HEAD`).
2. **Cross-model review** of the range, per «Review» in `roles.md`, with `--base <base>`. The
   reviewer: Codex when `command -v codex` succeeds, else the `solo-reviewer` agent. The owner can
   name the reviewer in words.
3. **Verify the findings** yourself: open each line. Drop false positives and name them.
4. **Show** the verified findings as a numbered list, each with the fix you recommend, high ones
   first. Stop. The owner says in words what to fix («fix 1 and 3», «all high»). What is not fixed:
   high/med → `## Later` in `docs/PLAN.md`; low → dropped, listed in the end block.
5. **Fix** the chosen ones; run the gate.
6. **Docs sync:** run the `CLAUDE.md` commands (do they still work?); is `docs/IDEA.md` still
   true?; is the status of each stage in `docs/PLAN.md` true?
7. **Commit**: `qa: <short summary>`; the body lists fixed / deferred / dropped findings. If
   nothing changed, commit with `--allow-empty` — the `qa:` commit marks the review.
8. **Self-check (5)**: (1) the review ran — its output is in hand, the reviewer named; (2) the
   gate is green; (3) every finding is fixed, deferred or dropped; (4) the `qa:` commit exists;
   (5) `git status` is clean.
9. **End block** (`handoff.md`), then `/solo` continues the loop: the talk of the next stage.

## The fix in the loop — the developer agent runs it

`solo-developer` runs these steps in QA mode, in a fresh context. The prompt gives the range, the
reviewer and the findings, word for word. You decide each finding without the owner, by the rules
below. Never change the scope of the stage, a decision or the plan of the owner to fix a finding.

1. **Read.** `CLAUDE.md`, the stage section `### Sxx` in `docs/PLAN.md`, `## Decisions`, and
   `git log --oneline <range>`. From the skill folder: `references/ste.md`, `references/solid.md`
   and `references/names-and-folders.md`.
2. **Gate.** `git status --short` shows a change, and the last commit is the commit of the stage
   or of an earlier phase of this loop → the change comes from a QA agent that stopped: continue
   from it. Any other change → `RESULT: BLOCKED`. Never discard it.
3. **Verify** each finding: open the line, or repeat the step that it names. A false finding →
   dropped, with the reason.
4. **Decide** each true finding:
   - **fix** — the problem is in the code of the range (it can hold earlier stages too), and a
     small change solves it;
   - **Later** — a high or medium finding that needs a new stage, a design choice of the owner, or
     a large change. Add one line to `## Later`:
     `(qa of Sxx) <the finding> — <the fix that you recommend>`;
   - **dropped** — a low finding or a style nit.
   A finding on the gate files (`scripts/gate.sh`, `.githooks/`, `.claude/hooks/`,
   `.claude/settings.json`) → **Later**, also when it is small: the owner changes the gate, and
   the guard asks the owner before such an edit.
5. **Fix.** Add a test when a regression would be silent. Run the gate (`scripts/gate.sh`, or the
   `CLAUDE.md` commands). Still red after 3 honest attempts → stop. Leave the changes
   uncommitted. `RESULT: BLOCKED` with what fails and what you tried.
6. **Docs sync:** the `CLAUDE.md` commands still work; `docs/IDEA.md` is still true; the status
   of each stage in `docs/PLAN.md` is true.
7. **Record.** Add a `QA` line to the stage section: the reviewer and the numbers, for example
   «Codex: 5 findings — 2 fixed, 1 in Later, 2 dropped».
8. **Commit**: `qa: <short summary>`, with the attribution lines that the session uses. The body
   lists the fixed, the deferred and the dropped findings. When the pre-commit hook blocks, fix the
   cause. Never bypass it.
9. **Self-check (5)**: (1) each finding is fixed, in `## Later` or dropped, with a reason; (2) the
   gate is green, and the output is in hand; (3) the `QA` line is in the stage section; (4) the
   `qa:` commit exists; (5) `git status` is clean.
10. **The report** — the format of `../agents/solo-developer.md` → «The report».
