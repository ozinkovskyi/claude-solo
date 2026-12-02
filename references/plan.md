# Command: plan — record the owner's plan and review it

Output: `docs/PLAN.md` from `../templates/PLAN.md`. The owner writes the plan. Claude records it,
reviews it, and starts the talk of the first stage.

## Gate

- No `docs/IDEA.md` (and no `docs/SPEC.md` from solo ≤ 0.5) → one line: «Tell the idea first
  (`/solo idea`).» Stop.
- No plan text in the arguments → ask in one plain line: «Tell the plan: the stages in order.» Stop.
- `docs/PLAN.md` exists → **append mode**: keep every stage and its status. Add the new stages at
  the end with the next ids, or change the stages that the owner names.

## Protocol

1. **Structured prompt.** Write the owner's text as a structured prompt (`structured-prompt.md`).
   Record it in a quote block above the stages table, with the ids of its stages. The raw text does
   not go into the file.
2. **The stages table.** One row for each stage that the owner named, in the owner's order:
   - `Id`: `S01`, `S02`, … (append mode continues the numbers).
   - `Stage`: the owner's title, in short STE English.
   - `Talk` — from the owner's talk words:
     - `ask the owner` — the owner said «ask me», «I will tell you the details» or similar;
     - `Claude proposes` — the owner said «you can propose», «suggest» or similar;
     - `—` — otherwise: Claude shows «What I will do».
   - `Status`: `todo`.
   Do not split, merge, reorder or add stages yourself.
3. **Review** — at most 5 remarks, each in 1–2 sentences: what you see and why it matters. Look for:
   - a gap: the idea needs something that no stage gives;
   - the order: a stage needs the result of a later stage;
   - a stage too large to build and show in one go;
   - a decision in a later stage that changes an earlier stage;
   - a risk the owner can remove early.
   No questions. No rewritten plan. Nothing to say → «No remarks.» Write the remarks in the chat
   (owner's language) and in `## Review` of the file (STE). The owner decides; when the owner
   accepts a remark, change the table.
4. **Self-check (4)** — re-read the file: (1) the file is at `docs/PLAN.md`; (2) the quote block
   holds the structured prompt that the chat shows, and nothing that the owner said is missing;
   (3) every stage has an id, a title, a talk mode and a status; (4) no stage
   is there that the owner did not name. Fix ≤ 2 cycles.
5. **No commit.** The plan goes into the commit of the first stage.
6. **Start the first stage** in the same reply: Read `stage.md` and run its step 2 (the talk) for
   the first `todo` stage. The end block of this command is that talk.
