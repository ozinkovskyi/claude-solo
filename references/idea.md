# Command: idea — record the owner's idea

Output: `docs/IDEA.md` from `../templates/IDEA.md`. No questions. About one minute of the owner's
time.

## Gate

- Not a git repo → run `git init` and say so.
- `docs/IDEA.md` exists → the new text is an addition: append it to the quote and the bullets.
  Do not delete the old text unless the owner says so.
- No idea text in the arguments → ask in one plain line: «Tell the idea in your own words.» Stop.

## Protocol

1. **Record the words.** Put the owner's text in the quote block, verbatim, in the owner's
   language. Remove only filler words and clear dictation errors.
2. **Bullets.** Under the quote, write 3–7 short STE bullets: only what the owner said — what the
   product is, for whom, what it does now, what it does not do now. Add nothing: no outcomes, no
   assumptions, no stack.
3. **Confirm** in the chat, in the owner's language, in 1–3 lines: «I understood the idea as: …».
4. **Self-check (3)** — re-read the file: (1) the file is at `docs/IDEA.md`; (2) the quote holds
   the owner's words; (3) every bullet comes from the owner's words. Fix ≤ 2 cycles.
5. **No commit.** The idea goes into the first commit of the project (usually the first stage).
6. **End block** (`handoff.md`). Next: «Tell the plan: the stages in order.»
