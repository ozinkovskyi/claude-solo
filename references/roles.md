# Roles — the loop, and the roles on request

The owner is the architect and decides. Two agents work in each stage of the loop (`loop.md`)
without a request: `solo-developer` builds and fixes in a fresh context, and the reviewer (Codex,
else `solo-reviewer`) reads the card before «go» and the commits after the build. The other role
agents run **only when the owner asks** for them in words: «QA on this stage», «review this
stage», «research X», «architect: look at Y», «designer», «check the UX». The command
`/solo designer` (`designer.md`) runs the designer too. They prepare and check; they never decide.

| Role | Who | Can change | How the limit is enforced |
|---|---|---|---|
| **Owner** | the user | everything | — |
| **Architect** | agent `solo-architect` | nothing | no Write/Edit tools |
| **QA** | agent `solo-qa` (TESTS and RUN modes) | new test files only (TESTS); nothing (RUN) | the post-check below + `scripts/qa-lock.sh` |
| **Designer** | agent `solo-designer` (DESIGN and AUDIT modes) | nothing | no Write/Edit tools + the designer post-check below |
| **Orchestrator** | the main session (you): the talk, the review of the card, the loop | the card and `docs/PLAN.md` in the talk; code only outside the loop (`fix`, `qa` on request, `designer`) | the QA lock and the gate |
| **Developer** | agent `solo-developer` (BUILD and QA modes), in a fresh context | code and docs of one stage | the QA lock, the gate and the checks of `loop.md` |
| **Reviewer** | Codex (`scripts/codex-review.sh`), or agent `solo-reviewer` | nothing | Codex read-only sandbox; no Write/Edit tools |
| **Quality gates** | `scripts/gate.sh` + `.githooks/pre-commit` + `.claude/hooks/solo-guard.sh` | — | git runs the pre-commit hook for every commit; the guard asks the owner before a bypass |

| The owner asks | What runs | When in the stage |
|---|---|---|
| «research X», «architect» | `solo-architect` | before the card: use its output to write **one** recommendation in the card — never show the owner its options as a menu |
| «designer», «UX for this stage», «design X» | `solo-designer` DESIGN mode | before the card: use its design to write the card (the flow, the states, the visible text) — **one** design, never a menu |
| «QA on this stage», «tests first» | `solo-qa` TESTS mode, then the post-check and the lock | after «go», before the build |
| «check it like a user» | `solo-qa` RUN mode | in the loop: after the stage commit, and its findings go to the QA phase; outside the loop: after the build, before the commit |
| «check the UX», «designer: look at it», «UX audit» | `solo-designer` AUDIT mode | the same as RUN mode; or at any time, on the whole product |
| «review this stage» | the reviewer, range `--uncommitted` | outside the loop: after the build, before the commit. In the loop, phase 3 already reviews each stage |

## Dispatch

- Only the main session starts agents. An agent cannot start another agent: the roles of a stage
  in the loop run from the main session, before or after the agent `solo-developer`.
- Use `subagent_type: solo-architect | solo-designer | solo-developer | solo-qa | solo-reviewer`. When that type is not in the
  list of available agents (not installed, or not loaded yet — a restart loads it), use
  `general-purpose` and put the body of `../agents/solo-<role>.md` (the text after the
  frontmatter) at the start of the prompt. The post-checks run in both cases.
- If `~/.claude/agents/solo-qa.md` is missing or differs from `../agents/solo-qa.md`, run
  `../scripts/install-agents.sh` once. Claude Code usually loads new agents at once; if the type
  is still missing, use the fallback and say in the handoff that a restart loads the agents.
- Give each role only its brief. Never add your own opinion of the code to a QA or a review
  brief: the value is an independent read.

| Role | Brief |
|---|---|
| Architect | the stage row and its `Details`; `docs/IDEA.md`; the related `## Decisions` lines; the owner's question in words |
| Designer, DESIGN mode | «Mode: DESIGN»; the stage row and its `Details`; `docs/IDEA.md`; the related `## Decisions` lines; the dev command from `CLAUDE.md`; the owner's words |
| Designer, AUDIT mode | «Mode: AUDIT»; the stage id, its `Details` and `Done when`, or «the whole product»; the dev command from `CLAUDE.md`, or the URL of the running app; the owner's focus |
| QA, TESTS mode | «Mode: TESTS»; the stage id, its `Details` and `Done when`; `docs/IDEA.md`; the interface from the card; and the limits line below, word for word |
| QA, RUN mode | «Mode: RUN»; the stage id, its `Details` and `Done when`; the interface; the dev command from `CLAUDE.md` |
| Reviewer | the output of `../scripts/codex-review.sh --print-brief <range> [--focus …]` |
| Developer | the prompt of BUILD or QA mode in `loop.md`, word for word |

