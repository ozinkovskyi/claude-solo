# Solo — user guide

[← Back to the README](../README.md) · [How Solo decides, step by step](LIFECYCLE.md)

`/solo` is a Claude Code skill that takes you from a raw idea to working software in small,
verified steps, and keeps **cognitive ownership** with you: you understand every part of the
product and make every decision. You are the **CTO / Product Owner**: you decide what to build
and accept the work. Role agents — an architect, QA, a reviewer from another model — and a commit gate join each
slice according to its risk. The skill keeps the parts of Spec-Driven Development (SDD) that pay
off for one person and drops the team ceremony.

| Kept from SDD | Dropped |
|---|---|
| A spec as the source of truth | Arc42, C4 diagrams, ADR files |
| A copy-ready handoff block at the end of every stage | OpenAPI contracts, sequence diagrams |
| State on disk, with `/clear` between stages | Task graphs (`tasks.json`) |
| Gates: a stage refuses when its input is missing | Five subagents for every stage |
| Explanatory questions, recommended option first | Mandatory TDD for every line |
| A structural self-check and one commit for each stage | Separate review and ship stages for each feature |
| Test-first and an independent review — where the risk is | The same heavy process for every change |

**Use it for:** a new project (greenfield) that you build alone.
**Do not use it for:** a large, risky change in a product that already has users. Use the
`sdd:*` skills for that (see [Hand a slice to SDD](#10-hand-a-slice-to-sdd)).

---

## 1. Requirements

| What | Why | Check |
|---|---|---|
| Claude Code | runs the skill | `claude --version` |
| git | state and history | `git --version` |
| The role agents, installed once | architect, QA, reviewer | `ls ~/.claude/agents/solo-*` |
| Codex CLI, logged in (optional, recommended) | the cross-model review | `codex login status` |
| `jq` (optional; macOS has `/usr/bin/jq`) | exact parsing in the guard hook | `jq --version` |
| Playwright or Claude in Chrome (optional) | browser checks in `slice` | — |

Install the agents (again after you change them). Claude Code usually loads them at once; if
not, restart it:

```bash
~/.claude/skills/solo/scripts/install-agents.sh
```

Without Codex, the reviews use the Claude agent `solo-reviewer`. Without the installed agents,
the skill runs the same role text in a general-purpose agent. Without browser tools, `slice`
tells you what to click and check yourself.

The skill lives at `~/.claude/skills/solo/`, so it works in every project. To use it on another
machine, copy that folder and run the install script.

---

## 2. Quick start

```bash
mkdir ~/code/my-app && cd ~/code/my-app
claude
```

```text
/solo spec A tool that tracks my monthly expenses
```

Then follow the handoff block at the end of each stage. Every stage ends like this:

```md
## ✅ solo plan — v1 slices

**What I did**
- wrote docs/PLAN.md: 8 slices, every outcome covered; commit `3f2a1c9 plan: v1 slices`
- self-check: 6/6 pass

**Review before continuing**
- `docs/PLAN.md` — the order and the first 3 slices

**Run next**
1. `/clear` — mandatory (fresh context; the next stage re-reads everything from disk)
2. then run:
   /solo slice
```

Do what **Run next** says: type `/clear`, then paste the command. If you forget which stage comes
next, type `/solo` with no arguments — it finds the next stage and runs it.

**Once, after `skeleton`:** restart Claude Code (`/exit`, then `claude`). That loads the guard
hook that the skeleton added to the project. (Git's own hook works at once.)

---

## 3. The loop

```text
spec → skeleton → plan → slice → slice → slice → slice → tidy → slice → … → tidy → v1 done
                                   fix <bug> — at any time
```

| # | Command | You do | It produces | Typical time |
|---|---|---|---|---|
| 1 | `/solo spec <idea>` | answer 1–3 rounds of questions | `docs/SPEC.md` | 20–30 min |
| 2 | `/solo skeleton` | confirm the stack | a running app with fake data, the gate, `CLAUDE.md`, `docs/DECISIONS.md` | one session |
| 3 | `/solo plan` | accept or adjust the slices | `docs/PLAN.md` | 10 min |
| 4 | `/solo slice` | choose options for M or 🔴 slices, accept 🔴 slices, try the result | code + one commit | ≤ 3 h of work |
| 5 | `/solo tidy` | choose which findings to fix | fixes + one commit | 15–30 min |
| – | `/solo fix <bug>` | describe the bug | a test that pins it + the fix | short |
| – | `/solo` | nothing | runs the next stage | — |

---

## 4. Your team

You make the decisions. The agents prepare them and check the work; none of them decides.

| Role | Who | Does | Can change |
|---|---|---|---|
| **CTO / Product Owner** | you | what to build, which option, accept the work | everything |
| **Architect** | agent `solo-architect` | reads the code and the web, gives 1–3 options with costs and a plan, with the interface the tests use | nothing (no write tools) |
| **QA** | agent `solo-qa` | TESTS: writes acceptance tests **before** the code, from the spec — not from the code. RUN: uses the finished slice like a user, with edge cases | only new test files (TESTS); nothing (RUN) |
| **Developer** | the main Claude session | writes the code until the QA tests and the gate are green | code and docs, **never** a locked QA test |
| **Reviewer** | Codex CLI (another model, read-only sandbox), or agent `solo-reviewer` | reads the diff against the spec, up to 10 findings | nothing |
| **Quality gates** | `scripts/gate.sh`, git's pre-commit hook, a Claude guard hook | format, lint, types, tests, build before every commit | — |

### Which roles run on a slice

The size and the 🔴 mark in `docs/PLAN.md` decide. A small slice stays as fast as without roles.

| Slice | Architect | QA tests first | Review | QA run | Your acceptance before the commit |
|---|---|---|---|---|---|
| `S` | — | — | in `tidy` | — | — (you try it after) |
| `M` | when research is needed | ✓ | ✓ | — | — |
| `🔴` (any size) | ✓ with options | ✓ | ✓ + security focus | ✓ | ✓ |

«Research is needed» means a library, API or service that the project does not use yet, or an
unclear approach. You can always ask for more in words: «and run QA on this one».

### How the limits are enforced

These are checks in code, not promises in a prompt:

- **A red commit is blocked by git itself.** `.githooks/pre-commit` runs before every commit in
  the repo, whatever the form of the command (`git commit -a`, `git -c … commit`, your own
  commits too), and `.githooks/pre-merge-commit` before merge commits. It runs
  `scripts/gate.sh`, and it blocks when the script is missing. It also blocks when the working
  tree differs from the commit (unstaged changes or untracked files): the gate can vouch only
  for the tree it ran on. For your own partial commits (`git add -p`), use `--no-verify`.
- **The QA tests are locked.** After QA writes them, `scripts/qa-lock.sh` stores a copy and a
  checksum in `.git/solo-qa/<slice>/`. The pre-commit hook compares them with the **staged**
  files — the exact tree being committed — so a changed or missing QA test blocks the commit,
  even when the gate is skipped. If a QA test looks wrong, the developer stops and asks you:
  send it back to QA, keep it and change the code, or drop it.
- **Bypasses need your OK.** The guard hook in `.claude/settings.json` asks you in the Claude
  Code UI before Claude runs `git commit --no-verify` / `-n`, `SOLO_GATE_SKIP=1` (skip the gate
  for one commit, for example a WIP commit), a change of `core.hooksPath`, a command on
  `.githooks/` or `.git/solo-qa/`, an edit of `scripts/gate.sh`, `.githooks/*`,
  `.claude/settings*.json`, `.claude/hooks/*` or a locked QA test, a second `qa-lock.sh lock`
  over an active lock, or a `qa-lock.sh clear` before the slice commit. A lock whose slice
  commit exists is stale: git's hook ignores it and `qa-lock.sh prune` removes it.
- **QA writes only tests.** Before QA runs, `qa-lock.sh snapshot` stores a checksum of every
  changed file; after it, `qa-lock.sh changed` lists each file QA touched. Any change outside
  the test paths (the `Tests:` line in `CLAUDE.md`) is undone, or shown to you if the file was
  already dirty.
- **Limits:** the guard reads the command text, so a Bash command can still change a file in a
  way it does not see, and you can always run `git commit --no-verify` yourself. It stops
  shortcuts and accidents; the git hook is the real enforcement. The gate runs on the working
  tree, so the self-check also requires a clean tree after the commit.
- **The reviewer cannot change files.** Codex runs with `-s read-only`; `solo-reviewer` has no
  write tools.

---

## 5. The stages

### 5.1 `spec` — one page about WHAT and WHY

```text
/solo spec <your idea in 1–3 sentences>
```

1. Claude infers what it can and asks only what it cannot infer: the first user, the core loop,
   the platform, data and auth, where it runs, the stack, and what to cut from v1.
2. It writes `docs/SPEC.md`: Idea, Problem and user, Core loop, v1 scope, Out of scope,
   Outcomes (`O1`…`O7`), Stack and constraints, Assumptions, Open questions.
3. It shows the assumptions it made. You mark the wrong ones in one question.

Rules: at most 3 question rounds; the file stays under 80 lines; at least 3 items in Out of
scope; 3–7 outcomes that a user can observe, with no technology in them.

Commit: `spec: <project name>` → next: `/solo skeleton`.

### 5.2 `skeleton` — the thinnest version that runs

A walking skeleton is the app reduced to one hardcoded path through every layer v1 needs (for
example: page → API → database → page). It proves the stack, the tools and the run path before
any feature work.

1. One question confirms the stack, the storage (SQLite is the usual solo default) and the deploy
   target. When the spec leaves the stack open, the **architect** first researches 2–3 options.
   Each choice goes to `docs/DECISIONS.md` as `D-001`, `D-002`…
2. Claude runs the official generator (`npm create vite`, `uv init`, `cargo new`, …), adds the
   formatter, the linter and the test runner. If the repo has a GitHub or GitLab remote, it adds
   a minimal CI workflow.
3. It writes one smoke test, starts the app and hits it. The stage is not done until all of this
   is green.
4. **The gate:** `scripts/gate.sh` with the checks that worked, `.githooks/pre-commit` and
   `pre-merge-commit` (and
   `git config core.hooksPath .githooks`), `.claude/hooks/solo-guard.sh` and its entry in
   `.claude/settings.json`.
5. It writes `CLAUDE.md` with the exact commands that worked and the `Tests:` convention.

Commit: `skeleton: walking skeleton (<stack>)` → restart Claude Code → `/solo plan`.

Already have code? The stage offers to add only `CLAUDE.md`, a smoke test and the gate.

### 5.3 `plan` — a checklist of vertical slices

A vertical slice is one piece of the product that a user can see working, through all layers.
«I add an expense and see it in the list» is a slice. «Set up the database» is not.

1. Claude writes `docs/PLAN.md`. The first slices close the core loop end-to-end; the riskiest
   assumption comes first. If the app will be deployed, a deploy slice is in the first 3.
2. Each slice has an id, a size (`S` ≤ 1 h, `M` ≤ 3 h), a «Done when» check, and the outcomes it
   covers. Bigger work is split now. 🔴 marks auth, money, user-data loss and security — mark it
   honestly: it buys the architect, QA and your acceptance.
3. Every outcome in the spec must be covered by at least one slice.
4. You accept the plan, or ask to reorder, cut or split.

Commit: `plan: v1 slices` → next: `/solo slice`.

Run `/solo plan` again at any time to re-plan: done slices stay as they are.

### 5.4 `slice` — build one slice (most of your time)

```text
/solo slice          # the next open slice
/solo slice S05      # a specific slice
```

1. **Select** — the slice you named, a slice in progress (`[~]`, or `[x]` whose commit did not
   happen), or the next open one whose `after` dependencies are done.
2. **Roles** — one line shows who works on this slice (see [Your team](#4-your-team)).
3. **Plan** — `S`: a short plan, and the work starts at once. `M` / 🔴: the architect's options
   (or a plan) and one question — you pick. `M` and 🔴 plans name the interface the tests use.
4. **Mark** — the slice becomes `[~]` in `docs/PLAN.md`, so you can `/clear` and resume.
5. **QA tests first** (`M`, 🔴) — QA writes failing tests from «Done when» and the edge cases,
   then they are locked.
6. **Build** — the developer makes the QA tests and the gate green, and designs the code by the
   SOLID principles at solo scale (`references/solid.md`). New ideas go to `## Later`.
7. **Verify** — `scripts/gate.sh` is green **and** Claude starts the app and checks every «Done
   when» item. Green tests alone are not enough.
8. **Review and QA run** (`M`: review; 🔴: both, in parallel) — Claude verifies each finding,
   drops the false ones, and you choose what to fix now.
9. **Acceptance** (🔴) — you see the evidence and accept the slice, or say what is wrong.
10. **Record and commit** — `[x]` in the plan, a `docs/DECISIONS.md` line for hard-to-reverse
    choices, and one commit `slice(S05): <title>` with a roles line and the trailer
    `Solo-Slice: S05`. The hook runs the gate first.

After 3 failed attempts to get green, the slice stops and asks you what to do. There is no
`/clear` in that case: you stay in the same context to fix it.

Next: `/solo slice`, or `/solo tidy` when it is due.

### 5.5 `tidy` — review of the whole range, then clean up

Runs every 4 slices (`tidy_every`) and at the end of a version. The handoff tells you when.

1. **Range** — all commits since the last `tidy:` commit (before the first tidy: since the first
   `plan:` commit, so a re-plan never hides a slice from review).
2. **Cross-model review** — Codex reads the diff and your docs and returns up to 10 findings:
   `[high|med|low] file:line — problem — fix`. It looks across slices too, so slices that had
   their own review are read again.
3. **Verify** — Claude opens each finding and drops the false ones.
4. **Choose** — you pick what to fix now. High and medium findings you skip go to `## Chores`;
   low ones are dropped and listed.
5. **Fix and sync** — the fixes, the gate, a check that `CLAUDE.md` commands still work, and that
   the spec is still true.

Commit: `tidy: <summary>` (an empty commit if nothing changed — it marks the tidy point).
Next: `/solo slice`. When the version has no open slices, the handoff says **v1 done**: try it
for real or deploy it, then `/solo plan` for v2.

### 5.6 `fix` — a bug, at any time

```text
/solo fix the monthly total includes last year's expenses
```

Reproduce → find the root cause → a test that fails because of the bug → the minimal fix →
green gate → a new «Done when» line if the bug showed a gap (marked `added by fix`). A bug in a 🔴
area also gets a review before the commit.

Commit: `fix: <short>` with the trailer `Solo-Fix: <slice id or none>`. Then go back to the
stage that `/solo` would pick.

---

## 6. A normal working day

```text
claude                 # open the project
/solo                  # status line + the next stage
  … slice S05 runs, you choose an option, you try the result …
/clear
/solo slice            # S06
/clear
/solo tidy             # the handoff said tidy is due
```

- **One slice per session.** `/clear` between stages is cheap: everything is on disk.
- **Stopped in the middle?** Run `/solo`. It finds the `[~]` slice and resumes it — after the QA
  tests if they are already locked.
- **Use auto mode** (`Shift+Tab`) so slices do not stop on permission prompts.
- **Always try the result yourself.** The handoff gives one concrete action to check.

---

## 7. Files in your project

| File | What it holds | Who changes it |
|---|---|---|
| `docs/SPEC.md` | what and why, on one page | `spec`; small edits by `slice` / `tidy` |
| `docs/PLAN.md` | the slices, Chores, Later, settings | `plan`, `slice`, `tidy` |
| `docs/DECISIONS.md` | one line for each hard-to-reverse choice | `skeleton`, `slice` |
| `CLAUDE.md` | commands, structure, conventions (`Tests:`) | `skeleton`; updates by `slice` / `tidy` |
| `scripts/gate.sh` | every check that must pass before a commit | `skeleton`; you, when a check changes |
| `.githooks/pre-commit`, `pre-merge-commit` | run the gate and check the QA locks before every commit | `skeleton` |
| `.claude/settings.json`, `.claude/hooks/solo-guard.sh` | the guard: asks you before a bypass | `skeleton` |
| `.git/solo-qa/` | the QA test locks of the slice in progress (not tracked) | `slice` |
| git history | what was done, slice by slice | every stage |

You can edit any of these files by hand. The next stage reads what is on disk.

### Conventions in `docs/PLAN.md`

```md
---
tidy_every: 4        # slices between tidy passes
review_with: codex   # reviewer: codex | claude | both
roles: auto          # auto (by risk) | off | full
---
## v1
- [x] **S01** Add an expense and see it in the list · S
  - Done when: an expense I add appears in the list after a reload
  - Covers: O1
- [~] **S02** Monthly total · M · 🔴
  - Done when: the total shows the sum of this month only
  - Covers: O2
- [ ] **S03** Edit an expense · S · after S01
```

| Mark | Meaning |
|---|---|
| `[ ]` `[~]` `[x]` | open · in progress · done |
| `S` / `M` | ≤ 1 h / ≤ 3 h of work |
| 🔴 | auth, money, user-data loss or security → test-first, all roles, your acceptance |
| `after Sxx` | depends on a slice other than the previous one |
| `Covers: O1` | the spec outcome this slice delivers |
| `## Chores` (`C01`…) | technical tasks that a user does not see |
| `## Later` | ideas outside the current version |

### Commit messages

| Stage | Subject | Trailer |
|---|---|---|
| spec | `spec: <project>` | — |
| skeleton | `skeleton: walking skeleton (<stack>)` | — |
| plan | `plan: v1 slices` / `plan: re-plan v2` | — |
| slice | `slice(S05): <title>` (+ a `Roles:` line in the body) | `Solo-Slice: S05` |
| tidy | `tidy: <summary>` | — |
| fix | `fix: <short>` | `Solo-Fix: S05` or `none` |
| gate added to an old project | `chore: add solo gate` | — |

Do not rename these prefixes: `/solo` reads them to find the next stage and to count slices
since the last tidy. The skill never pushes; pushing is your call.

---

## 8. Settings

All settings live in the frontmatter of `docs/PLAN.md`.

| Key | Values | Default |
|---|---|---|
| `tidy_every` | a number of slices | `4` |
| `review_with` | `codex` — Codex reviews; `claude` — the `solo-reviewer` agent; `both` — both in parallel, each finding tagged with its source | `codex` if Codex is installed, else `claude` |
| `roles` | `auto` — by risk (the table in section 4); `off` — developer + gate only, review in `tidy`; `full` — every slice gets the 🔴 set | `auto` |

**Writing:** Solo always writes in ASD-STE100 Simplified Technical English — the docs, commit
messages, code comments, questions, handoffs and agent reports. You can write to it in any
language. The rules are in `references/ste.md`; there is no setting to turn them off.

**Privacy:** with `codex` or `both`, the diff and your docs also go to OpenAI. Use `claude` for
code that must not go to OpenAI.

If Codex is missing, logged out or fails, the review says so in one line and uses
`solo-reviewer`. It never skips the review silently. To log in again: `codex login`.

**Models:** `solo-architect` and `solo-reviewer` use `model: inherit` (the model of your
session). `solo-qa` uses `model: sonnet` with `effort: medium` — writing tests is a narrow job and
speed matters. To change a model, edit `~/.claude/skills/solo/agents/solo-<role>.md` and run the
install script.

---

## 9. Changing course

| Situation | Do this |
|---|---|
| A new idea while building | it goes to `## Later`; do not add it to the current slice |
| A slice is bigger than planned | the slice stage splits it (`S05` → `S05a`, `S05b`) and builds the first part |
| A slice is riskier than its mark | add 🔴 to its row in `docs/PLAN.md` before `/solo slice` |
| The product direction changed | edit `docs/SPEC.md` (or `/solo spec` → «Revise it»), then `/solo plan` |
| You want a slice out of order | `/solo slice S07` |
| v1 is done | `/solo plan` starts `## v2` |

---

## 10. Hand a slice to SDD

When a slice grows into something risky, the `sdd:*` pipeline is worth its cost. `/solo`
recommends it when a slice:

- changes the schema of data that real users already have;
- adds or breaks a public API that other people use;
- moves money;
- or when a second developer joins the project.

Path: `/sdd:survey` once (it maps the code you built), then `/sdd:specify <slug> --depth=easy`
and on to `/sdd:ship`. When it ships, mark the slice `[x]` in `docs/PLAN.md` with a link to
`docs/features/<slug>/`.

---

## 11. Troubleshooting

| Problem | What to do |
|---|---|
| «run `/solo X` first» | run the named stage, or answer «run anyway» to override the gate |
| `/solo` picks the wrong stage | run the stage you want by name: `/solo slice`, `/solo tidy` |
| «solo gate: BLOCKED — scripts/gate.sh failed» | the code is red; Claude fixes it. A WIP commit you want anyway: say so, Claude uses `SOLO_GATE_SKIP=1` for that one commit |
| «BLOCKED — locked QA tests» | `~/.claude/skills/solo/scripts/qa-lock.sh restore S05`, then `git add` the files; if the test is wrong, send it back to QA; a slice you abandoned → `qa-lock.sh clear S05` |
| Claude Code asks «solo guard: …» | Claude wants to bypass or change the gate. Approve only if you asked for it |
| The gate never runs | `git config core.hooksPath` must be `.githooks`; `.githooks/pre-commit` must be executable. A fresh clone loses this setting — the next `/solo slice` offers to repair it |
| «BLOCKED — the working tree differs from this commit» | stage everything (`git add -A`) or stash the rest; for your own partial commit use `--no-verify` |
| The guard never asks | restart Claude Code; `/hooks` must list it; `.claude/hooks/solo-guard.sh` must be executable |
| A slice is blocked by `after` | the slice stage lists the unmet dependencies and asks: build the dependency first, build anyway, or re-plan |
| The handoff says the agents ran as general-purpose | run `scripts/install-agents.sh`; if the agents still do not show, restart Claude Code |
| The slice stops red after 3 attempts | stay in the session; choose split / change the approach / look yourself |
| The working tree has other changes | the stage asks: commit as WIP, stash, or include in the slice |
| Codex is not used in a review | run `codex login status`; check `review_with` in `docs/PLAN.md` |
| `self-check: 4/5 — … unresolved` | read the named item; fix it by hand or ask Claude to fix it |
| The spec grows past one page | cut scope: move things to Out of scope or `## Later` |
| An old project has no `scripts/gate.sh` | the next `/solo slice` offers to add it (`chore: add solo gate`) |

---

## 12. Cheat sheet

```text
/solo spec <idea>    one-page spec                       → /solo skeleton
/solo skeleton       running app + smoke test + gate     → restart → /solo plan
/solo plan           checklist of slices                 → /solo slice
/solo slice [Sxx]    roles by risk, build, run, commit   → /solo slice | /solo tidy
/solo tidy           Codex review + cleanup              → /solo slice | v1 done
/solo fix <bug>      pin with a test + fix               → back to the loop
/solo                status + the next stage

S → dev + gate · M → + QA tests first + review · 🔴 → + architect options, QA run, your acceptance
/clear between stages · one slice per session · try the result yourself · never bypass the gate
```

---

## 13. Changing the framework

| File | Purpose |
|---|---|
| `SKILL.md` | the router: command table, the team, state detection, principles |
| `docs/GUIDE.md`, `docs/LIFECYCLE.md` | this guide; the step-by-step decision logic |
| `references/<stage>.md` | the protocol of each stage |
| `references/roles.md` | which roles run, the briefs, the QA post-check, review and findings |
| `references/handoff.md` | the handoff block and its variants |
| `references/ste.md` | the ASD-STE100 writing rules for every output |
| `references/solid.md` | the SOLID design rules at solo scale |
| `references/ask-style.md` | how questions are written |
| `references/review-brief.md` | the prompt the reviewer gets (`{scope}` is filled by the script) |
| `agents/solo-*.md` | the role agents — edit here, then run `scripts/install-agents.sh` |
| `scripts/codex-review.sh` | the Codex review (`--base` / `--uncommitted`, `--focus`, `--print-brief`) |
| `scripts/qa-lock.sh` | the QA guard of a slice: snapshot, changed, lock, check, restore, list, clear, prune |
| `scripts/install-agents.sh` | copies the agents into `~/.claude/agents/` |
| `scripts/test-gate.sh` | 26 end-to-end checks of the gate, the guard and the QA lock — run it after you change them |
| `templates/*.md` | `SPEC.md`, `PLAN.md`, `DECISIONS.md`, `CLAUDE.md` |
| `templates/gate.sh`, `pre-commit.sh`, `pre-merge-commit.sh`, `solo-guard.sh`, `claude-settings.json` | the gate that `skeleton` puts into a project |

Claude Code usually picks up changes to the skill files and the agents at once. Hooks load when
a session starts: restart Claude Code after you change them.
