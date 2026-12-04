# How Solo decides, step by step

[← Back to the README](../README.md) · [User guide](GUIDE.md)

This page uses [ASD-STE100](https://www.asd-ste100.org/) Simplified Technical English.

## 1. One command, one reply

- Each command reads the files on the disk first. The chat holds no state.
- It writes your text as a structured prompt, shows it, and works from it.
- It does its work. It asks a question only when the work cannot continue, in one plain line.
- It reads again what it wrote and prints `Self-check: N/N`. It never hides a failure.
- It prints the end block. Then, in the same reply, it shows the talk of the next stage.
- One turn of the loop builds one stage. `/clear`, a restart or a new day loses nothing.
- After «go», each phase runs in a fresh agent. Claude cannot type `/clear`; a new agent has an
  empty context and reads the disk, with the same result.

The state is in `docs/IDEA.md`, `docs/PLAN.md`, `CLAUDE.md`, the git history and `.git/solo-qa/`.
The `Status` column of `docs/PLAN.md` shows where each stage is: `todo` → `talk` → `building` →
`done`. You can edit the docs at any time: the next command reads the new text. Use one session
for one project: two sessions can select the same stage.

## 2. How `/solo` selects the next step

`/solo`, `/solo next`, `/solo continue` and `/solo go` do these checks in this sequence. The first
true check gives the step.

1. `docs/IDEA.md` does not exist (and no `docs/SPEC.md` from solo ≤ 0.5) → `idea`.
2. `docs/PLAN.md` does not exist → `plan`.
3. A stage has the status `building` → the loop continues at the build.
4. The newest `stage(` commit changed code, and no `qa:` or `tidy:` commit comes after it → the
   loop continues at the QA.
5. A stage has the status `talk` → `stage` (it continues the talk).
6. A stage has the status `todo` → `stage` (the first such stage).
7. Each stage is `done` → Claude says «The plan is done» and asks for the next stages. Your answer
   goes to `plan`, which adds them.

Text without a command name follows the same logic. No idea yet → the text is the idea. No plan
yet → the text is the plan. Otherwise, the text is your answer in the current talk. A plan from
solo ≤ 0.5 with checkboxes also works: `[ ]` = `todo`, `[~]` = `building`, `[x]` = `done`.

## 3. The life of a project

1. **`idea`** — You tell the idea. Claude writes it as a structured prompt, records it in
   `docs/IDEA.md` and asks nothing.
2. **`plan`** — You tell the stages. Claude writes them as a structured prompt, records it in
   `docs/PLAN.md` and writes at most 5 remarks. You accept a remark, or you ignore it. The talk of the first stage starts at once.
3. **`stage`** — the loop: one stage in each turn (section 4). The first code stage prepares the
   project and the gate. The idea and the plan go into the commit of the first stage.
4. **The plan is done** — Claude asks for the next stages. `plan` adds them with the next ids.
5. **`review`**, **`build`**, **`qa`** — each phase of the loop also runs alone, when you type it.
6. **`designer`** — when you ask: a design in the talk of a stage, an audit after the build, or an
   audit of the whole product.
7. **`fix <bug>`** — at any time, when you ask. Then the loop continues.

## 4. The life of a stage

1. **Prepare.** Changes from outside this stage → Claude shows `git status --short` and asks:
   include them, or commit them first as WIP. Claude never discards your changes.
2. **Select.** The stage that you named, else a stage in `talk` or `building`, else the first
   `todo` stage.
3. **Talk.** The status becomes `talk`. By the `Talk` mode, Claude asks for the details, shows one
   proposal, or shows the card.
4. **Review of the card.** In the same reply, Codex (else `solo-reviewer`) reads the card. Claude
   verifies each finding and recommends «now» or «later». Then it stops: the loop waits only here.
5. **Go.** You say «go». The findings «now» go into the card, and the findings «later» go to
   `## Later`. The full card goes into the stage section, and the status becomes `building`. Any
   other answer changes the card or a recommendation, and Claude waits again.
6. **Build, in a fresh agent.** `solo-developer` reads the disk and writes the code and the tests
   by `CLAUDE.md`, SOLID at solo scale and self-descriptive names and folders. The gate (or the
   `CLAUDE.md` commands) is green, and an active QA lock passes `qa-lock.sh check`. The agent
   also starts the app and checks each «Done when» item.
7. **Record and commit.** The status becomes `done`, with a `Result` line. A choice that is hard to
   reverse goes into `## Decisions`. Commit: `stage(Sxx): <title>` with the trailer
   `Solo-Stage: Sxx`. When the gate is installed, git first checks the locked QA tests, the
   working tree and `scripts/gate.sh`.
8. **QA, in a fresh agent.** Codex reviews the commits of the stage. A new `solo-developer`
   verifies each finding, fixes the true ones, puts the large ones in `## Later`, drops the false
   ones, and makes the `qa:` commit (section 5).
9. **Stop when blocked.** An agent that is red after 3 honest attempts, or that needs your
   decision, reports `RESULT: BLOCKED`. The loop stops, and Claude tells you what fails.
10. **End.** The self-check and the end block. Then the talk of the next stage starts, with the
    review of its card.

A role runs only when you asked for it. Your session starts it before or after the build agent:
an agent cannot start an agent.

A decision-only stage (for example, the stack) ends after the talk. You accept the proposal.
Claude records it in `## Decisions` and commits only `docs/PLAN.md`.

**Resume.** A stage in `talk` → Claude shows the talk and the review again, briefly, and waits. A
stage in `building` → a new build agent reads `git status` and the diff and continues. A stage
commit without a `qa:` commit after it → the QA starts.

## 5. The life of a `qa` review

1. In the loop, it starts after each stage commit that changed code. `/solo qa` starts it on
   request.
2. No stage commit after the last `qa:` or `tidy:` commit → Claude says so and stops.
3. The range is the commits after the newest `qa:` or `tidy:` commit, or after the first commit.
4. Codex (or `solo-reviewer`) reads the range and gives at most 10 findings.
5. In the loop, a fresh `solo-developer` verifies each finding and decides it: fix (a small change
   in the area of the stage), `## Later` (a large change or a choice of yours), or dropped (false,
   low, a nit). On request, Claude verifies the findings and you select the fixes.
6. The fixes get a test when a regression would be silent. The gate runs.
7. The `CLAUDE.md` commands work, `docs/IDEA.md` is true, and each status in `docs/PLAN.md` is true.
8. A `qa:` commit. In the loop, it has a `QA` line in the stage section. On request, when nothing
   changed, the commit is empty: it marks the review.

## 6. Who decides

| You decide | Claude decides, and tells you |
|---|---|
| The idea, the stages, their order and their titles | The structured prompt of your text; the id and the `Talk` mode of each stage, from your words |
| The details of each stage, when it starts | Small details with an obvious default, in the card |
| «go», or a change to the card or to a «now» / «later» recommendation | The next step, from the disk; «now» or «later» for each finding of the card |
| To accept or to change a proposal, for example the stack | To stop after 3 failed attempts |
| Which remarks on the plan to accept | To drop false findings (it names them) |
| When a role runs, and when a phase runs alone | To put new ideas and unfixed high or medium findings in `## Later` |
| Which findings of the card go into the card | In the loop: which findings of the QA to fix, to defer or to drop |
| Which findings of a `/solo qa` on request to fix | To recommend SDD for a risky stage, in one line |
| Each bypass of the gate, and the gate in the first code stage | — |

## 7. Notes

- Restart Claude Code once after the gate install: the restart loads the guard hook.
- When Claude Code asks «solo guard: …», approve only what you asked for.
- After a fresh clone, run `git config core.hooksPath .githooks`. Without it, the gate is off.
- The skill does not push. You push.
- Write or dictate in your language. The chat is in your language. The structured prompts and the
  files are in ASD-STE100 English.
