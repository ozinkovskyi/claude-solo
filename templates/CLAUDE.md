# <Project name>

<One sentence: what it is and for whom.>
Idea: `docs/IDEA.md` · Plan and decisions: `docs/PLAN.md`

## Commands

- Dev: `<command>`
- Test (all): `<command>`
- Test (one): `<command> <path or pattern>`
- Lint / format: `<command>`
- Build / typecheck: `<command>`
- Gate (all checks; git's pre-commit hook runs it before every commit): `scripts/gate.sh`

## Structure

- `src/features/<feature>/` — one folder for each feature of the product
- `src/shared/` — the code that two or more features use · `src/adapters/` — external services
- `<dir>/` — <what lives here>

## Conventions

<!-- Only rules the code does not already show. Keep it short. -->
- Tests: `<dir and file pattern, e.g. tests/**/*.test.ts>` — QA writes new files here
- Design: SOLID at solo scale — one responsibility for each module; external services, the clock
  and random values behind small interfaces; no abstraction without a second case or a test need
- Names and folders: each name tells what the code does (a verb for a function, a noun for a
  type, no `utils` or `helpers`); one folder for each feature; the same suffix for one role
- …

## Workflow

Solo loop: the owner designs and writes the plan; bare `/solo` picks the next stage. Before each
stage, show «What I will do» and wait for «go» — no option menus. Commit per stage:
`stage(Sxx): <title>` with trailer `Solo-Stage: Sxx`. New ideas go to `docs/PLAN.md` → Later, not
into the current stage. Write docs, commit messages and code comments in ASD-STE100 Simplified
Technical English. Never edit a test locked by QA (`.git/solo-qa/`); never bypass the pre-commit
hook without the owner's OK.
