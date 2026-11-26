# Roles — the solo team

The user is the **CTO / Product Owner**: they decide WHAT to build, choose between options, and
accept the work. The agents prepare and check; they never decide. The roles that run depend on
the risk of the slice, so a small slice stays as fast as it was without roles.

| Role | Who | Can change | How the limit is enforced |
|---|---|---|---|
| **CTO / PO** | the user | everything | — |
| **Architect** | agent `solo-architect` | nothing | no Write/Edit tools |
| **QA** | agent `solo-qa` (TESTS and RUN modes) | new test files only (TESTS); nothing (RUN) | the post-check below + `scripts/qa-lock.sh` |
| **Developer** | the main session (you) | code and docs | the QA lock and the gate |
| **Reviewer** | Codex (`scripts/codex-review.sh`), or agent `solo-reviewer` | nothing | Codex read-only sandbox; no Write/Edit tools |
| **Quality gates** | the project's `scripts/gate.sh` + `.githooks/pre-commit` + `.claude/hooks/solo-guard.sh` | — | git runs the pre-commit hook for every commit; the guard asks the user before a bypass |

## Which roles run

`roles` in the `docs/PLAN.md` frontmatter: `auto` (default; also when the key is missing) |
`off` | `full`.

| `roles: auto` | Architect | QA tests first | Review | QA run | Acceptance before the commit |
|---|---|---|---|---|---|
| `S` slice | — | — | in `tidy` | — | — (the user tries it after) |
| `M` slice | only when research is needed | ✓ | ✓ | — | — |
| `🔴` slice (any size) | ✓ with options | ✓ | ✓ + security focus | ✓ | ✓ |

- **Research is needed** when the slice uses a library, API or service that the project does not
  use yet, or the approach is unclear. Say in one line why the architect runs or does not.
- `roles: off` — Developer + gates only; the review waits for `tidy`.
- `roles: full` — every slice runs the `🔴` set.
- The user can ask for one more role on any slice in words («and run QA on this one»).

Print the set before the work: `roles: architect · QA tests · dev · gate · review (codex) · QA run · acceptance`.

## Dispatch

- Use `subagent_type: solo-architect | solo-qa | solo-reviewer`. When that type is not in the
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
| Architect (slice) | the slice row; the SPEC parts that it `Covers`; the related `DECISIONS` lines; «Options and a plan for Sxx» |
| Architect (stack) | `docs/SPEC.md` (Stack and constraints, Core loop, data, deploy); «Stack options for the skeleton» |
| QA, TESTS mode | «Mode: TESTS»; the slice id and row with `Done when`; the SPEC parts; the interface from the plan; and the limits line below, word for word |
| QA, RUN mode | «Mode: RUN»; the slice id and row; the interface; the dev command from `CLAUDE.md` |
| Reviewer | the output of `../scripts/codex-review.sh --print-brief <range> [--focus …]` |

The QA limits line (put it into every TESTS brief, with N = 8 for `M`, 12 for `🔴`):

> Limits: at most N tests — a table-driven test counts as one. Write no implementation of any
> kind, not even a throwaway copy outside the repo. Return exactly the TESTS-mode format, with a
> separate `Needs a PO decision:` line for every behaviour that the SPEC does not define (do not
> decide it yourself in the tests — write the simplest reading and list it there).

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
4. Show the user the `Assumed interface` and `Needs a PO decision` lines briefly. The PO
   decisions that change this slice (at most 4) → one `AskUserQuestion` now, the simplest
   reading as the recommended option; the answers go to `docs/SPEC.md`, and QA adjusts the
   tests. The rest → Open questions in `docs/SPEC.md`.
5. Lock: `../scripts/qa-lock.sh lock <Sxx> <the QA test files>`. From now on the developer
   never edits these files: the guard hook asks the user before such an edit, before a second
   `lock` over an active lock (after QA changed a test, the user already chose that path), and
   before a `clear` that comes ahead of the slice commit. The pre-commit hook refuses a commit
   whose staged copy differs from the lock, lacks the file, or stages it as a symlink.

## Review and findings

- `codex` → `../scripts/codex-review.sh <range> [--focus "<text>"]` from the repo root, Bash
  timeout 600000. Exit 3 or 4 → say so in one line and use `solo-reviewer` with the same brief.
  Never skip the review silently.
- `claude` → `solo-reviewer` with the `--print-brief` output.
- `both` → the Codex command and the `solo-reviewer` agent in the same message; merge, remove
  duplicates, tag each finding `codex` / `claude` / `both`.
- Range: a slice → `--uncommitted`; `tidy` → `--base <base>`.
- **Verify every finding yourself** — open the line, or repeat the QA step. Drop false positives
  and name them: the other model can be wrong too.
- One multi-select `AskUserQuestion` with the verified findings (high ones marked as recommended
  in their description). Not selected: high/med → `## Chores` in `docs/PLAN.md`; low → dropped,
  listed in the handoff.
