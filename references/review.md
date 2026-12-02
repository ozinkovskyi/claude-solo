# Command: review — another model checks the plan of Claude before «go»

Runs only when the owner asks (`/solo review [focus]`, «review the plan with Codex»). Another
model reads the plan that Claude showed in the talk of a stage: the card («What I will do»,
«Done when»), a proposal, or a split. It checks the plan against the owner's request, the decisions
and the code as it is now. The review changes no file. The owner decides what goes into the card.

This command reviews a plan. The code review is different: «review this stage» after the build
(`roles.md`), and `/solo qa` for the commits.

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
4. **Show** the verified findings as a numbered list, high ones first. Each has the change to the
   card that you recommend, in one line. `NO FINDINGS`, or no finding is true → say so in one line;
   the card stays.
5. **No record.** No commit and no change of the status: the stage stays in `talk`. When the stage
   is built, its `Result` line tells the review in a few words, for example «A Codex review of the
   card gave 6 findings; the owner took 2».
6. **Self-check (4)**: (1) the review ran — its output is in hand, and the reviewer is named;
   (2) each finding is verified: shown, or dropped with a reason; (3) `git status` is the same as
   before the review; (4) the stage is still in `talk`. Fix ≤ 2 cycles; report anything unresolved.
7. **End block** (`handoff.md`). Then the last line: «Tell me which findings to take into the card,
   or say "go" for the card as it is.»

The owner's answer goes to the talk of the stage (`stage.md` step 3). «take 1 and 3», «all» →
change the card, show only the changed lines, and wait for «go». «go» → build the card with the
findings that the owner took. A new idea that is not for this stage goes to `## Later` only when
the owner says so.
