# <Project name>

<One sentence: what it is and for whom.>
Spec: `docs/SPEC.md` · Plan: `docs/PLAN.md` · Decisions: `docs/DECISIONS.md`

## Commands

- Dev: `<command>`
- Test (all): `<command>`
- Test (one): `<command> <path or pattern>`
- Lint / format: `<command>`
- Build / typecheck: `<command>`
- Gate (all checks; git's pre-commit hook runs it before every commit): `scripts/gate.sh`

## Structure

- `<dir>/` — <what lives here>

## Conventions

<!-- Only rules the code does not already show. Keep it short. -->
- Tests: `<dir and file pattern, e.g. tests/**/*.test.ts>` — QA writes new files here
- Design: SOLID at solo scale — one responsibility for each module; external services, the clock
  and random values behind small interfaces; no abstraction without a second case or a test need
- …

## Workflow

Solo loop: bare `/solo` picks the next stage. One slice per session, `/clear` between stages.
Commit per slice: `slice(Sxx): <title>` with trailer `Solo-Slice: Sxx`. New ideas go to
`docs/PLAN.md` → Later, not into the current slice. Write docs, commit messages and code
comments in ASD-STE100 Simplified Technical English. Never edit a test locked by QA
(`.git/solo-qa/`); never bypass the pre-commit hook without the user's OK.
