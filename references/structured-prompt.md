# Structured prompt — the owner's text, made clear

The owner dictates by voice or types. The raw text has repetitions, false starts, filler words and
recognition errors. Solo first writes the text again as a structured prompt. The files get the
structured prompt, not the raw text. It is on by default and needs no setup.

## When

- The owner tells the idea, the plan, the details of a stage, a change to a card or a proposal, or
  a bug → write a structured prompt before any other work.
- A text that a file records always gets one, also when the text is short.
- A command without text, a short reply («go», «ок», «take 1 and 3») or a short focus → write none.
- This reply already has a structured prompt of the same text (for example, from a hook of the
  user) → use it. Do not write a second one.
- The owner says «record it as I said it» → record that text verbatim in the quote block.

## Steps

1. **Read the raw text.** Where the owner corrected a statement, keep the last version. Fix the
   clear recognition errors in names, files and terms. Use the conversation, the docs and the code
   as context.
2. **Write the structured prompt** as the first thing in the reply, below the heading
   `Structured prompt`. Write it in ASD-STE100 English (`ste.md`), whatever language the owner
   uses. Omit an empty section:

   | Section | What it holds |
   |---|---|
   | **Goal** | one sentence: what the owner wants at the end |
   | **Context** | only what the owner said, or what the conversation clearly shows |
   | **Tasks** | numbered, concrete; in a plan, one task for each stage, in the owner's order |
   | **Constraints** | what Claude must not do or change |
   | **Done when** | how to see that the work is complete, only when the owner said it |
   | **Unclear** | only a point that has two or more correct readings |

3. **Continue the command** from the structured prompt in the same reply. Do not wait for an
   acceptance. An `Unclear` point that blocks the command → ask in one plain line (`talk.md`)
   before you write the file. A different `Unclear` point stays in the structured prompt: the talk
   of its stage handles it.
4. **Record** the same structured prompt that the chat shows, word for word. When the owner
   corrects it, change the file too.

## Rules

- Do not add a requirement that the owner did not say. Do not drop one that the owner said.
- Keep the owner's talk words for each stage: «ask me», «you can propose».
- Keep a text that the users of the product see, a name, or a word without an exact translation in
  «…», in the owner's language.
- The raw text goes into no file and no commit message.
- A verbatim quote in a file from solo ≤ 0.11 stays as it is, unless the owner says otherwise.

## The form in a file

A quote block. In `docs/PLAN.md`, the first line has the ids of its stages. The next structured
prompt goes into a new quote block after the last one.

```md
> **S04–S05**
>
> - **Goal** — The owner sees the total of each month.
> - **Tasks**
>   1. Add the monthly total to the list of the expenses. The owner gives the rules when the stage
>      starts («ask me»).
>   2. Add a chart of the totals. Claude can propose the library.
> - **Constraints** — Do not change the form of an expense.
```
