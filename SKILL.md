---
name: solo
description: >
  Solo workflow where the owner designs and Claude builds: the owner tells the idea and the plan by
  voice or text, Claude records each text as a structured prompt and reviews the plan in short
  remarks. Before each stage Claude shows its card with a Codex review and a now/later
  recommendation for each finding; on "go" the loop runs without the owner: a fresh agent builds,
  runs and commits the stage, a fresh agent fixes the findings of a Codex review of the commits,
  then the next talk starts. Each phase also runs alone. No interviews, no menus. State on
  disk, a git gate. Use when the user types /solo or
  /solo idea|plan|stage|review|build|designer|fix|qa, asks Codex to check the plan of Claude
  ("review the plan", "проверь план кодексом"), asks for a UX/UI designer ("designer", "check the
  UX", "дизайнер"), or asks to start a project alone and fast ("solo workflow", "соло-цикл", "новый
  проект соло", "следующий этап", "next stage"). For a large risky feature in a codebase with
  users, sdd:* fits better.
---

# Solo — the owner designs, Claude builds

```
idea → plan (the owner's) → review → the loop, one turn for each stage, until the plan is done:

  talk: card → Codex review → now / later ──«go»──▶ build (fresh agent) ──▶ QA: Codex + fix (fresh agent) ─┐
    ▲  the owner decides here, and only here                                                              │
    └──────────────────────────────────────── the talk of the next stage ◀────────────────────────────────┘

  each phase also runs alone: review · build · qa · and fix <bug>, designer — when the owner asks
```

| Command | What it does | Writes |
|---|---|---|
| `/solo idea <text>` | write the idea as a structured prompt and record it — no questions | `docs/IDEA.md` |
| `/solo plan <stages>` | write the owner's stages as a structured prompt, record them, review them in short remarks, start the talk of the first stage | `docs/PLAN.md` |
| `/solo stage [Sxx]` | **the loop**: the card and its review by Codex (now / later); on «go» a fresh agent builds the stage and commits, then Codex reviews the commits and a fresh agent fixes them; then the talk of the next stage | code, `docs/PLAN.md` |
| `/solo review [focus]` | phase 1 alone: Codex (another model) checks the card or the proposal of Claude again; Claude verifies the findings and recommends now / later | — |
| `/solo build [Sxx]` | phase 2 alone: a fresh agent builds the stage that the owner accepted, runs it, commits; the loop stops after it | code, `docs/PLAN.md` |
| `/solo designer [design\|audit] [focus]` | only when the owner asks: the `solo-designer` agent gives one design for the stage in `talk`, or audits the built stage or the whole product; Claude verifies, the owner says what to take or fix | the card; fixes (`ux:` commit) |
| `/solo fix <bug>` | reproduce, pin with a test, minimal fix | code |
| `/solo qa` | phase 3 on request: a review by Codex (another model) or the `solo-reviewer` agent; the owner selects the fixes; sync docs. In the loop it runs after each stage, with no owner | code, docs |
| `/solo` | detect the next step from disk and run it | — |

Aliases from solo ≤ 0.5: `spec` → `idea`, `slice` → `stage`. From solo ≤ 0.7: `tidy` → `qa`.
`skeleton` → tell the owner in one line: «Add the initialization as a stage of the plan», then stop.

## The owner and Claude

The user is the **owner and the architect**. The owner designs the product and writes the plan.
Claude records, reviews, proposes when the owner asks, and builds. Full rules: `references/talk.md`.

- **A structured prompt goes to disk first.** Claude writes each dictated or typed text of the
  owner as a structured prompt (`references/structured-prompt.md`), shows it and records it. The raw
  text goes into no file. Claude adds nothing that the owner did not say and drops nothing. It is on
  by default.
- **No menus.** Never use `AskUserQuestion`. Never give a list of options to pick from. When the
  owner asks for a proposal, give one recommendation with a reason for each line.
- **Questions only when blocked**, in one plain chat line. A small detail with a sane default →
  decide it and show it in «What I will do», where the owner can change it.
- **Talk before each stage.** Claude says what it will do, shows the review of another model, and
  waits for «go». The details of a stage come from the owner when that stage starts, not before.
- **The loop after «go»** (`references/loop.md`). The build and the QA run without the owner, each
  in a fresh agent: Claude cannot type `/clear`, but a new agent has an empty context and reads the
  disk. The loop stops only at the next talk, or when an agent is blocked.

## Dispatch

1. First argument is a command name (`build` too) or an alias → Read `references/<command>.md` (relative to
   this skill's base directory) and follow it exactly. Pass the remaining arguments to it.
   Text that asks for the QA role («QA on this stage», «tests first») is not the `qa` command:
   it goes to rule 3.
2. No argument, or `next` / `continue` / `go` → run **State detection**, then Read and run the
   detected command's reference.
3. Any other text → if `docs/IDEA.md` (or `docs/SPEC.md` from solo ≤ 0.5) does not exist, the text
   is the idea: run `idea`. If the idea exists and `docs/PLAN.md` does not, the text is the plan:
   run `plan`. Otherwise the text is the owner's answer in the current stage talk: run `stage`.

Always Read `references/structured-prompt.md` before you work on a text of the owner,
`references/talk.md` before the first text of a run, `references/ste.md` before you
write a file, `references/solid.md` and `references/names-and-folders.md` before you write or
design code (`stage`, `fix`), `references/loop.md` before «go», and `references/handoff.md` before
you finish a command. Read
`references/roles.md` only when the owner asks for a role. Scripts are in `scripts/` of this
skill's base directory: call them by absolute path from the project root.

## State detection (bare `/solo`)

Check in order; the first match wins.

1. No `docs/IDEA.md` and no `docs/SPEC.md` → `idea`.
2. No `docs/PLAN.md` → `plan`.
3. A stage with status `building` → the loop at the build (`loop.md` phase 2).
4. The newest `stage(` commit changed code and has no `qa:` or `tidy:` commit after it → the loop
   at the QA (`loop.md` phase 3).
5. A stage with status `talk` → `stage` (resume the talk).
6. A stage with status `todo` → `stage` (the first one).
7. Every stage is `done` → tell the owner «The plan is done» and ask for the next stages in one
   plain line. Their answer goes to `plan` (append mode).

A `docs/PLAN.md` from solo ≤ 0.5 (slices with checkboxes) works too: each slice is a stage with
the talk mode `—`, `[ ]` = `todo`, `[~]` = `building`, `[x]` = `done`. Its `## Chores` section
counts as `## Later`.

## Principles (every command)

- **State lives on disk** — `docs/IDEA.md`, `docs/PLAN.md`, `CLAUDE.md`, git history. Every
  command re-reads them. A `/clear` between stages is safe; it is not required.
- **Running software is the proof.** Green tests are necessary, not sufficient. A stage that
  builds something starts it and shows short evidence that it works.
- **Quality gates are code, not promises** — when the project has the gate
  (`references/gate.md`): git's pre-commit hook runs `scripts/gate.sh` before every commit. When
  the gate blocks, fix the cause. Ask for a bypass only when the owner wants one.
- **Write only what someone reads again.** The idea, the plan with its decisions, `CLAUDE.md`.
  No Arc42, C4, ADR files, OpenAPI or task graphs.
- **Design: SOLID, at solo scale** (`references/solid.md`). Apply it to the code of the stage only.
- **Names and folders read as a map** (`references/names-and-folders.md`). Each name tells what
  the code does. The folders follow the features; the first code stage chooses them.
- **Two commits per stage**: `stage(Sxx)` for the build and `qa:` for the fix. Never push. Never commit secrets
  (`.env`, keys) — check `git status` before you commit.
- **Languages.** Files, commit messages and code comments are in ASD-STE100 English
  (`references/ste.md`). The chat with the owner is in the owner's language — short and plain.
- **Every command ends** with a structural self-check (re-read from disk, ≤ 2 fix cycles, never
  hide a failure) and the end block from `references/handoff.md`.

## When to hand a stage to SDD

Say it in one line (never force it) when a stage: changes the schema of data that real users
already have; adds or breaks a public API that other people consume; moves money; or when a second
developer joins. Path: `/sdd:survey` once, then `/sdd:specify <slug> --depth=easy` and on through
`/sdd:ship`. When it ships, mark the stage `done` with a link to `docs/features/<slug>/`.

## Files

- `references/` — `structured-prompt.md`, `talk.md`, `ste.md`, `solid.md`, `names-and-folders.md`,
  `handoff.md`, `idea.md`, `plan.md`, `stage.md`, `loop.md`, `review.md`, `build.md`, `designer.md`, `gate.md`,
  `fix.md`, `qa.md`, `roles.md`, `review-brief.md` (the code), `plan-review-brief.md` (the plan)
- `agents/` — `solo-developer.md` (the loop), `solo-architect.md`, `solo-designer.md`, `solo-qa.md`,
  `solo-reviewer.md` (installed into `~/.claude/agents/` by `scripts/install-agents.sh`; the roles run
  only when the owner asks)
- `scripts/` — `codex-review.sh`, `qa-lock.sh`, `install-agents.sh`, `test-gate.sh` (end-to-end
  checks of the gate; run it after a change to the gate files)
- `docs/` — `GUIDE.md`, `LIFECYCLE.md`: for people; the commands do not need to read them
- `templates/` — `IDEA.md`, `PLAN.md`, `CLAUDE.md`, `gate.sh`, `pre-commit.sh`,
  `pre-merge-commit.sh`, `solo-guard.sh`, `claude-settings.json`
