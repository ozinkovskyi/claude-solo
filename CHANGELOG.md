# Changelog

## 0.13.0 — 2026-12-04 · The loop: a review before «go», then the build and the QA without the owner

- The loop is the main flow of `/solo` and `/solo stage` (new `references/loop.md`). The owner
  decides one time for each stage, at «go». Then the build, the QA and the fix run without the
  owner, and the talk of the next stage starts.
- The talk: Claude shows the card, and in the same reply Codex (else `solo-reviewer`) reviews it.
  Claude verifies each finding and recommends «now» (into the card) or «later» (into `## Later`).
  «go» takes the recommendations; «take 2 now» or «defer 1» changes them.
- On «go», the full card goes into the stage section (`Plan`, `Done when`, `Review`): the build
  reads only the disk.
- Fresh context instead of `/clear`: Claude cannot type `/clear`, so each phase after «go» starts in
  a new agent. New agent `agents/solo-developer.md`: BUILD mode builds the stage and makes the
  `stage(Sxx)` commit; QA mode verifies the findings of a Codex review of the commits, fixes the
  true ones, puts the large ones in `## Later` and makes the `qa:` commit. It never asks the owner:
  when it is blocked, it reports `RESULT: BLOCKED`, and the loop stops.
- Each phase also runs alone: `/solo review` (the card again), the new `/solo build [Sxx]`
  (`references/build.md`), and `/solo qa` (the owner selects the fixes).
- `/solo` continues the loop from the disk: a stage in `building` → the build; a stage commit
  without a `qa:` commit after it → the QA. A `/clear` at any point loses nothing.
- The stage section of `templates/PLAN.md` has the lines `Plan`, `Review` and `QA`.
- After an update, run `scripts/install-agents.sh`.

## 0.12.0 — 2026-12-02 · Structured prompts by default

- New `references/structured-prompt.md`. Claude writes each dictated or typed text of the owner as a
  structured prompt in ASD-STE100 English, shows it first, and works from it in the same reply.
- `docs/IDEA.md`, `docs/PLAN.md` and the `Details` of a stage get the structured prompt, not the raw
  text. In `docs/IDEA.md`, it replaces the quote and the 3–7 bullets.
- It is on by default and needs no hook. When a hook of the user already wrote a structured prompt of
  the same text, Claude uses that one. «Record it as I said it» keeps one text verbatim.
- A verbatim quote in a file from solo ≤ 0.11 stays as it is.

## 0.11.0 — 2026-12-01 · `/solo designer` — the designer as a command

- New command `designer` (`references/designer.md`): `/solo designer [design|audit] [focus]`.
- The state of the plan sets the mode: a stage in `talk` → DESIGN, and Claude changes the card; a
  stage in `building` → AUDIT of the stage; no open stage → AUDIT of the whole product. The word
  `design` or `audit` sets the mode explicitly.
- The fixes of an audit of the whole product go into one commit `ux: <summary>`.
- The card of a UI stage names the command: «A UX/UI designer is available: `/solo designer`.»

## 0.10.0 — 2026-12-01 · `solo-designer` — a UX/UI designer that speaks for the users

- New role agent `agents/solo-designer.md`. It runs only when the owner asks, and it changes no
  file (`disallowedTools: Write, Edit, NotebookEdit` and a post-check with `qa-lock.sh`).
- DESIGN mode («designer», «UX for this stage»): before the card, it finds the problem of the
  user and gives one design. The design has the flow, the screens, the states, the visible text,
  WCAG 2.2 AA and the interface that QA tests. Claude writes the card from it.
- AUDIT mode («check the UX», «UX audit»): after the build, or on the whole product. It uses the
  app in a browser at 1280 px and 375 px width and gives at most 10 findings, the largest harm to
  the user first. Claude verifies them; the owner says what to fix.
- The card of a stage that changes what a user sees or does reminds the owner of the designer in
  one line.
- After an update, run `scripts/install-agents.sh`.

## 0.9.1 — 2026-12-01 · The guard asks only when a command can go around the gate

