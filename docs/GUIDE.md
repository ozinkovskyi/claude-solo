# Solo — user guide

[← Back to the README](../README.md) · [How Solo decides, step by step](LIFECYCLE.md)

This guide uses [ASD-STE100](https://www.asd-ste100.org/) Simplified Technical English.

`/solo` is a Claude Code skill for a new project that you build alone. You are the **owner and
the architect**: you tell the idea, the plan and the details of each stage. Claude writes
your text as a structured prompt and records it, writes remarks on the plan, makes a proposal when you ask, and builds. There are no
interviews and no option menus. The state is on the disk. Each stage is one turn of the loop: you
decide at «go», then a fresh agent builds the stage and a fresh agent fixes the findings of the QA.

**SDD.** For a risky stage, Claude recommends the `sdd:*` skills in one line. A risky stage changes
the schema of real user data, adds or breaks a public API, or moves money. A second developer is a
reason too. Path: `/sdd:survey`, then `/sdd:specify <slug> --depth=easy`, through `/sdd:ship`.

## 1. Install and start

| What | Why | Check |
|---|---|---|
| Claude Code, git | run the skill; keep the state and the history | `claude --version`, `git --version` |
| The agents | `solo-developer` builds and fixes in the loop; architect, designer, QA, reviewer — when you ask | `ls ~/.claude/agents/solo-*` |
| Codex CLI (recommended), `jq` (optional) | the review of each card and each stage by another model; an exact parse in the guard | `codex login status`, `jq --version` |
| Playwright or Claude in Chrome (optional) | browser checks in a stage; the UX audit of the designer | — |

Install the agents with `~/.claude/skills/solo/scripts/install-agents.sh`, and again after a change
to the skill. Without them, Claude runs the same role text in a general-purpose agent. After a
change to the gate files, run `scripts/test-gate.sh` (58 end-to-end checks).

```text
/solo idea A tool for my monthly expenses. Only for me, in the browser.
/solo plan 1. The stack — you can propose. 2. Initialize the project. 3. Add an expense and
see the list. 4. The monthly total — ask me about the rules.
```

After `plan`, Claude writes its remarks and starts the talk of `S01` in the same reply. Each
command ends with the end block (`Done`, `Check`, `Self-check`) and then the talk of the next
stage. `/solo`, `/solo next`, `/solo continue` or `/solo go` runs the next step from the disk (see
[LIFECYCLE](LIFECYCLE.md#2-how-solo-selects-the-next-step)). Text without a command name: no idea
yet → the text is the idea; no plan yet → the plan; otherwise → your answer in the current talk.

## 2. The commands

**Your text first becomes a structured prompt.** You dictate or type, in any language. Claude writes
the text again in English: `Goal`, `Context`, `Tasks`, `Constraints`, `Done when`, `Unclear`. It
removes the repetitions and the recognition errors. It adds nothing and drops nothing. Claude shows
the structured prompt first, works from it in the same reply, and records it in the files. The raw
text goes into no file. It is on by default: there is nothing to install. Wrong → tell Claude, and it
changes the chat and the file. To keep your own words, say «record it as I said it». A short reply
(«go», «take 1 and 3») gets no structured prompt.

### `/solo idea <text>`

Claude writes your idea as a structured prompt and puts it into `docs/IDEA.md`. It asks no questions
and adds nothing: no outcomes, no assumptions, no stack. It tells you in 1–3 lines how it understood the idea. No git
repo → Claude runs `git init`. A second `/solo idea` adds to the file.

### `/solo plan <stages>`

Claude writes your plan as a structured prompt and puts it into `docs/PLAN.md`. It writes one row for each stage, in your
order: `Id` (`S01`, …), `Stage`, `Talk` (section 3), `Status` = `todo`. It does not split, merge,
reorder or add stages. It writes at most 5 remarks. Each names a gap, a wrong order, a large stage,
a later decision that changes an earlier stage, or an early risk. You accept a remark → Claude
changes the table. Then the talk of the first stage starts. A second `/solo plan` keeps each stage
and its status, and adds or changes the stages that you name.

### `/solo stage [Sxx]` — the loop

Without an id, Claude takes the stage in progress, or the first `todo` stage.
1. **Talk** — the status becomes `talk`. Claude talks by the `Talk` mode (section 3).
2. **Review of the card** — in the same reply, Codex (else `solo-reviewer`) reads the card. Claude
   verifies each finding and recommends «now» (into the card) or «later» (into `## Later`). Then it
   stops. This is the only wait of the loop.
3. **Go** — you say «go»: Claude takes its recommendations, writes the full card into the stage
   section (`Plan`, `Done when`, `Review`), and the status becomes `building`. «take 2 now» or
   «defer 1» changes a recommendation. Any other answer changes the card.
4. **Build, in a fresh agent** — `solo-developer` reads the disk and builds by `CLAUDE.md`, SOLID at
   solo scale and self-descriptive names and folders. Auth, money, data loss and security get the
   test first. The gate is green, **and** the agent starts the app and checks each «Done when» item.
   The status becomes `done`, with a `Result` line. Commit: `stage(Sxx): <title>` with the trailer
   `Solo-Stage: Sxx`.
5. **QA, in a fresh agent** — Codex reviews the commits of the stage. A new `solo-developer`
   verifies each finding: it fixes the true ones, puts the large ones in `## Later` and drops the
   false ones. Commit: `qa: <summary>`, with a `QA` line in the stage section.
6. **Next** — the end block, then the talk of the next stage and its review, in the same reply.

An agent that is red after 3 honest attempts, or that needs your decision, stops with
`RESULT: BLOCKED`. The loop stops, and Claude tells you why. `/solo` continues the loop from the
disk after a `/clear` or a restart.

**The first code stage** (no app code yet) prepares the project and has no feature work. Its card
has the official generator, the folder architecture by feature, a formatter, a linter, a test
runner and one smoke test. It also has `.gitignore`, `CLAUDE.md` and the gate. Remove an item from the card if you do not want it.

**A decision-only stage** (for example, the stack) is `done` when you accept the proposal. Claude
records it in `## Decisions` and commits only `docs/PLAN.md`.

### `/solo review [focus]`

It runs in each talk, after the card. Run it again when you changed the card. Codex reads the card of Claude
(«What I will do», «Done when»), a proposal or a split. It checks the plan against your request, the
`Details`, `## Decisions`, `CLAUDE.md` and the code as it is now. Without Codex, `solo-reviewer`
does it. The text after `review` is the focus: `/solo review check the SSE route`. Claude verifies
each finding, names the false ones, and shows a numbered list with a change to the card and «now»
or «later» for each. «go» takes the recommendations; «take 3 now», «defer 1» change them. The review
changes no file and makes no commit. The stage stays in `talk`. For a stage in `building`, `/solo review`
reviews the code of the stage instead (`--uncommitted`).

### `/solo build [Sxx]`

The build alone, without the QA and the next talk. A stage in `talk` → the command is your «go».
A fresh `solo-developer` builds the accepted card and commits it. Then the loop stops. `/solo` then
runs the QA of the stage.

### `/solo designer [design|audit] [focus]`

It runs only when you ask. The agent `solo-designer` speaks for your users and changes no file.
The state of the plan sets the mode; the word `design` or `audit` sets it explicitly:

- **A stage in `talk` → DESIGN.** The designer finds the problem of the user and gives one design:
  the flow, the screens, the states, the visible text, WCAG 2.2 AA. Claude shows the changed lines
  of the card. You say «go», or what to change.
- **A stage in `building` → AUDIT of the stage.** The designer uses the built stage in a browser at
  1280 px and 375 px width. Claude verifies the findings; you say what to fix. The fixes go into
  the stage commit.
- **No open stage → AUDIT of the whole product.** The same check on the main jobs of the user. The
  fixes go into one commit `ux: <summary>`.

The text after the mode is the focus: `/solo designer audit the search dropdown`. Unfixed high or
medium findings go to `## Later`.

### `/solo fix <bug>`

There is no talk. Claude reproduces the bug and finds the root cause. It writes a test that fails
because of the bug, makes the minimal fix and does a quick real run. A refactor goes to `## Later`.
A gap in a «Done when» gets a new line `(added by fix)`. Commit: `fix: <short>` with the trailer
`Solo-Fix: <stage id or none>`. The end block names the stage to resume.

### `/solo qa`

In the loop, the QA runs after each stage, without you (`/solo stage`, step 5). `/solo qa` runs it on
request, and you select the fixes. It is not the QA role («QA on this stage»): the role tests one
stage. The range starts after the newest `qa:` or
`tidy:` commit, or after the first commit. Codex reviews the range when it is installed, else
`solo-reviewer`. Claude verifies each finding, names the false ones, and shows a numbered list
with a fix for each. You say what to fix: «fix 1 and 3», «all high». Unfixed high
and medium findings go to `## Later`; low ones are dropped. Claude also checks that `CLAUDE.md`,
`docs/IDEA.md` and each status are true. Commit: `qa: <summary>`, empty when nothing changed.

## 3. The talk before a stage

| Your words in the plan | `Talk` | What Claude does when the stage starts |
|---|---|---|
| «ask me», «I will tell you the details» | `ask the owner` | asks for the details in one plain line, records the structured prompt of your answer under `Details`, then shows the card |
| «you can propose», «suggest» | `Claude proposes` | shows one proposal: a table with a choice and a reason on each line, and one line on what stays open |
| any other words | `—` | shows the card |

**The card**, in your language:

- «What I will do» — 4–10 concrete bullets: the files, the commands, the tests. Small details with
  an obvious default are decided here. You can change them.
- «Done when» — 1–3 checks that a person can see when they run the app.
- A stage larger than about 3 hours: Claude says so and shows the split into commits.
- The review of the card by Codex, with «now» or «later» for each finding.
- The last line: «Say "go" — I take my recommendation. Or tell me what to change.»

«go», «делай», «ок» or «yes» takes the recommendations and starts the loop. Any other text is a change: Claude applies it,
shows the changed lines and waits again. «Build the next stages without a talk» removes the wait.
A proposal is always one recommendation, never a menu. Claude does not ask about a later stage.

## 4. Files in your project

| File | What it holds | Who changes it |
|---|---|---|
| `docs/IDEA.md` | your idea as a structured prompt | `idea`; `stage` when reality contradicts it |
| `docs/PLAN.md` | the structured prompts of your plan, the stages table, `## Review`, `## Stages` (each with `Plan`, `Done when`, `Review`, `Result`, `QA`), `## Decisions`, `## Later` | `plan`, `stage`, `build`, `fix`, `qa` |
| `CLAUDE.md` | the commands, the structure, the conventions (`Tests:`) | the first code stage; `stage`, `qa` |
| `scripts/gate.sh` | each check that must pass before a commit | the first code stage; you |
| `.githooks/`, `.claude/hooks/solo-guard.sh`, `.claude/settings.json` | the git hooks and the guard | the first code stage |
| `.git/solo-qa/` | the QA test locks (not tracked) | `stage`, only when you ask for QA |

```md
| Id | Stage | Talk | Status |
|---|---|---|---|
| S01 | The stack | Claude proposes | done |
| S02 | Initialize the project | — | done |
| S03 | Add an expense and see the list | — | building |
| S04 | The monthly total | ask the owner | todo |
```

The status goes `todo` → `talk` → `building` → `done`. You can edit each file by hand: the next
command reads the disk. Do not change the commit prefixes (`stage(Sxx):`, `fix:`, `qa:`, `ux:`) or the
trailers (`Solo-Stage:`, `Solo-Fix:`): `qa` and the QA lock read them. The skill never pushes.

## 5. The gate

The first code stage installs the gate, unless you remove it from the card. Without it, Claude runs
the `CLAUDE.md` commands before each commit. With it, git runs `.githooks/pre-commit` before every
commit (`pre-merge-commit` before a merge). Your own commits, in any form, get the same checks:

1. Each locked QA test is in the commit exactly as QA wrote it. This check always runs.
2. The working tree is equal to the commit: no unstaged changes and no untracked files.
3. `scripts/gate.sh` passes: the format, lint, types, tests and build checks of the stack.

`SOLO_GATE_SKIP=1` skips checks 2 and 3 for one commit. The guard hook asks you in the Claude Code
UI before Claude uses `--no-verify`, `SOLO_GATE_SKIP=1` or a change of `core.hooksPath`. It also
asks before a command on `.githooks/` or `.git/solo-qa/`, and before an edit of the gate files or
of a locked QA test. A re-lock and an early `qa-lock.sh clear` get the same question. When the
gate blocks, Claude fixes the cause. It asks for a bypass only when you want one.

- Git's hook works at once. The guard loads when a session starts: restart Claude Code once.
- A fresh clone has no hooks path: run `git config core.hooksPath .githooks`.
- Limits: the guard reads only the command text, and you can always run `git commit --no-verify`.

## 6. Roles

In the loop, `solo-developer` builds and fixes, and the reviewer reads each card and each stage.
The other role agents run only when you ask in words. They prepare and check; they never decide.
In the loop, a role that you asked for runs from your session: an agent cannot start an agent.

| You say | What runs | When |
|---|---|---|
| «research X», «architect: look at Y» | `solo-architect` (no write tools) | before the card; Claude writes one proposal from its output |
| `/solo designer`, «designer» (a stage in `talk`) | `solo-designer`, DESIGN mode (it changes no file) | before the card; Claude writes the card from its design |
| «QA on this stage», «tests first» | `solo-qa`, TESTS mode | after «go», before the build |
| «check it like a user» | `solo-qa`, RUN mode (it changes no file) | after the build; in the loop, its findings go to the QA |
| `/solo designer` (after the build, or no open stage), «check the UX» | `solo-designer`, AUDIT mode (it changes no file) | after the build, before the commit; or at any time |
| «review this stage» | the code reviewer, on the uncommitted changes | outside the loop, after the build; the loop reviews each stage anyway |

- **QA tests first:** at most 8 tests (12 for auth, money, data loss or security), and no code.
  Claude undoes (or shows you) each QA change outside the test paths, and shows you the `Needs a
  PO decision` lines. Then `scripts/qa-lock.sh` locks the tests. Claude never edits a locked test.
- **The designer** speaks for your users. DESIGN gives one design: the problem of the user, the
  flow, the states (empty, loading, error), the visible text, WCAG 2.2 AA, and the interface that
  QA tests. AUDIT uses the app in a browser at 1280 px and 375 px width and gives at most 10
  findings. Claude verifies them; you say what to fix. A card of a UI stage reminds you of it.
- **The code reviewer** is Codex when it is installed, else `solo-reviewer`. You can name it.
  With Codex, the diff and your docs go to OpenAI: for private code, ask for `solo-reviewer`.

## 7. Migration from solo ≤ 0.5

A project from solo ≤ 0.5 continues to work. Run `scripts/install-agents.sh` again after the update.

| Solo ≤ 0.5 | Solo 0.6 |
|---|---|
| `/solo spec`, `/solo slice [Sxx]` | aliases of `/solo idea` and `/solo stage [Sxx]` |
| `/solo skeleton` | removed: Claude tells you to add the initialization as a stage of the plan |
| `docs/SPEC.md` | read as the idea; `/solo idea` is not necessary |
| `docs/DECISIONS.md` | `stage` writes the decisions there, not into `## Decisions` |
| a `docs/PLAN.md` with checkboxes | each slice is a stage: `[ ]` = `todo`, `[~]` = `building`, `[x]` = `done` |
| `slice(Sxx):` commits, the `Solo-Slice:` trailer | `qa`, the git hook and `qa-lock.sh` still read them |
| `/solo tidy`, `tidy:` commits (solo ≤ 0.7) | `tidy` is an alias of `qa`; `qa` counts a `tidy:` commit as a review |
| the frontmatter keys `tidy_every`, `review_with`, `roles` | not used: ask for a review, a role or a reviewer in words |
| the sizes `S` / `M`, the 🔴 mark, roles by risk | not used: roles run only when you ask; risky code still gets the test first |
| question rounds, option menus, assumption checks | removed: Claude records your request and shows one card |
| a verbatim quote in `docs/IDEA.md` or `docs/PLAN.md` (solo ≤ 0.11) | stays as it is; a new text becomes a structured prompt |

## 8. Problems and what to do

| Problem | What to do |
|---|---|
| Claude asks too many questions | Say so. Claude stops the questions and does the smallest correct next step. |
| `/solo` selects the wrong stage | Name the stage: `/solo stage S07`. |
| «solo gate: BLOCKED — scripts/gate.sh failed» | Claude fixes the cause. For a WIP commit, tell Claude: the guard asks you before `SOLO_GATE_SKIP=1`. |
| «BLOCKED — locked QA tests» | `~/.claude/skills/solo/scripts/qa-lock.sh restore S05`, then `git add` the files. To abandon the stage: `qa-lock.sh clear S05`. |
| «BLOCKED — the working tree differs from this commit» | `git add -A`, or stash the rest. For your own partial commit, use `--no-verify`. |
| Claude Code asks «solo guard: …» | Claude wants to bypass or change the gate. Approve only what you asked for. |
| The gate or the guard never runs | `git config core.hooksPath` must show `.githooks`. The hook files must be executable. `/hooks` must list the guard; restart Claude Code. |
| The agents ran as general-purpose | Run `scripts/install-agents.sh`. If they still do not show, restart Claude Code. |
| A stage stays red after 3 attempts | The agent reports `RESULT: BLOCKED`, and the loop stops. Tell Claude what to do: split the stage, change the approach, or examine it yourself. Then `/solo` continues. |
| The loop waits for a permission | Claude Code asks for each command that your permission mode does not allow. Allow the usual commands of the build (for example, with `/permissions`), or use auto mode. |
| Codex is not used | Run `codex login status`. Until Codex works, Claude uses `solo-reviewer`. |

## 9. Cheat sheet

```text
/solo idea <text>     record it as a structured prompt          → tell the plan
/solo plan <stages>   a structured prompt, at most 5 remarks    → the talk of S01
/solo stage [Sxx]     the loop: card + Codex → «go» → build → QA → the talk of the next stage
/solo review [focus]  Codex checks the card again                → «go», or change now / later
/solo build [Sxx]     the build alone, in a fresh agent          → /solo runs the QA
/solo designer        UX/UI: a design before «go», or an audit  → «go», or the findings to fix
/solo fix <bug>       reproduce, pin with a test, minimal fix   → the stage to resume
/solo qa              QA on request: you select the fixes       → the talk of the next stage
/solo                 the next step, from the disk

Talk: ask the owner → you give the details · Claude proposes → one proposal · — → the card
«go» starts the loop · roles only when you ask · never bypass the gate
```
