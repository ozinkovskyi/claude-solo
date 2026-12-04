# Command: stage — the talk and the review, then the loop

One stage in each run of the loop: select → talk → the review of the card → «go» → build (a fresh
agent) → QA and fix (a fresh agent) → the talk of the next stage. The owner designs and decides
at «go»; Claude builds what the owner accepted. This file is the talk. `loop.md` runs the rest.

## Gate

- No `docs/PLAN.md` → one line: «Tell the plan first (`/solo plan`).» Stop.
- The working tree has changes that are not from this stage → show `git status --short` and ask in
  one plain line whether to include them in this stage or to commit them first as WIP. Never
  discard the owner's changes.
- `.git/solo-qa/` exists → run `../scripts/qa-lock.sh prune` (it removes only stale locks).

## Protocol

1. **Select.** An argument `Sxx` → that stage. Otherwise a stage in `talk` or `building` (see
   *Resume*). Otherwise the first `todo` stage. Nothing open → «The plan is done» and ask for the
   next stages in one plain line (→ `plan`, append mode).
2. **Talk.** Set the status to `talk` (no commit). Then, by the `Talk` column:
   - **`ask the owner`**, no details on disk yet → ask for the details in one plain line, for
     example «Tell me how you see the core engine.» Stop. When the owner answers: write the
     answer as a structured prompt (`structured-prompt.md`), record it under `### Sxx` → `Details`,
     then show the card and its review.
   - **`Claude proposes`** → one recommendation as a table: each line has the choice and the
     reason (`talk.md`). One line on what stays open for a later stage. Then its review. Stop.
     When the owner accepts: record it in `## Decisions`. A stage that is only a decision (for
     example the stack) is now `done` — see step 3. A stage that also builds code → show the card
     and its review next, and wait for «go».
   - **`—`** → the card and its review. Stop.

   **The card** — in the owner's language:
   - «What I will do»: 4–10 concrete bullets — the files and folders, the commands, the tests.
     Small details with a sane default are decided here; the owner can change them.
   - «Done when»: 1–3 checks a person can see when they run it.
   - A stage that changes what a user sees or does → one line: «A UX/UI designer is available:
     `/solo designer`.» Never run the designer without the owner.
   - A stage larger than about 3 hours → say so, and show in the card a split into two stages
     (`Sxxa`, `Sxxb`). The owner decides; on «go», change the table and build the first part.
   - **No gate yet.** A project from solo ≤ 0.5, or one where the owner removed the gate, has no
     `scripts/gate.sh`: add «install the gate (`gate.md`)» to the card once; the owner can remove it.
   - **The first code stage** (the repo has no app code yet). Its card includes, unless the owner
     removes them: the project structure (the official generator, non-interactive, when one
     exists), the folder architecture by feature (`names-and-folders.md`), a formatter and a
     linter, a test runner, one smoke test of the thinnest path, `.gitignore` (`.env` ignored),
     `CLAUDE.md` from `../templates/CLAUDE.md`, and the gate from `gate.md`. No feature work in
     it: the first feature is the next stage.

   **The review of the card** — in the same reply, after the card or the proposal: `review.md`
   steps 1–4. Codex (else `solo-reviewer`) reads the card. Claude verifies each finding and
   recommends «now» or «later» for it. Then the last line: «Say "go" — I take my recommendation.
   Or tell me what to change.»

   Do not wait when the owner already said «go» for this stage, or said «build the next stages
   without a talk». Then take your own recommendation for each finding.
3. **Go.** The owner says «go» / «делай» / «ок» → do these steps, then run the loop from phase 2
   (`loop.md`):
   1. The findings «now» go into the card. Each finding «later» gets one line in `## Later`:
      `(review of Sxx) <the finding> — <the change that you recommend>`.
   2. Write the accepted card into the stage section `### Sxx — <title>`, in STE English:
      `Plan` (the bullets of «What I will do», with the findings «now»), `Done when`, and `Review`
      (one line: the reviewer and the numbers, for example «Codex: 6 findings — 3 in the card, 2 in
      Later, 1 dropped»). Add a `Roles` line when the owner asked for a role for this stage
      («QA on this stage», «check it like a user», «check the UX»). Keep the `Details` of the
      owner. The build agent reads only the disk: the section must hold the full card.
   3. Set the status to `building`. Make no commit: the stage commit holds these changes.

   **A decision-only stage** has no build and no QA: record the decision in `## Decisions`, set
   the status to `done`, commit only the docs (`stage(Sxx): <title>`, trailer `Solo-Stage: Sxx`),
   and start step 2 for the next stage. When the next stage starts at once, its commit can hold
   the docs instead.

   Any other answer → apply it (a long answer: through its structured prompt), show only the
   changed lines of the card or of the recommendations, and wait again. «take 2 now» or «defer 1»
   changes the recommendation of a finding. The review runs again only on `/solo review`.
4. **Build** → phase 2 of `loop.md`: the agent `solo-developer` runs `build.md` in a fresh
   context and makes the stage commit.
5. **QA and fix** → phase 3 of `loop.md`: the reviewer reads the commits of the stage, and a fresh
   `solo-developer` fixes the true findings and makes the `qa:` commit.
6. **The next stage** → phase 4 of `loop.md`: the end block, then step 2 for the next `todo`
   stage.

## Resume

- A stage in `talk` → show the card and the findings with your recommendations again, briefly, and
  wait. This conversation has no review of the card (for example, after `/clear`) → run it first.
- A stage in `building` → the loop continues at phase 2. A new agent reads `git status` and the
  diff, and continues from them.
- The newest `stage(` commit changed code and has no `qa:` or `tidy:` commit after it → the loop
  continues at phase 3.