- `templates/solo-guard.sh` reads the words of each command, not the full text. The body of a
  heredoc is data, and a text in quotes is one word. In one project, 3250 Bash commands gave 186
  questions before and 3 after; each of the 3 installs or changes the gate.
- A command that only reads or runs a gate file passes (`ls .git/solo-qa`, `scripts/gate.sh`).
  A command that can change one asks: a redirection, `rm`, `mv`, `chmod`, `sed -i`, a copy to it,
  a script. The Bash check now also covers `scripts/gate.sh`, `.claude/settings*.json` and
  `.claude/hooks/`.
- `-n` asks only as a flag of `git commit`, `SOLO_GATE_SKIP` only as an assignment.
  `git config core.hooksPath .githooks` passes. `-c core.hooksPath=…` passes in a temporary
  folder (a demo repo). `git merge --no-verify` asks.
- awk reads bytes (`LC_ALL=C`): a UTF-8 text does not stop it. When awk fails, the guard asks.
- After an update, copy the template into each project: `.claude/hooks/solo-guard.sh`.

## 0.9.0 — 2026-11-30 · `/solo review` — another model checks the plan of Claude

- New command `review` (`references/review.md`). In the talk of a stage, before «go», Codex reads
  the card of Claude («What I will do», «Done when»), a proposal or a split. It checks the plan
  against the owner's words, `## Decisions`, `CLAUDE.md` and the code as it is now.
- New brief `references/plan-review-brief.md` and the mode `--plan <file>` of
  `scripts/codex-review.sh`. Without Codex, `solo-reviewer` gets the same brief.
- Claude verifies each finding and shows a numbered list with a change to the card for each. The
  owner takes the findings in words. The review changes no file and makes no commit.
- For a stage in `building`, `review` runs the code review of the stage (`--uncommitted`).

## 0.8.0 — 2026-11-27 · `/solo tidy` is now `/solo qa`

- The command `tidy` is now `qa`: `references/qa.md`, commits `qa: <summary>`. `tidy` stays an
  alias, and `qa` counts a `tidy:` commit as a review.
- The `qa` command is not the QA role: «QA on this stage» still goes to `stage` and runs
  `solo-qa`.

## 0.7.0 — 2026-11-27 · Names and folders that read as a map

- New `references/names-and-folders.md`. Each name tells what the code does: a verb for a
  function, a question for a boolean, a noun for a type, full words, no `utils` or `helpers`. One
  role has the same suffix in each feature.
- The first code stage chooses the folder architecture by feature (`src/features/<feature>/`,
  `src/shared/`, `src/adapters/`, a thin entry point). `CLAUDE.md` → `Structure` and
  `## Decisions` record it.
- A pattern (adapter, repository, registry, composition root) only where a second case or a test
  needs it. Its name is in the file name.
- `stage`, `fix`, the review brief, the architect, QA and the `CLAUDE.md` template use the new
  rules. A stage does not rename or move other code: that goes to `## Later`.

## 0.6.0 — 2026-11-26 · The owner designs, Claude builds

**Breaking:** the workflow is now led by the owner. The interview, the option menus and the
generated plan are gone.

- New flow: `idea → plan (the owner's) → review → [talk → go → build] → …`.
- `/solo idea` records the owner's words in `docs/IDEA.md` — no questions, nothing added.
- `/solo plan` records the owner's stages in `docs/PLAN.md` (a table: id, stage, talk mode,
  status), reviews them in at most 5 short remarks, and starts the talk of the first stage.
- `/solo stage` replaces `slice`: before each stage, Claude asks for the details
  (`ask the owner`), makes one proposal (`Claude proposes`), or shows «What I will do» and
  «Done when» (`—`). It builds only after the owner says «go». Commit `stage(Sxx): <title>`,
  trailer `Solo-Stage: Sxx`.
- `references/talk.md` replaces `ask-style.md`: never `AskUserQuestion`, never a menu; ask only
  when blocked, in one plain line.
- The skeleton is no longer a command: the initialization is a stage of the owner's plan. Its
  card includes the tooling, a smoke test, `CLAUDE.md` and the gate (`references/gate.md`).
