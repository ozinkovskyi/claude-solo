# Stage: spec — the one-page spec

Output: `docs/SPEC.md` from `../templates/SPEC.md`. Budget: ≤3 question rounds, ≤80 non-blank
lines in the file, about 20–30 minutes of the user's time.

## Gate

- `docs/SPEC.md` exists → one `AskUserQuestion`: «Revise it (Recommended)» — walk only the parts
  the user wants to change / «Start over» — overwrite (git keeps the old one) / «Cancel».
- Not a git repo → run `git init` and say so.

## Protocol

1. **Raw idea.** Take it from the arguments, or ask one plain chat question: «Describe the idea
   in 1–3 sentences: what it is and for whom». Keep the answer verbatim for the `Idea` section.
2. **Infer first.** Fill everything you can with defaults. Make a list of what you cannot infer.
3. **Interview** — 1–3 `AskUserQuestion` rounds per `ask-style.md`, only the most impactful
   un-inferable decisions. Typical candidates (skip any that the idea already answers):
   - the first user and the pain (often «me» — then say so);
   - the core loop: the 3–7 steps the user does every time — what v1 must do end-to-end;
   - the surface: web / mobile / CLI / API / bot / desktop;
   - data: does anything persist? one user or many? auth in v1?
   - where it runs: local only, or deployed (where);
   - the stack: recommend the stack the user already knows best; else a mainstream «boring» one;
   - **the hard cut**: propose 3–5 tempting features and ask (multi-select) which to cut from v1.
   Do not ask about performance or scale unless the idea depends on them.
4. **Draft `docs/SPEC.md`.** `Outcomes` are O1…On (3–7), each observable by using the product
   («I add an expense from my phone in under 10 seconds»), with no technology in them.
   Technology goes to `Stack and constraints`.
5. **Assumptions veto.** Print the Assumptions list. One multi-select `AskUserQuestion`: «Which
   assumptions are wrong?» — options are the 4 most impactful assumptions; the rest are in the
   file; «Other» takes free text. Fix the flagged ones and rewrite the file.
6. **Structural self-check (6)** — re-read the file from disk: (1) the file is at
   `docs/SPEC.md`; (2) every template heading is present; (3) ≤80 non-blank lines; (4) `Out of
   scope` has ≥3 items; (5) 3–7 outcomes with ids `O1…`; (6) every open question has «decide by»
   (a slice id or a date). Fix and re-check ≤2 cycles; report anything unresolved.
7. **Commit** only `docs/SPEC.md`: `spec: <project name>`.
8. **Handoff** per `handoff.md` → forward, `/solo skeleton`.

## Anti-patterns

- A wish list. If v1 needs more than ~12 slices, push the user to cut more.
- Technology in outcomes («uses Postgres» is a stack line, not an outcome).
- A fourth question round. Leftover unknowns become assumptions or open questions.
