---
name: solo
description: >
  Fast solo workflow for a NEW project, from a raw idea to working software: a one-page spec, a
  walking skeleton, a checklist of vertical slices, then a build loop of one slice per session with
  a tidy pass every few slices. The user is the CTO / Product Owner; role agents (architect, QA,
  a cross-model reviewer) and a commit gate join each slice by its risk. Keeps the SDD discipline that pays off for one person — the
  copy-ready stage handoff, state on disk with /clear between stages, hard gates, explanatory
  questions, a structural self-check, one commit per stage — and drops the team ceremony (Arc42,
  C4, ADR files, OpenAPI, task DAGs, per-stage subagent suites). Use when the user types /solo or
  /solo spec|skeleton|plan|slice|tidy|fix, or asks to start a new project alone and fast ("solo
  workflow", "соло-цикл", "новый проект соло", "следующий срез", "next slice"). For a large risky
  feature in a codebase that already has users, the sdd:* skills fit better.
argument-hint: "[spec <idea> | skeleton | plan | slice [S03] | tidy | fix <bug>]  (empty = continue)"
---

# Solo — a fast loop for new projects

```
spec → skeleton → plan → slice → slice → slice → slice → tidy → slice → … → v1 done
                                  fix <bug> — any time
```

| Command | What it does | Writes | Gate |
|---|---|---|---|
| `/solo spec <idea>` | short interview → one-page spec | `docs/SPEC.md` | — |
| `/solo skeleton` | thinnest end-to-end path that runs + smoke test + gate + CLAUDE.md | code, `scripts/gate.sh`, `.claude/`, `CLAUDE.md`, `docs/DECISIONS.md` | SPEC |
| `/solo plan` | checklist of vertical slices | `docs/PLAN.md` | SPEC + skeleton |
| `/solo slice [Sxx]` | build one slice with the roles its risk needs, run it for real, commit | code, `docs/PLAN.md` | PLAN |
| `/solo tidy` | cross-model review (Codex CLI) of recent slices, fix, sync docs | code, docs | PLAN |
| `/solo fix <bug>` | reproduce, pin with a test, minimal fix | code | git repo |
| `/solo` | detect the next stage from disk and run it | — | — |

## The team

The user is the **CTO / Product Owner**: decides what to build, picks between options, accepts
the work. Agents prepare and check, never decide. Full rules: `references/roles.md`.

| Role | Who | Runs in |
|---|---|---|
| Architect | agent `solo-architect` (read-only, web) | `skeleton` when the stack is open; `M` slices that need research; `🔴` slices |
| QA | agent `solo-qa` | `M` and `🔴`: tests first (then locked); `🔴`: a live run with edge cases |
| Developer | the main session | every slice |
| Reviewer | Codex CLI (read-only), or agent `solo-reviewer` | `M` and `🔴` slices; every `tidy` |
| Quality gates | `scripts/gate.sh` run by git's pre-commit hook; a Claude guard hook asks you before any bypass | every commit |

`roles: auto | off | full` in the PLAN frontmatter. An `S` slice without `🔴` runs with no agents.

## Dispatch

1. First argument is a stage name → Read `references/<stage>.md` (relative to this skill's base
   directory) and follow it exactly. Pass the remaining arguments to the stage.
2. No argument, or `next` / `continue` → run **State detection**, print one status line, then Read
   and run the detected stage's reference.
3. Any other text → if `docs/SPEC.md` does not exist, treat the text as the raw idea and run
   `spec`; otherwise print the command table above and stop.

Always Read `references/ste.md` before the first text of a run, `references/solid.md` before
you write or design code (`skeleton`, `slice`, `fix`), `references/handoff.md` before
finishing a stage, `references/ask-style.md` before the first `AskUserQuestion` of a run, and `references/roles.md` before a `slice` or before you
dispatch any role. Scripts are in `scripts/` of this skill's base directory: call them by
absolute path from the project root. At the start of `slice`, `tidy` and `fix`, run
`scripts/qa-lock.sh prune` — it removes QA locks whose slice commit already exists.

## State detection (bare `/solo`)

Check in order; the first match wins.

1. No `docs/SPEC.md` → `spec`.
2. No commit whose subject starts with `skeleton:` (`git log --format=%s | grep -m1 '^skeleton:'`)
   → `skeleton`.
3. No `docs/PLAN.md` → `plan`.
4. A slice marked `[~]` in `docs/PLAN.md`, or a row that `git diff HEAD -- docs/PLAN.md` shows as
   newly `[x]` (its commit did not happen) → `slice` (resume it).
5. **Tidy due:** `base` = the newest commit whose subject starts with `tidy:`, else
   the oldest `plan:` commit (`git log --reverse --format=%H --grep='^plan:' | head -1`) — so a re-plan never hides unreviewed slices. `count` = `git log --oneline --grep='^slice(' <base>..HEAD | wc -l`.
   `count ≥ tidy_every` (PLAN frontmatter, default 4) → `tidy`.
6. An open `[ ]` slice in the current version section → `slice`.
7. No open slices in the current version: if a `slice(` commit is newer than the newest `tidy:`
   commit → `tidy` (milestone). Otherwise → print «<version> done» and recommend `/solo plan` for
   the next version; stop.

Status line: `solo · v1: 4/9 slices done · tidy in 2 · next: slice S05 "Edit an expense"`.

## Principles (every stage)

- **Cognitive ownership.** The user must understand every part of the product and make every
  decision. Give options with their costs; never make a silent choice. Write the reason in
  `docs/DECISIONS.md`. Keep each diff small enough to read. In the handoff, name what to read
  and what to try.
- **State lives on disk** — `docs/SPEC.md`, `docs/PLAN.md`, `docs/DECISIONS.md`, `CLAUDE.md`, git
  history. Every stage re-reads them and never relies on chat memory. That makes `/clear`
  between stages safe and cheap.
- **Gates refuse, they do not guess.** A missing input → one line that names the command which
  produces it, then stop. The user can override in words («run anyway») — then proceed and note it.
- **Quality gates are code, not promises.** Git's pre-commit hook (`.githooks/pre-commit`) runs
  `scripts/gate.sh` and checks the locked QA tests against the staged files, for every commit.
  It also refuses a commit when the working tree differs from it (the gate can vouch only for
  the tree it ran on). The guard hook asks the user before `--no-verify`, `SOLO_GATE_SKIP=1`, a
  hooks-path change, an edit of the gate or a locked test, re-locking an active lock, or
  clearing a lock before its slice commit. When the gate blocks, fix the cause — ask for a bypass
  only when the user wants one for this commit.
- **Running software is the proof.** Green tests are necessary, not sufficient. A stage that builds
  something starts it and shows short evidence that it works.
- **Write only what someone reads again.** One-page spec, one checklist, one-line decisions. No
  Arc42, C4, ADR files, OpenAPI or task graphs.
- **Small steps.** A slice is at most ~3 hours of work. Bigger → split it before you start.
- **Design: SOLID, at solo scale** (`references/solid.md`). One responsibility for each module;
  external services, the clock and random values behind small interfaces; no abstraction without
  a second case or a test need; no refactor of code outside the slice.
- **Few, explanatory questions** per `references/ask-style.md`. What you can infer becomes an
  assumption the user can veto in one batch, not a question.
- **Every stage ends** with a structural self-check (`self-check: N/N pass`, re-read from disk,
  ≤2 fix cycles, never hide a failure) and then the handoff block per `references/handoff.md` —
  the last thing printed, every run.
- **One commit per stage**, with the subject the stage names. Never push. Never commit secrets
  (`.env`, keys) — check `git status` before committing.
- **Writing: ASD-STE100, always.** Every text this skill writes — the docs, commit messages, code
  comments, questions and options, the status line, the handoff, the agent briefs — is in
  ASD-STE100 Simplified Technical English (`references/ste.md`). The user can write in any
  language; the skill answers in STE English. Ids (`S01`, `O1`, `D-001`), headings, frontmatter
  and commit prefixes keep their fixed form — the self-checks and state detection grep them.

## When to hand a slice to SDD

Recommend (never force) the `sdd:*` pipeline for one slice when it: changes the schema of data that
real users already have; adds or breaks a public API that other people consume; moves money; or
when a second developer joins. Path: `/sdd:survey` once (it maps the code you built — brownfield
mode), then `/sdd:specify <slug> --depth=easy` and on through `/sdd:ship`. When it ships, tick the
slice in `docs/PLAN.md` with a link to `docs/features/<slug>/`.

## Files

- `references/` — `ste.md`, `solid.md`, `handoff.md`, `ask-style.md`, `roles.md`, `review-brief.md`, `spec.md`,
  `skeleton.md`, `plan.md`, `slice.md`, `tidy.md`, `fix.md`
- `agents/` — `solo-architect.md`, `solo-qa.md`, `solo-reviewer.md` (the source; installed into
  `~/.claude/agents/` by `scripts/install-agents.sh`)
- `scripts/` — `codex-review.sh`, `qa-lock.sh`, `install-agents.sh`, `test-gate.sh` (26 end-to-end
  checks of the gate; run it after a change to the gate files)
- `docs/` — `GUIDE.md`, `LIFECYCLE.md`: for people; the stages do not need to read them
- `templates/` — `SPEC.md`, `PLAN.md`, `DECISIONS.md`, `CLAUDE.md`, `gate.sh`, `pre-commit.sh`, `pre-merge-commit.sh`,
  `solo-guard.sh`, `claude-settings.json`
