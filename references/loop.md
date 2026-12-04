# The loop — the main flow of each stage

The loop is the default flow of `/solo` and `/solo stage`. The owner decides one time for each
stage: after the card and its review, the owner says «go». Then the build, the QA and the fix run
without the owner. Then the loop shows the card of the next stage, and waits again.

```text
 talk (this session)                  build (fresh agent)       QA (Codex + fresh agent)
 card → Codex review → now / later ─«go»─▶ stage(Sxx) commit ───▶ review → fix → qa: commit ─┐
   ▲  the owner decides here, and only here                                                  │
   └────────────────────────────── the card of the next stage ◀──────────────────────────────┘
```

**Fresh context instead of `/clear`.** Claude cannot type `/clear`: it is a command of the Claude
Code UI. Each phase after «go» starts in a new agent. A new agent has an empty context and reads
the state from the disk. This gives the same result as `/clear` and `/solo`.

## Who does what

- **The main session (you)** is the orchestrator. It talks with the owner, starts the agents and
  checks their reports. It does not read the code of a build, and it does not fix code. Thus its
  context stays small across many stages.
- **`solo-developer`** builds the stage (BUILD mode) and fixes the QA findings (QA mode), each time
  in a fresh context.
- **The reviewer** reads the card before «go» and the commits after the build: Codex, else
  `solo-reviewer`. Codex runs in its own process with its own context.
- Only the main session starts agents. An agent cannot start another agent.

## Phase 1 — the talk (`stage.md` steps 1–3)

The card, the review of the card (`review.md`) and the decision of the owner. The loop waits here,
and only here. When the owner said «build the next stages without a talk», take your own
recommendation for each finding, show the card and the findings, and do not wait.

## Phase 2 — the build

1. **A role that the owner asked for** — the `Roles` line of the stage section (`roles.md`):
   TESTS mode of `solo-qa` runs now, before the dispatch, with its post-check and its lock. Its
   `Needs a PO decision` lines stop the loop until the owner answers. A lock of Sxx exists
   (`.git/solo-qa/Sxx/files.sha`) → the tests are done: do not run TESTS mode again.
2. **The agent.** `subagent_type: solo-developer`. When that type is not in the list of available
   agents, use `general-purpose` and put the body of `../agents/solo-developer.md` (the text after
   the frontmatter) at the start of the prompt.
3. **The prompt** has only these lines, in STE English. Add no opinion of the code:

   ```text
   Mode: BUILD
   Project root: <absolute path>
   Skill folder: <absolute path of this skill>
   Stage: Sxx — <title>
   The owner said «go» for the card in docs/PLAN.md → ### Sxx (Plan, Done when, Review).
   The uncommitted changes of docs/PLAN.md come from the talk of this stage.
   Words of the owner that are not on the disk: <none, or the text>
   ```

4. **Wait** for the report. A background agent tells you when it ends. Do not read its files and
   do not poll it while it runs.
5. **Check** the report and the disk:
   - the report starts with `RESULT: DONE`;
   - `git log -1 --format=%s` is `stage(Sxx): …`;
   - `git status --short` shows nothing;
   - the status of Sxx in `docs/PLAN.md` is `done`.
   One check fails → **Stop** (below).
6. **Roles after the build**, only when the `Roles` line names them: RUN mode of `solo-qa`, the
   AUDIT mode of `solo-designer` (with its post-check) and «review this stage». Their findings go
   to phase 3 with the findings of the reviewer. Do not verify them yourself.

## Phase 3 — the QA and the fix

1. **Skip** this phase when the stage commit changed only files in `docs/` (a decision-only
   stage). Go to phase 4.
2. **The range.** `base` = the newest `qa:` or `tidy:` commit, else `root`: all of the commits,
   the first commit too. The first commit of a project is often the commit of its first stage.
3. **The review.** From the project root: `../scripts/codex-review.sh --base <base>`, Bash timeout
   600000. Exit 3 or 4 → say so in one line, and dispatch `solo-reviewer` with the output of
   `../scripts/codex-review.sh --print-brief --base <base>` (`roles.md` → «Review»). Never skip the
   review silently. Do not verify the findings here: the developer agent verifies them in a fresh
   context.
4. **The agent.** `solo-developer` (or the fallback of phase 2), with this prompt:

   ```text
   Mode: QA
   Project root: <absolute path>
   Skill folder: <absolute path of this skill>
   Stage: Sxx — <title>
   Range: <base>..HEAD   (for root: all of the commits up to HEAD)
   Reviewer: Codex | solo-reviewer
   Findings, as the reviewer gave them:
   <the list, word for word, or NO FINDINGS>
   ```

5. **Wait**, then **check**: the report starts with `RESULT: DONE`; `git log -1 --format=%s` starts
   with `qa:`; `git status --short` shows nothing. One check fails → **Stop**.

## Phase 4 — the next stage

1. **Self-check (4)**: (1) the stage commit exists with its trailer, and the status is `done`;
   (2) the `qa:` commit exists, or the skip of phase 3 has its reason; (3) `git status` is clean;
   (4) the report of each agent is in hand. Report each item that stays open.
2. Print the end block (`handoff.md`) for the stage: the two commits, the evidence of the build
   (the report, or the `Result` line), and the numbers of the QA findings (fixed, in `## Later`,
   dropped).
3. In the same reply, start phase 1 for the next `todo` stage: its card and the review of the card.
   Then wait for the owner.
4. No `todo` stage → «The plan is done», and ask for the next stages in one plain line.

## Stop

The loop stops and waits for the owner when:

- an agent reports `RESULT: BLOCKED`, or a check of phase 2 or 3 fails. Show the reason in 1–3
  lines and `git status --short`. Do not fix it yourself. The owner says what to do; `/solo` then
  continues the loop from the disk;
- the owner says «stop», or interrupts the session. The next phase does not start;
- the guard hook or a permission prompt asks the owner. The agent waits for the answer. The loop
  runs with no questions only when the permission mode of the session lets the commands of the
  build run.

## Continue from the disk

`/solo` finds the phase (`SKILL.md` → «State detection»). A stage in `building` → phase 2: the new
agent continues from the diff. The newest stage commit has no `qa:` commit after it → phase 3. A
stage in `talk` → phase 1. Thus a `/clear` or a restart at any point loses nothing.

## Each phase as a manual command

The owner can start each phase alone. Then the loop stops after that phase.

| Command | The phase |
|---|---|
| `/solo review [focus]` | phase 1: the review of the card again, for example after a change of the card |
| `/solo build [Sxx]` | phase 2 only (`build.md`) |
| `/solo qa` | phase 3 on request: the owner selects the findings to fix (`qa.md`) |
