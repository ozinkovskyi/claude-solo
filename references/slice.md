# Stage: slice — build one slice

One slice per run: select → plan → (QA tests) → build → verify → (review, QA run) → (acceptance)
→ record → commit. The roles that run depend on the slice's risk — see `roles.md`. Most of the
project's time is spent here, so this stage must stay fast: an `S` slice without `🔴` runs with
no agents at all.

## Gate

- `docs/PLAN.md` missing → «run `/solo plan`».
- The working tree has changes that are not from this slice → show `git status --short` and ask
  one `AskUserQuestion`: «Commit them as WIP first» / «Stash them» / «Include them in this slice».
  Never discard the user's changes. A WIP commit that the pre-commit hook blocks (red gate) →
  ask once more; only on a yes, commit with `SOLO_GATE_SKIP=1 git commit …` (the guard hook asks
  the user to approve it) and say so in the body.
- No `scripts/gate.sh` or no `.githooks/pre-commit` (a project from before the gate) → one
  `AskUserQuestion`: «Add the gate now (Recommended)» — do `skeleton.md` step 7 and commit
  `chore: add solo gate` — / «Continue without it» (the gate is then the `CLAUDE.md` commands,
  run by you).
- The gate files exist, but `git config core.hooksPath` is not `.githooks` or a hook file is not
  executable (for example a fresh clone) → the gate is off. Say so and ask one confirm question;
  on a yes, `git config core.hooksPath .githooks` and `chmod +x` the hooks and `scripts/gate.sh`.
- Stale QA locks: run `../scripts/qa-lock.sh prune` (it removes only locks whose slice commit
  exists).

## Protocol

1. **Select.** An argument `Sxx` → that slice. Otherwise a `[~]` slice, or a row that is `[x]`
   only in the working tree (`git diff HEAD -- docs/PLAN.md`: its commit did not happen) —
   resume it, see *Resume* below. Otherwise the first `[ ]` slice in the current version whose `after`
   dependencies are done. Nothing open → go to the handoff with the milestone pointer
   (`/solo tidy`). Open slices exist, but every one waits on an unmet `after` → list each with
   its unmet ids and ask one `AskUserQuestion`: «Build <the first unmet dependency> first
   (Recommended)» / «Build <Sxx> anyway» / «Re-plan» (→ `/solo plan`).
2. **Roles.** Read `roles` from the PLAN frontmatter and pick the set for this slice from
   `roles.md`. Print the one-line set.
3. **Load context:** `CLAUDE.md`, the slice row, the SPEC parts that it `Covers`,
   `docs/DECISIONS.md`. Read only the code that the slice touches — search, do not scan the repo.