- Roles run only when the owner asks («QA on this stage», «review it», «research X»). `/solo tidy`
  runs only when the owner asks; the end block offers it after 4 stages.
- Decisions live in `## Decisions` of `docs/PLAN.md`. No `docs/SPEC.md` or `docs/DECISIONS.md`
  for new projects.
- The chat is in the owner's language; files stay in ASD-STE100.
- The gate accepts `Solo-Stage` and `Solo-Slice` trailers; `scripts/test-gate.sh` has 31 checks.
- Compatibility: `spec` and `slice` are aliases; `docs/SPEC.md`, `docs/DECISIONS.md` and a
  checkbox `docs/PLAN.md` from solo ≤ 0.5 still work.
- Removed: `references/spec.md`, `skeleton.md`, `slice.md`, `ask-style.md`; `templates/SPEC.md`,
  `DECISIONS.md`; the PLAN frontmatter (`tidy_every`, `review_with`, `roles`); slice sizes and
  risk marks.

## 0.5.0 — 2026-11-26 · Open source

- Open source under the MIT License.
- **SOLID at solo scale** (`references/solid.md`): the developer, the architect, QA and the
  reviewer use the SOLID principles — one responsibility per module, external services behind
  small interfaces that tests can fake — with no abstraction without a second case or a test
  need. The project `CLAUDE.md` template carries the rule.
- The goal is now explicit: Solo keeps **cognitive ownership** with the user. A new principle in
  `SKILL.md` — options with costs, never a silent choice; the reason on disk; small diffs; the
  handoff names what to read and what to try.

## 0.4.0 — 2026-11-26 · ASD-STE100 everywhere

- Every text that Solo writes follows ASD-STE100 Simplified Technical English: the project docs,
  commit messages, code comments, questions and options, the status line, the handoff, the agent
  briefs and outputs, and the review findings. The rules are in `references/ste.md`.
- The user can write in any language; Solo answers in STE English. `docs/SPEC.md` keeps the
  user's original words as a quote when they are not in English.
- The role agents and the review brief carry the same rules. The project `CLAUDE.md` template
  asks for STE in normal sessions too.

## 0.3.0 — 2026-11-26 · The gate moves into git

Two cross-model reviews of the skill itself (Codex CLI) found 20 issues; all were fixed.

- **Git pre-commit hook** (`.githooks/pre-commit` + `pre-merge-commit`) runs the gate before every
  commit, whatever the command form. It checks the locked QA tests against the staged files, and
  it refuses a commit whose working tree differs from it.
- **Guard hook** (`solo-guard.sh`) asks the user before any bypass: `--no-verify`, `SOLO_GATE_SKIP`,
  a hooks-path change, an edit of the gate or of a locked test, a re-lock or an early clear.
- `qa-lock.sh`: slice-id validation, an exact file snapshot (`snapshot` / `changed`), `prune` for
  stale locks, no symlinks.
- Protocol fixes: an interrupted slice commit resumes; `tidy` falls back to the first `plan:` commit;
  blocked `after` dependencies are reported; a fresh clone gets a hooks-path repair.
- `scripts/test-gate.sh`: 26 end-to-end checks.

## 0.2.0 — 2026-11-26 · The team

- Role agents: `solo-architect`, `solo-qa` (tests first, then a live run), `solo-reviewer`.
- Roles join a slice by risk (`roles: auto | off | full`): `S` → none, `M` → QA + review,
  🔴 → all roles + the user's acceptance.
- QA tests are locked (`qa-lock.sh`); the QA brief carries hard limits.
- Per-slice Codex review on uncommitted changes (`codex-review.sh --uncommitted`).

## 0.1.0 — 2026-11-25 · The loop

- `spec → skeleton → plan → slice → tidy`, plus `fix`; bare `/solo` detects the next stage from
  the disk and git.
- SDD-style handoff block, gates, explanatory questions, structural self-check, one commit per
  stage.
- Cross-model review with Codex CLI in `tidy` (read-only sandbox), with a Claude fallback.
