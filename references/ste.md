# Writing — ASD-STE100

Every file that this skill writes uses ASD-STE100 Simplified Technical English. This includes
the project docs, the commit messages, code comments, the briefs to the role agents and their
outputs, and the review findings.

The chat with the owner is in the owner's language (or the language that the user's settings
set). Keep the chat short and plain too. The structured prompts in the chat, in
`docs/IDEA.md` and in `docs/PLAN.md` are in STE English (`structured-prompt.md`).

## Rules

1. **English.** Keep identifiers, commands, file paths and product names exact, in code format.
2. **Short sentences.** One topic in each sentence. A procedure sentence has 20 words or fewer;
   a descriptive sentence has 25 words or fewer. A paragraph has one topic and 6 sentences or fewer.
3. **Instructions.** Use the imperative, one instruction in each sentence. Use the active voice and
   the simple tenses (present, past, future).
4. **Simple, approved words.** «use», «start», «stop», «make sure», «find», «show», «tell», «do» —
   not «utilize», «initiate», «ensure», «leverage», «facilitate».
5. **One word for one meaning**, every time. Do not use synonyms for variety: a «stage» is always
   a stage, never a «task» or a «step».
6. **No phrasal verbs, idioms, slang or contractions.** «set up» → «prepare» / «install»;
   «find out» → «find»; «go back» → «return»; «don't» → «do not».
7. **No «-ing» forms as verbs.** «Run the test before starting» → «Run the test before you start».
8. **Articles and nouns.** Use «the» and «a». Do not put more than three nouns in a row.
9. **Lists.** Use a vertical list for steps and for more than two items.
10. **Warnings first.** A warning or a caution comes before the text that it applies to.

## Examples

| Not STE | STE |
|---|---|
| We need to set up the DB before kicking off S02. | Prepare the database before you start S02. |
| Ensure the user is able to edit an expense. | The user can edit an expense. |
| Utilizing SQLite for the time being. | Use SQLite for v1. Change it if the data grows past 1 GB. |
| Refactored the totals logic and added a bunch of tests. | Move the total calculation into `src/total.ts`. Add 6 tests. |
| Should we go with option A? | Use SQLite or Postgres? SQLite is one file and needs no server. |

## Where it applies

| Output | Language and note |
|---|---|
| `docs/IDEA.md`, `docs/PLAN.md`, `CLAUDE.md` | STE English, also the structured prompts; a verbatim quote from solo ≤ 0.11 stays as it is; headings, ids and statuses keep their fixed form |
| Commit subjects and bodies | STE English; the prefixes (`stage(S05):`, `qa:`, `fix:`, `ux:`) stay exact |
| Code comments | STE English; the project's own style rules come first, if it has them |
| Briefs to the role agents and their outputs; review findings | STE English; the agents and the review brief carry the same rules |
| The structured prompt, in the chat and in the files | STE English |
| The chat: the card, the proposal, the review remarks, the end block | the owner's language; paths, commands and ids stay exact |