4. **Plan.**
   - **No architect:** a plan in ≤10 lines — the files, the approach, the test, how you will
     check `Done when`; for an `M` slice also the **interface the tests use** (see the
     architect's format in `../agents/solo-architect.md`).
   - **Architect:** dispatch `solo-architect` with the brief from `roles.md`. Show its options
     and plan compactly.
   - **Auto-go:** size `S`, no `🔴`, no open decision → print the plan and start; no question.
   - **Otherwise** one `AskUserQuestion`: the architect's options (recommended first), or
     «Go (Recommended)» / «Change the approach» / «Split the slice», and, only when an SDD
     trigger from `SKILL.md` holds, «Hand this slice to SDD».
   - Bigger than `M` → split it in `docs/PLAN.md` (`S05` → `S05a`, `S05b`) and build only the
     first part.
5. **Mark `[~]`** in `docs/PLAN.md` (no commit yet), so a `/clear` in the middle can resume.
6. **QA tests first** (when the set has it): `../scripts/qa-lock.sh snapshot <Sxx>`, dispatch
   `solo-qa` in TESTS mode, then run the QA post-check from `roles.md` — test paths only, red
   for the right reason, the PO decisions, then `../scripts/qa-lock.sh lock <Sxx> <files>`.
7. **Build** — you are the developer.
   - With QA tests: write code until they are green. **Never edit a locked QA test.** A QA test
     that looks wrong (it contradicts the SPEC or the interface) → stop and ask one
     `AskUserQuestion`: «Send it back to QA with the reason (Recommended)» / «Keep the test, I
     change the code» / «Drop the test» (the reason goes in the commit body). After QA changes a
     test: run the post-check again and lock again.
   - Your own unit tests go in separate files, never in the locked ones.
   - Design the code by `solid.md`: one responsibility for each function and module; external
     services, the clock and random values behind small interfaces that tests can fake. Apply it
     to the code of this slice only; a design problem in other code goes to `## Chores`.
   - Without QA tests: a `🔴` slice is always test-first; other slices get a test where the logic
     is non-trivial or a regression would be silent. Pure UI wiring may go without a test — say
     so in the handoff.
   - Follow `CLAUDE.md` and the existing code. No new dependency without a reason; a notable one
     gets a `DECISIONS` line. New ideas go to `## Later` in `docs/PLAN.md`, not into this slice.
8. **Verify — both parts:**
   1. The gate: `scripts/gate.sh` is green, and `../scripts/qa-lock.sh check <Sxx>` passes when
      the slice has a lock.
   2. A real run: start the app and check every `Done when` item — curl or CLI output, or a
      browser check (Playwright or Chrome tools when available; otherwise tell the user exactly
      what to click and look at). Keep short evidence.
   Still red after 3 honest attempts → stop and use the loop-back handoff: what fails, what you
   tried, the options (split / change the approach / the user looks).
9. **Review and QA run** (when the set has them) — start both in the same message:
   - the review per `roles.md`, range `--uncommitted`, with
     `--focus "Slice <Sxx> of docs/PLAN.md: check its Done when."`; for `🔴` add
     `This slice is 🔴: look hard at auth, money, data loss and abuse.`;
   - `solo-qa` in RUN mode.
   Then verify the findings, ask, and fix as `roles.md` says. After a fix: step 8 again.
10. **Acceptance** (`🔴`, or when the set has it): show the evidence — the `Done when` results,
    the review and QA-run summary, what was fixed and deferred — and ask one `AskUserQuestion`:
    «Accept <Sxx> (Recommended)» / «Something is wrong — I will describe it» (→ loop-back) /
    «I try it first» (print the try-it command and wait for the answer).
11. **Record:**
    - `docs/PLAN.md`: `[~]` → `[x]`. Change later slices only if this one changed them.
    - `docs/DECISIONS.md`: one line for each choice that is hard to reverse (data shape,
      external service, notable dependency, the architect's decision line):
      `**D-00N** (S05) — decision — why — revisit if <trigger>`.
    - `docs/SPEC.md`: only if reality contradicted it (a small edit; mention it in the handoff).
    - `CLAUDE.md`: if a new command or convention appeared.
12. **Commit** — one commit with the code, the QA tests and the docs. Git's pre-commit hook runs
    the gate and checks the staged QA tests against the lock; when it blocks, fix the cause —
    never bypass it. Subject
    `slice(S05): <title>`, a body of 1–3 lines plus a roles line when roles ran (for example
    `Roles: QA 6 tests · review codex 3 (2 fixed, 1 chore) · QA run 0`), trailer
    `Solo-Slice: S05`. After the commit: `../scripts/qa-lock.sh clear <Sxx>`.
13. **Structural self-check** — the base 5, plus one item for each role that ran:
    (1) the gate is green — the output is in hand; (2) every `Done when` item was checked by a
    real run — evidence in hand (or the user confirmed); (3) the PLAN row is `[x]`; (4) the
    commit exists with the `Solo-Slice` trailer; (5) `git status` is clean;
    (+QA tests) the lock check passed before the commit and the lock is cleared;
    (+review) the review output is in hand, the reviewer is named, every finding is fixed,
    deferred or dropped; (+QA run) the RUN output is in hand and its findings are resolved;
    (+acceptance) the user accepted. Fix and re-check ≤2 cycles; report anything unresolved.
14. **Handoff** — compute the tidy counter as in `SKILL.md` (State detection, step 5):
    - counter ≥ `tidy_every` → variant «Tidy due»: `/solo tidy` ↳ or `/solo slice` (postpone);
    - no open slices left in the version → `/solo tidy` (milestone tidy);
    - otherwise → forward: `/solo slice` with the next id and title, ↳ or `/solo tidy` early.
    *What I did* has the roles line. Review: `git show --stat HEAD`, the PLAN row, and one
    concrete action to try in the app.

## Resume

A `[~]` slice after a `/clear`: look at `git status`, the diff and
`../scripts/qa-lock.sh list <Sxx>`. A lock exists → QA tests are done; continue at step 7.
No lock and the set has QA → start at step 6. A row that is `[x]` only in the working tree
(`git diff HEAD -- docs/PLAN.md`) → the commit did not happen: run step 8, then continue at
step 12. Say in one line where you resume.
