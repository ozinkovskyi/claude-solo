# Changelog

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
