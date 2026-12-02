# Utility: fix — a bug, fast and pinned

`/solo fix <what is broken>`. Works at any point. The only gate is a git repo. No talk before it:
the owner already said what to fix. Write a long or dictated text as a structured prompt first
(`structured-prompt.md`).

1. **Reproduce.** Find the shortest way to see the bug: a command, a request, a test. Cannot
   reproduce → ask the owner for the steps in one plain line; still cannot → stop and report.
2. **Find the root cause before the fix.** Follow the failing path backward from the symptom to
   the first wrong value. Do not patch the symptom where it appears if the cause is upstream.
3. **Pin it.** Write a test that fails because of the bug (if the layer has tests; otherwise a
   scripted repro). Run it and see it fail for the right reason.
4. **Minimal fix.** No refactors on the side — they go to `## Later` in `docs/PLAN.md`. If the
   root cause is a design problem (`solid.md`), fix the bug minimally now and add the refactor to
   `## Later` with the cost that it removes.
5. **Verify.** The pinning test passes, the gate (`scripts/gate.sh`, or the `CLAUDE.md` commands
   when it is missing) is green, and a quick real run of the affected flow works.
6. **Trace.** If the bug shows a gap in a stage's `Done when`, add the missing line and mark it
   `(added by fix)`.
7. **Commit**: `fix: <short>` with trailer `Solo-Fix: <stage id or none>`.
8. **Self-check (4)**: (1) the pinning test failed before the fix and passes after it — both
   outputs seen; (2) the gate is green; (3) the commit exists; (4) `git status` is clean.
9. **End block** (`handoff.md`): name the stage to resume.
