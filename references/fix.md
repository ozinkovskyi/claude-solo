# Utility: fix — a bug, fast and pinned

`/solo fix <what is broken>`. Works at any point of the loop. The only gate is a git repo.

1. **Reproduce.** Find the shortest way to see the bug: a command, a request, a test. Cannot
   reproduce → ask the user one question for the steps; still cannot → stop and report.
2. **Find the root cause before the fix.** Follow the failing path backward from the symptom to
   the first wrong value. Do not patch the symptom where it appears if the cause is upstream.
3. **Pin it.** Write a test that fails because of the bug (if the layer has tests; otherwise a
   scripted repro). Run it and see it fail for the right reason.
4. **Minimal fix.** No refactors on the side — they go to `## Chores` in `docs/PLAN.md`. If the
   root cause is a design problem (`solid.md`), fix the bug minimally now and add the refactor
   to `## Chores` with the cost that it removes.
5. **Verify.** The pinning test passes, the gate (`scripts/gate.sh`, or the `CLAUDE.md` commands
   when it is missing) is green, and a quick real run of the affected flow works. A bug in a `🔴`
   area (auth, money, user data, security) → also a review with `--uncommitted` per
   `roles.md` before the commit.
6. **Trace.** If the bug shows a gap in a slice's `Done when` or in a SPEC outcome, add the
   missing line and mark it `(added by fix)`.
7. **Commit**: `fix: <short>` with trailer `Solo-Fix: <slice id or none>`.
8. **Structural self-check (4)**: (1) the pinning test failed before the fix and passes after it
   — both outputs seen; (2) the gate is green; (3) the commit exists; (4) `git status` is clean.
9. **Handoff** — the Utility variant: `/clear` optional; Run next = the stage that bare `/solo`
   would pick, named explicitly (for example `/solo slice S06`).
