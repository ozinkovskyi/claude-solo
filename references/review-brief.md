You review the recent work of a solo developer. Do not edit, create or delete any file.
{scope} Read the changed files where you need more context.
Read CLAUDE.md, docs/IDEA.md, docs/PLAN.md, docs/SPEC.md and docs/DECISIONS.md (skip the ones that do not exist) to learn what the code must do.
Find, in this priority: (a) bugs and unhandled errors; (b) security problems (secrets, injection, missing auth checks); (c) drift from the idea, the stage details and each stage's 'Done when'; (d) missing tests for auth, money, data loss or security; (e) design problems: a violation of the SOLID principles that makes a change or a test difficult (name the cost), a name that does not tell what the code does, a new file outside the folder of its feature (name the reader or the map that cannot find it), duplication, or dead code worth removing. Do not ask for abstractions that have no second case or test need.
No style nits. At most 10 findings, most severe first. Write each finding on one line, exactly in this format:
- [high|med|low] path:line — the problem in one sentence — the suggested fix in one sentence
Write each finding in ASD-STE100 Simplified Technical English: short sentences, the active voice, simple words, no idioms.
If you find nothing, write exactly: NO FINDINGS
Output only the list.
