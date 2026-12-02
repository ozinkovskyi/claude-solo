# Command: designer — the UX/UI designer speaks for the users

Runs only when the owner asks: `/solo designer [design|audit] [focus]`. The agent `solo-designer`
finds what stops the users of the product and proposes the smallest design that removes it. It
changes no file. The owner decides what goes into the card and what Claude fixes.

The same role runs when the owner says «designer» or «check the UX» in the talk of a stage
(`roles.md`). This command finds the mode and the stage from the disk.

## Mode

The first word `design` or `audit` sets the mode. Without it, the state of `docs/PLAN.md` sets it:

| The state | Mode | What the designer reads |
|---|---|---|
| A stage in `talk` | DESIGN | the stage, before «go»: Claude changes the card from the design |
| A stage in `building` | AUDIT | the built stage, before its commit |
| No stage in `talk` or `building` | AUDIT | the whole product |

`design` and no stage in `talk` → select the next stage and start its talk (`stage.md` steps 1–2)
without the card. Then continue. The text after the mode word, or after `designer`, is the focus
of the owner: `/solo designer audit the search dropdown`.

## Gate

- No `docs/PLAN.md` → one line: «Tell the plan first (`/solo plan`).» Stop.
- DESIGN, and the stage has the mode `ask the owner` and no `Details` → one line: «Tell the
  details first.» Stop.
- AUDIT of the whole product, and the working tree has changes → the same plain-line question as
  in `stage.md`.
- `.git/solo-qa/` exists → run `../scripts/qa-lock.sh prune`.

## Protocol

1. **Say the mode** in one line: «Designer: DESIGN of S29», «Designer: AUDIT of S29» or
   «Designer: AUDIT of the whole product».
2. **Snapshot:** `../scripts/qa-lock.sh snapshot <Sxx>`. Use the id of the stage, or of the last
   `done` stage for the whole product.
3. **Dispatch** `solo-designer` (`roles.md` → «Dispatch») with the brief of its mode
   (`roles.md` → the brief table) and the focus of the owner. Give it only the brief. Never add
   your own opinion of the UI: the value is an independent read.
4. **Post-check:** `../scripts/qa-lock.sh changed <Sxx>`. Undo each change of the designer by
   `roles.md` → «The designer post-check».
5. **Verify** each item yourself. DESIGN: compare the design with the owner's request, `## Decisions`
   and the code. AUDIT: open the page or the line of each finding. Drop the false items and name
   them.
6. **Show:**
   - DESIGN → the card of the stage with the design in it: only the changed lines. Then the
     `Needs a decision from the owner` lines, each with the simplest reading that you recommend.
     The last line: «Say "go", or tell me what to change.»
   - AUDIT → the verified findings as a numbered list, high ones first, each with the fix that you
     recommend. The last line: «Tell me which findings to fix.»
7. **The answer of the owner:**
   - DESIGN → the talk of the stage (`stage.md` step 3). The stage stays in `talk`; no commit.
   - AUDIT of a stage → fix the chosen findings in the stage. They go into its commit
     (`stage.md` steps 6–8).
   - AUDIT of the whole product → fix the chosen findings, run the gate, and check each fix in the
     browser. Commit: `ux: <short summary>`; the body lists the fixed, deferred and dropped
     findings.
   - Not fixed: high/med → `## Later` in `docs/PLAN.md`; low → dropped, listed in the end block.
     A finding that needs a new screen or a new flow is a new idea: it goes to `## Later`.
8. **Self-check (4)**: (1) the designer ran — its output is in hand; (2) each item is verified:
   shown, or dropped with a reason; (3) the post-check shows no change of the designer, or each
   change is undone; (4) DESIGN: the stage is still in `talk`; AUDIT: each finding is fixed,
   deferred or dropped, and after a `ux:` commit `git status` is clean. Fix ≤ 2 cycles; report
   anything unresolved.
9. **End block** (`handoff.md`).
