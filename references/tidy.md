# Utility: tidy — a review by another model, then cleanup

Runs only when the owner asks (`/solo tidy`, «review the last stages»). The end block offers it in
one line after 4 stages.

## Gate

- `docs/PLAN.md` missing → «Tell the plan first (`/solo plan`).»
- Dirty working tree → the same plain-line question as in `stage.md`.
- No `stage(` or `slice(` commits since the last `tidy:` commit → say so and stop.

## Protocol

1. **Range.** `base` = the newest `tidy:` commit, else the first commit of the project. Show
   `git log --oneline <base>..HEAD` and `git diff --stat <base>..HEAD`.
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
7. **Commit**: `tidy: <short summary>`; the body lists fixed / deferred / dropped findings. If
   nothing changed, commit with `--allow-empty` — the `tidy:` commit marks the review.
8. **Self-check (5)**: (1) the review ran — its output is in hand, the reviewer named; (2) the
   gate is green; (3) every finding is fixed, deferred or dropped; (4) the `tidy:` commit exists;
   (5) `git status` is clean.
9. **End block** (`handoff.md`), then the talk of the next stage.
