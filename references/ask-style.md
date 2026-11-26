# Ask-style — few questions, each one explanatory

Condensed from the SDD ask-style. The rule for solo: **ask less, but never dryly.**

## When to ask

- Ask only what you cannot infer from the idea, `docs/SPEC.md`, `CLAUDE.md`, or the code.
- Anything with a sane default → decide it, write it down as an **assumption**, and let the user
  veto assumptions in one batch (a multi-select question) at the end of the stage.
- Batch independent questions into one `AskUserQuestion` call (up to 4). Never ask one per call
  when they do not depend on each other.
- Open-ended input (the raw idea, «describe the user») → ask in plain chat text, not with
  `AskUserQuestion`.

## Shape

- **Question** (2–3 sentences): what we decide, with a concrete example → why it matters
  (reversibility, what it costs later) → «read the options».
- **Options** (2–4):
  - `label` — the next action in 1–5 words, in STE English («Use SQLite», «Split the slice»).
    The recommended option goes first with «(Recommended)».
  - `description` — 2–4 sentences: what concretely happens (files, commands); what you gain and
    lose; the hidden catch («fine until you need several servers — then a migration to Postgres»).
- **Gloss every term** on first use, in parentheses: «walking skeleton (the thinnest version of
  the app that runs end-to-end, with fake data)».

## Language

ASD-STE100 English for the question, the labels and the descriptions (`ste.md`), whatever language
the user writes in. Identifiers, commands and product names stay as they are.

## Forbidden

- Dry labels without consequences: «Yes / No», «Approve», «Option A».
- Questions the repo or the spec already answers.
- More than 3 question rounds in one stage — leftovers become assumptions or open questions.
