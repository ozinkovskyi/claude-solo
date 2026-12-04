# Command: build — build one stage in a fresh context

The build is phase 2 of the loop (`loop.md`). In the loop, it starts after the «go» of the owner.
The owner can also start it alone with `/solo build [Sxx]`. Then the loop stops after the build:
no QA and no talk of the next stage.

## `/solo build [Sxx]` — the owner starts it

1. **Select** the stage: the argument, else the stage in `building`, else the stage in `talk`.
2. A stage in `talk` → the command is the «go» of the owner. This conversation has the card →
   do only the substeps 1–3 of `stage.md` step 3 (record the accepted card); do not start the
   loop. This conversation has no card (for example, after `/clear`) → show the card and its
   review (`stage.md` step 2), and wait for «go».
3. Run phase 2 of `loop.md`: the dispatch of `solo-developer`, the wait and the checks.
4. The end block (`handoff.md`). The next step line: «`/solo` continues the loop: the QA of Sxx.»
   Then stop.

## The build protocol — the developer agent runs it

`solo-developer` runs these steps in BUILD mode, in a fresh context. You are the developer. You
cannot talk with the owner: when a step needs the owner, stop with `RESULT: BLOCKED`.

1. **Read.** `CLAUDE.md`, `docs/IDEA.md`, the stage row and its section `### Sxx` in
   `docs/PLAN.md` (`Details`, `Plan`, `Done when`, `Review`) and `## Decisions`. Skip a file that
   does not exist (the first code stage writes `CLAUDE.md`); a project from solo ≤ 0.5 has
   `docs/SPEC.md` instead of `docs/IDEA.md`. From the skill folder: `references/ste.md`,
   `references/solid.md` and `references/names-and-folders.md`.
2. **Gate.**
   - The status of Sxx is not `building` → `RESULT: BLOCKED`: the owner did not say «go».
   - `git status --short`. The changes of `docs/PLAN.md` from the talk belong to this stage.
     A diff of this stage from an earlier build → continue from it: go to step 3, or to step 4
     when the code looks complete. Another change → `RESULT: BLOCKED`. Never discard it.
3. **Build** the accepted card. Do not change its scope.
   - Follow `CLAUDE.md` and the existing code. Read only the code that the stage touches.
   - Design by `solid.md`: one responsibility for each module; external services, the clock and
     random values behind small interfaces that tests can fake. Apply it to the code of the stage.
   - Name and place the code by `names-and-folders.md`: each new name tells what the code does,
     and a new file goes into the folder of its feature. Do not rename or move other code.
   - Tests: write a test where the logic is not trivial or a regression would be silent. Auth,
     money, data loss or security → the test first.
   - No new dependency without a reason; a notable one gets a line in `## Decisions`. A new idea
     goes to `## Later`, not into this stage.
   - **No gate yet** (no `scripts/gate.sh`): the card says to install it → install it by
     `gate.md`. The card does not say it → use the `CLAUDE.md` commands.
   - **The first code stage** (the repo has no app code yet): build what its card lists: the
     project structure, the folders by feature, a formatter, a linter, a test runner, one smoke
     test, `.gitignore`, `CLAUDE.md` from `../templates/CLAUDE.md`, and the gate (`gate.md`). Record the
     folder architecture in `CLAUDE.md` → `Structure` and in `## Decisions`.
   - A choice with a sane default → decide it, and write it in the `Decided:` line of the report.
     A choice that changes the design of the owner and has no default → `RESULT: BLOCKED`.
   - Never edit a locked QA test. Never bypass the gate.
4. **Verify — both parts:**
   1. The gate (`scripts/gate.sh`) or the `CLAUDE.md` commands are green. When the stage has a QA
      lock, `../scripts/qa-lock.sh check <Sxx>` passes.
   2. A real run: start the app and check each `Done when` item. Use curl, the CLI output, or a
      browser check (Playwright or Chrome tools when they are available). Keep short evidence.
      Stop each process that you started.
   Still red after 3 honest attempts → stop. Leave the changes uncommitted. `RESULT: BLOCKED`
   with what fails and what you tried.
5. **Record:**
   - `docs/PLAN.md`: the status of Sxx is `done`; a `Result` line in the stage section: what was
     built, and the evidence of the real run in a few words. The commit id goes into the report,
     not into the file.
   - `## Decisions`: one line for each choice that is hard to reverse — `**Sxx** — decision — why`.
     A project from solo ≤ 0.5 with `docs/DECISIONS.md` → write there instead.
   - `CLAUDE.md`: when a new command or convention appeared.
   - `docs/IDEA.md`: only when reality contradicted it — a small edit; tell it in the report.
6. **Commit** — one commit with the code and the docs. Subject `stage(Sxx): <title>`, a body of
   1–3 lines, the trailer `Solo-Stage: Sxx`, and the attribution lines that the session uses. The
   first commit of the project also holds `docs/IDEA.md` and `docs/PLAN.md`. When the pre-commit
   hook blocks, fix the cause. Never bypass it. You cannot make the commit → set the status of
   Sxx back to `building`, so that `/solo` continues the build, and stop with `RESULT: BLOCKED`.
7. **Self-check (5):** (1) the gate or the commands are green, and the output is in hand; (2) each
   `Done when` item was checked by a real run, and the evidence is in hand; (3) the stage is `done`
   in `docs/PLAN.md`; (4) the commit exists with the `Solo-Stage` trailer; (5) `git status` is
   clean. Fix and check again, at most 2 cycles. Report each item that stays open.
8. **The report** — the format of `../agents/solo-developer.md` → «The report».