The QA limits line (put it into every TESTS brief, with N = 8, or 12 for auth, money, data loss or security):

> Limits: at most N tests — a table-driven test counts as one. Write no implementation of any
> kind, not even a throwaway copy outside the repo. Return exactly the TESTS-mode format, with a
> separate `Needs a PO decision:` line for every behaviour that the idea and the stage details do not define (do not
> decide it yourself in the tests — write the simplest reading and list it there).

## The designer post-check

The designer changes no file. A `general-purpose` fallback has the write tools, and Bash or a
browser tool can write a file too.

1. Before the dispatch: `../scripts/qa-lock.sh snapshot <Sxx>`. Use the id of the current stage,
   or of the last `done` stage for an audit of the whole product.
2. After it: `../scripts/qa-lock.sh changed <Sxx>`. Each path in the output is a change of the
   designer. Undo it when it was clean before (a new file → delete it; a tracked file →
   `git checkout -- <path>`). A file that was already dirty → show the owner its diff and ask.
   Say what you undid in one line.
3. **Verify each finding** of an audit: open the page or the line. Drop a false finding and name
   it.
4. DESIGN mode: write the card from the design. Put the `Needs a decision from the owner` lines
   into the card, each with the simplest reading that you recommend.
5. AUDIT mode in the loop (`loop.md` phase 2 step 6): do steps 1 and 2, skip step 3, and give
   the findings to phase 3. The agent `solo-developer` verifies and decides them.
   AUDIT mode outside the loop: show the verified findings as a numbered list, each with the fix.
   The owner says in words what to fix. The fixes go into the current stage, or into a `ux:` commit after an audit
   of the whole product (`designer.md` step 7). Not fixed: high/med → `## Later` in
   `docs/PLAN.md`; low → dropped, listed in the end block.

## The QA post-check (TESTS mode)

1. Before the dispatch: `../scripts/qa-lock.sh snapshot <Sxx>` (checksums of every changed and
   untracked file, one by one).
2. After it: `../scripts/qa-lock.sh changed <Sxx>` lists every file that QA created, changed or
   deleted. Each must be a test path (the `Tests:` line in `CLAUDE.md` → Conventions). A path
   that is not a test → undo it when it was clean before (a new file → delete it; a tracked file
   → `git checkout -- <path>`); a file that was already dirty → show the user its diff and ask.
   Say what you undid in one line.
3. Run the new tests. Each must fail because the feature is missing. A test that is red for
   another reason (a syntax error, a broken import of existing code) or green before the code
   exists → send it back to `solo-qa` once with the reason; still wrong → drop it and say so.
4. Show the owner the `Assumed interface` and `Needs a PO decision` lines briefly, each with the
   simplest reading that you recommend. Stop. The owner answers in words; the answers go to the
   stage `Details`, and QA adjusts the tests.
5. Lock: `../scripts/qa-lock.sh lock <Sxx> <the QA test files>`. From now on the developer
   never edits these files: the guard hook asks the user before such an edit, before a second
   `lock` over an active lock (after QA changed a test, the user already chose that path), and
   before a `clear` that comes ahead of the stage commit. The pre-commit hook refuses a commit
   whose staged copy differs from the lock, lacks the file, or stages it as a symlink.

## Review

- `codex` → `../scripts/codex-review.sh <range> [--focus "<text>"]` from the repo root, Bash
  timeout 600000. Exit 3 or 4 → say so in one line and use `solo-reviewer` with the same brief.
  Never skip the review silently.
- `claude` → `solo-reviewer` with the `--print-brief` output.
- The reviewer: Codex when `command -v codex` succeeds, else `solo-reviewer`. The owner can name it.
- Range: the card before «go» (the review of the talk, and `/solo review`) → `--plan <file>`;
  phase 3 of the loop and `/solo qa` → `--base <base>`; «review this stage» → `--uncommitted`.
- **Verify every finding** — open the line, or repeat the QA step. Drop false positives and name
  them: the other model can be wrong too. In phase 3 of the loop, the agent `solo-developer`
  verifies and decides them (`qa.md` → «The fix in the loop»).
- Outside the loop, show the verified findings as a numbered list, each with the fix you
  recommend. The owner says in words what to fix. Not fixed: high/med → `## Later` in
  `docs/PLAN.md`; low → dropped, listed in the end block.
