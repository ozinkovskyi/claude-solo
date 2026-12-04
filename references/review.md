# Command: review — another model checks the card of Claude before «go»

It runs in the talk of each stage, in the same reply as the card (`stage.md` step 2): phase 1 of
the loop (`loop.md`). The owner can run it again: `/solo review [focus]`, «review the plan with
Codex», for example after a change of the card. Another model reads the plan that Claude showed:
the card («What I will do», «Done when»), a proposal, or a split. It checks the plan against the
owner's request, the decisions and the code as it is now. The review changes no file. Claude
recommends «now» or «later» for each finding; the owner decides at «go».

This command reviews a plan. The code review is different: phase 3 of the loop and `/solo qa`
read the commits, and «review this stage» reads the uncommitted changes (`roles.md`).

## Gate

- No `docs/PLAN.md` → one line: «Tell the plan first (`/solo plan`).» Stop.
- A stage in `building` → the owner accepted its plan, and the code exists. Run the code review of
  the stage instead: `roles.md` → «Review», range `--uncommitted`. Stop after it.
- No stage in `talk` → one line: «No plan waits for "go".» Stop.
- The stage in `talk` has the mode `ask the owner` and no `Details` → one line: «Tell the details
  first.» Stop.
- This conversation has no card or proposal of the stage (for example, after `/clear`) → prepare
  it by `stage.md` step 2 and show it. Then continue.

## Protocol

1. **The plan.** Take the last card, proposal or split of the stage, with the changes that the
   owner asked for in the talk. Copy it as you showed it. Add no text, and remove no text. Write it
   into a temporary file outside the repo: the first line is `Stage: Sxx — <title>`, then the plan.
   Use `mktemp -t solo-plan`, or the scratchpad folder of the session. A file in the repo changes
   `git status`.
2. **Review.** The reviewer is Codex when `command -v codex` succeeds, else `solo-reviewer`. The
   owner can name the reviewer in words. The text after `review` is the focus.
   - Codex → `../scripts/codex-review.sh --plan <file> [--focus "<text>"]` from the repo root,
     Bash timeout 600000. Exit 3 or 4 → say so in one line, and use `solo-reviewer`.
   - `solo-reviewer` → its prompt is the output of
     `../scripts/codex-review.sh --print-brief --plan <file> [--focus "<text>"]`. Dispatch it as
     `roles.md` → «Dispatch» tells.
   - Give the reviewer only the brief. Never add your own opinion of the plan: the value is an
     independent read.
3. **Verify** each finding yourself. Open the file, the line of code, the decision or the owner's
   request that it names. Drop the false findings and name them: the other model can be wrong too.
4. **Recommend and show.** For each verified finding, recommend one of two:
   - **now** — the card does not work, or does not give the owner's request, without the change:
     a wrong assumption about the code, a gap, a «Done when» that a real run cannot check, a
     conflict with `## Decisions` or `CLAUDE.md`, or a risk of a bug, a data loss or a security
     problem in the code of this stage. A simpler way to the same «Done when» is «now» too. The
     change must fit into this stage.
   - **later** — the finding is true, but it adds scope that the owner did not ask for, it belongs
     to another stage, or it is large. It goes to `## Later` on «go».
   Show a numbered table, high ones first: the finding, «now» or «later», the change to the card,
   and the reason, each in a few words. Then one line with the dropped findings and the reason.
   `NO FINDINGS`, or no finding is true → say so in one line; the card stays.
5. **No record.** No commit and no change of the status: the stage stays in `talk`. On «go»,
   `stage.md` step 3 writes the findings «now» into the card, the findings «later» into
   `## Later`, and a `Review` line into the stage section.
6. **Self-check (4)**: (1) the review ran — its output is in hand, and the reviewer is named;
   (2) each finding is verified: shown with a recommendation, or dropped with a reason;
   (3) `git status` is the same as before the review; (4) the stage is still in `talk`. Fix ≤ 2
   cycles; report anything unresolved.
7. **The end.** In the talk of a stage, the card and the review are one reply: no end block. The
   last line: «Say "go" — I take my recommendation. Or tell me what to change.» After `/solo
   review`, print the end block (`handoff.md`), then the same last line.

The owner's answer goes to the talk of the stage (`stage.md` step 3). «go» → take each
recommendation, and run the loop. «take 2 now», «defer 1», «drop 3» → change the recommendation,
show only the changed lines, and wait for «go». A change of the card → apply it and wait; the
review runs again only on `/solo review`.
