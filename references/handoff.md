# The end block — what every command prints last

Short, in the owner's language. Paths, commands and commit subjects stay exact.

```md
**Done:** <1–3 lines: what was built or written> · commit `<short-sha> <subject>` (or «no commit yet»)
**Check:** `<real/path>` — <what to look at> · try: `<command>` → <what to see>
**Self-check:** N/N
```

Then the next step, in the same reply:

| After | The next step |
|---|---|
| `idea` | «Tell the plan: the stages in order.» |
| `plan` | the talk of the first stage (`stage.md` step 2) |
| `stage` (the loop) | after the QA of the stage: the talk of the next stage, with the review of its card; nothing open → «The plan is done» and ask for the next stages |
| `build` | one line: «`/solo` continues the loop: the QA of Sxx.» |
| `review` | «Say "go" — I take my recommendation. Or tell me what to change.» |
| `designer` | DESIGN: «Say "go", or tell me what to change.» · AUDIT: one line: which findings to fix; after a `ux:` commit, the talk of the next stage |
| `fix` | one line: the stage to resume, named explicitly |
| `qa` | `/solo` continues the loop: the talk of the next stage |

## Rules

- Print the block once, as the last output before the next talk. Never end on a bare «Next: X».
- **Check** lists every file the command wrote or changed. For a stage that builds code, add one
  concrete «try it» action.
- A self-check failure reads `Self-check: 4/5 — <item> unresolved` — never hide it.
- `/clear` is optional: say «`/clear` is safe now — `/solo` resumes from disk» only when the
  context is large.
- After the gate was installed: say that a restart of Claude Code loads the guard hook.
- After a stage of the loop, the `Done` line has the two commits (`stage(Sxx)` and `qa:`), and one
  line tells the QA findings: fixed, in `## Later`, dropped.
- A `stage(` commit without a `qa:` commit after it (for example, after `/solo build`) → one line:
  «`/solo` runs the QA of Sxx.»
