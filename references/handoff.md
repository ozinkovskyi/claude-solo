# Stage handoff — the block every solo stage prints last

Same contract as the SDD handoff: the user sees what changed, which files to check, and the exact
next command, copy-ready. Print it **once, as the very last output of every run** — never end on
bare prose or a bare «Next: X».

## The block

````md
## ✅ solo <stage> — <subject, e.g. S05 "Edit an expense">

**What I did**
- <1–3 bullets: what was built/written + the commit: `<short-sha> <subject>`>
- self-check: N/N pass

**Review before continuing**
- `<real/path>` — <what to look at>
- <for slice/skeleton: one concrete thing to try yourself, with the command — e.g. `npm run dev` → add an expense>

**Run next**
1. `/clear` — mandatory (fresh context; the next stage re-reads everything from disk)
2. then run:
   ```
   /solo slice
   ```
   ↳ or `/solo tidy` — <only when a real alternative exists, with the reason>

<sub>Tip: bare `/solo` also detects and runs the next stage.</sub>
````

## Rules

- Write the block in ASD-STE100 (`ste.md`): short sentences, the imperative, simple words.
- **What I did** is self-contained: name the files and the commit (short sha + subject) so the
  user does not scroll up. A slice where roles ran adds one roles line, for example
  `- roles: architect (2 options, you chose 1) · QA 6 tests red→green · gate ✓ · review: codex — 3 findings, 1 false · QA run — 1 finding, fixed`. The `self-check: N/N pass` line is mandatory — a failure reads
  `self-check: 4/5 — <item> unresolved (see above)`.
- **Review** lists every file the stage wrote or changed, as real paths, plus one line on what to
  look at. For stages that build code, add one concrete «try it yourself» action.
- **Run next**: the command goes in a fenced block with the real slice id when relevant
  (`/solo slice S06`). Add a `↳ or` line only for a real alternative.
- Substitute every placeholder. Never print a literal `<stage>` or `Sxx`.

## Variants

| Variant | When | `/clear` | Run next |
|---|---|---|---|
| **Forward** | spec → skeleton → plan → slice; slice → slice; tidy → slice | mandatory | the next stage |
| **Tidy due** | slice done and the tidy counter reached `tidy_every` | mandatory | `/solo tidy` ↳ or `/solo slice` (postpone the tidy) |
| **Loop-back** | slice stopped on red, the user asked for changes, or a split left work open | **no** — stay in context | «tell me what to change» or `/solo slice Sxx` to continue |
| **Utility** | `fix` | optional (recommend it only if the context is large) | resume: the stage bare `/solo` would pick, named explicitly |
| **Milestone** | tidy ran and the current version has no open slices | mandatory | «<version> done»: try it for real or deploy it, then `/solo plan` for the next version |
| **SDD handoff** | a slice meets an SDD trigger and the user chose SDD | mandatory | `/sdd:survey` (if `docs/architecture-map.md` is absent) ↳ then `/sdd:specify <slug> --depth=easy` |

## Canonical sequence

| Stage | Review before continuing | Run next |
|---|---|---|
| `spec` | `docs/SPEC.md` — Outcomes, Out of scope, Assumptions | `/solo skeleton` |
| `skeleton` | `CLAUDE.md` (Commands), `docs/DECISIONS.md`, `scripts/gate.sh`, the dev command to run it | restart Claude Code (loads the guard hook), then `/solo plan` |
| `plan` | `docs/PLAN.md` — the order and the first 3 slices | `/solo slice` |
| `slice` | `git show --stat HEAD`, the PLAN row, one try-it action | `/solo slice` ↳ or `/solo tidy` |
| `tidy` | the tidy commit, `docs/PLAN.md` Chores/Later | `/solo slice` · milestone |
| `fix` | the fix commit + the pinning test | resume |
