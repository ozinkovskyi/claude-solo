# Command: idea — record the owner's idea

Output: `docs/IDEA.md` from `../templates/IDEA.md`. No questions. About one minute of the owner's
time.

## Gate

- Not a git repo → run `git init` and say so.
- `docs/IDEA.md` exists → the new text is an addition: append its structured prompt as a new quote
  block. Do not delete the old text unless the owner says so.
- No idea text in the arguments → ask in one plain line: «Tell the idea in your own words.» Stop.

## Protocol

1. **Structured prompt.** Write the owner's text as a structured prompt (`structured-prompt.md`):
   what the product is, for whom, what it does now, what it does not do now. Only what the owner
   said: no outcomes, no assumptions, no stack.
2. **Record it** in the quote block of the file. The raw text does not go into the file.
3. **Confirm** in the chat, in the owner's language, in 1–3 lines: «I understood the idea as: …».
4. **Self-check (3)** — re-read the file: (1) the file is at `docs/IDEA.md`; (2) the quote block
   holds the structured prompt that the chat shows; (3) each line of it comes from the owner's text,
   and nothing that the owner said is missing. Fix ≤ 2 cycles.
5. **No commit.** The idea goes into the first commit of the project (usually the first stage).
6. **End block** (`handoff.md`). Next: «Tell the plan: the stages in order.»
