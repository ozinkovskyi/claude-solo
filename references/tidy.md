# Stage: tidy — review and clean up

Runs every `tidy_every` slices (default 4) and at the end of a version. It gives the recent work a
fresh pair of eyes, then cleans up and syncs the docs, so speed does not turn into a mess. It
replaces SDD's per-feature `review` + `ship`.

## Gate

- `docs/PLAN.md` missing → «run `/solo plan`».
- Dirty working tree → same question as in `slice.md`.
- No `slice(` commits since the last `tidy:` commit → say so and go to the handoff.

## Protocol

1. **Range.** `base` = the newest `tidy:` commit, else the oldest `plan:` commit (`git log --reverse --format=%H --grep='^plan:' | head -1`). Show
   `git log --oneline <base>..HEAD` and `git diff --stat <base>..HEAD`.
2. **Cross-model review** of the whole range, per «Review and findings» in `roles.md`, with
   `--base <base>`. A different model reads the work, because a model that reviews its own code
   shares its blind spots. The reviewer is `review_with` in the PLAN frontmatter: `codex`
   (default) | `claude` | `both`. Codex runs as
   `<this skill's base dir>/scripts/codex-review.sh --base <base>` (read-only sandbox, no session
   files); the Claude reviewer is `solo-reviewer` with the `--print-brief` output. Slices that
   had their own review are reviewed again here: tidy looks for problems across slices.
3. **Verify the findings** yourself: open each line. Drop false positives and say which ones —
   the other model can be wrong too.
4. **Choose.** One multi-select `AskUserQuestion` — the findings to fix now (high ones marked as
   recommended in their description). Not selected: high/med → `## Chores` in `docs/PLAN.md`;
   low → dropped, listed in the handoff.
5. **Fix** the selected ones; run the gate from `CLAUDE.md`.
6. **Docs sync:** run the `CLAUDE.md` commands (do they still work?); is `docs/SPEC.md` still
   true (after a pivot, update Core loop / Outcomes and re-check PLAN coverage)?; any
   `DECISIONS` «revisit if» trigger that fired → tell the user; reorder `docs/PLAN.md` if the
   review changed priorities.
7. **SDD check:** if an upcoming slice meets an SDD trigger from `SKILL.md`, recommend it in the
   handoff.
8. **Commit**: `tidy: <short summary>`; the body lists fixed / deferred / dropped findings. If
   nothing changed, commit with `--allow-empty` — the `tidy:` commit is the counter's marker.
9. **Structural self-check (6)**: (1) the review ran — its output is in hand, with the reviewer
   named (and the fallback reason, if any); (2) the gate is green; (3) every finding is fixed,
   deferred to PLAN or dropped with a reason; (4) the `CLAUDE.md` commands were re-run; (5) the
   `tidy:` commit exists; (6) `git status` is clean. Fix and re-check ≤2 cycles; report anything
   unresolved. *What I did* names the reviewer: «review: codex — 6 findings, 1 false positive».
10. **Handoff:** forward → `/solo slice` (next id + title). No open slices in the version →
    **Milestone** variant: «v1 done» — try it for real or deploy it, then `/solo plan` for v2.
