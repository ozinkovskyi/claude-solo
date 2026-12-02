# Command: stage — talk, then build one stage

One stage per run: select → talk → «go» → build → verify → record → commit → the talk of the next
stage. The owner designs; Claude builds what the owner accepted.

## Gate

- No `docs/PLAN.md` → one line: «Tell the plan first (`/solo plan`).» Stop.
- The working tree has changes that are not from this stage → show `git status --short` and ask in
  one plain line whether to include them in this stage or to commit them first as WIP. Never
  discard the owner's changes.
- `.git/solo-qa/` exists → run `../scripts/qa-lock.sh prune` (it removes only stale locks).

## Protocol

1. **Select.** An argument `Sxx` → that stage. Otherwise a stage in `talk` or `building` (see
   *Resume*). Otherwise the first `todo` stage. Nothing open → «The plan is done» and ask for the
   next stages in one plain line (→ `plan`, append mode).
2. **Talk.** Set the status to `talk` (no commit). Then, by the `Talk` column:
   - **`ask the owner`**, no details on disk yet → ask for the details in one plain line, for
     example «Tell me how you see the core engine.» Stop. When the owner answers: write the
     answer as a structured prompt (`structured-prompt.md`), record it under `### Sxx` → `Details`,
     then show the card below.
   - **`Claude proposes`** → one recommendation as a table: each line has the choice and the
     reason (`talk.md`). One line on what stays open for a later stage. Stop. When the owner
     accepts: record it in `## Decisions`. A stage that is only a decision (for example the stack)
     is now `done` — go to step 8. A stage that also builds code → show the card next, and wait
     for «go» (unless the owner said «go» with the acceptance).
   - **`—`** → the card. Stop.

   **The card** — in the owner's language:
   - «What I will do»: 4–10 concrete bullets — the files and folders, the commands, the tests.
     Small details with a sane default are decided here; the owner can change them.
   - «Done when»: 1–3 checks a person can see when they run it.
   - A stage that changes what a user sees or does → one line before the last line: «A UX/UI
     designer is available: `/solo designer`.» Never run the designer without the owner.
   - A stage larger than about 3 hours → say so, and show in the card a split into two stages
     (`Sxxa`, `Sxxb`). The owner decides; on «go», change the table and build the first part.
   - The last line: «Say "go", or tell me what to change.»

   Do not wait when the owner already said «go» for this stage, or said «build the next stages
   without a talk».
3. **Go.** The owner says «go» / «делай» / «ок» → set the status to `building` and write
   `Done when` into the stage section. Any other answer → apply it (a long answer:
   through its structured prompt), show only the changed lines of the card, and wait again.
4. **Build** — you are the developer.
   - Follow `CLAUDE.md` and the existing code. Read only the code that the stage touches.
   - Design by `solid.md`: one responsibility for each module; external services, the clock and
     random values behind small interfaces that tests can fake. Apply it to this stage's code only.
   - Name and place the code by `names-and-folders.md`: each new name tells what the code does,
     and a new file goes into the folder of its feature. Do not rename or move other code.
   - Tests: write a test where the logic is not trivial or a regression would be silent. Auth,
     money, data loss or security → test first.
   - No new dependency without a reason; a notable one gets a line in `## Decisions`. New ideas go
     to `## Later` in `docs/PLAN.md`, not into this stage.
   - The owner asked for a role («QA on this stage», «review it», «research X», «designer»,
     «check the UX») → `roles.md`.
5. **No gate yet.** A project from solo ≤ 0.5, or one where the owner removed the gate, has no
   `scripts/gate.sh`: add «install the gate (`gate.md`)» to the card once; the owner can remove it.
   **The first code stage** (the repo has no app code yet). Its card includes, unless the owner
   removes them: the project structure (the official generator, non-interactive, when one exists),
   the folder architecture by feature (`names-and-folders.md`, recorded in `CLAUDE.md` →
   `Structure` and in `## Decisions`), a formatter and a linter, a test runner, one smoke test of
   the thinnest path, `.gitignore` (`.env` ignored), `CLAUDE.md` from `../templates/CLAUDE.md`
   with the commands that worked, and the gate from `gate.md`. No feature work in it: the first feature is the next stage.
6. **Verify — both parts:**
   1. The gate (`scripts/gate.sh`) or the `CLAUDE.md` commands are green. When the stage has a QA
      lock, `../scripts/qa-lock.sh check <Sxx>` passes.
   2. A real run: start the app and check every `Done when` item — curl or CLI output, or a browser
      check (Playwright or Chrome tools when available; otherwise tell the owner what to click).
      Keep short evidence.
   Still red after 3 honest attempts → stop. Tell the owner what fails and what you tried. Wait.
7. **Record:**
   - `docs/PLAN.md`: the status is `done`; a `Result` line in the stage section (what was built,
     the commit).
   - `## Decisions`: one line for each choice that is hard to reverse — `**Sxx** — decision — why`.
     A project from solo ≤ 0.5 with `docs/DECISIONS.md` → write there instead.
   - `CLAUDE.md`: when a new command or convention appeared.
   - `docs/IDEA.md`: only when reality contradicted it — a small edit; say it in the end block.
8. **Commit** — one commit with the code and the docs. Subject `stage(Sxx): <title>`, a body of
   1–3 lines, trailer `Solo-Stage: Sxx`. The first commit of the project also holds
   `docs/IDEA.md` and `docs/PLAN.md`. A decision-only stage commits only the docs; when the next
   stage starts at once, its commit can hold them instead. When the pre-commit hook blocks, fix
   the cause — never bypass it.
9. **Self-check (5)**: (1) the gate or the commands are green — the output is in hand (a
   decision-only stage: n/a); (2) every `Done when` was checked by a real run — evidence in hand;
   (3) the stage is `done` in `docs/PLAN.md`; (4) the commit exists with the `Solo-Stage` trailer;
   (5) `git status` is clean. Fix and re-check ≤ 2 cycles; report anything unresolved.
10. **End block** (`handoff.md`), then, in the same reply, step 2 for the next `todo` stage.

## Resume

- A stage in `talk` → show the card, the proposal or the question again, briefly, and wait.
- A stage in `building` → look at `git status` and the diff. Say in one line where you resume.
  Continue at step 4, or at step 6 when the code looks complete.
