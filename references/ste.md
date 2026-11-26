# Writing — ASD-STE100

Every text that this skill writes uses ASD-STE100 Simplified Technical English. This includes
the project docs, the commit messages, code comments, the status line, the questions and their
options, the self-check line, the handoff, the briefs to the role agents and their outputs.

The user can write in any language. The skill always writes in STE English.

## Rules

1. **English.** Keep identifiers, commands, file paths and product names exact, in code format.
2. **Short sentences.** One topic in each sentence. A procedure sentence has 20 words or fewer;
   a descriptive sentence has 25 words or fewer. A paragraph has one topic and 6 sentences or fewer.
3. **Instructions.** Use the imperative, one instruction in each sentence. Use the active voice and
   the simple tenses (present, past, future).
4. **Simple, approved words.** «use», «start», «stop», «make sure», «find», «show», «tell», «do» —
   not «utilize», «initiate», «ensure», «leverage», «facilitate».
5. **One word for one meaning**, every time. Do not use synonyms for variety: a «slice» is always
   a slice, never a «task» or a «story».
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

| Output | Note |
|---|---|
| `docs/SPEC.md`, `docs/PLAN.md`, `docs/DECISIONS.md`, `CLAUDE.md` | headings, ids and frontmatter keep their fixed English form |
| Commit subjects and bodies | the prefixes (`slice(S05):`, `tidy:`…) stay exact |
| Code comments | the project's own style rules come first, if it has them |
| `AskUserQuestion` — the question, the labels, the descriptions | labels name the action: «Use SQLite», «Split the slice» |
| The status line, the self-check line, the handoff | — |
| Briefs to the role agents and their outputs; review findings | the agents and the review brief carry the same rules |
