# Stage: plan — vertical slices

A vertical slice is one user-visible piece of the product that cuts through all layers (UI, logic,
data) and can be shown working on its own. Not «set up the database» (horizontal) but «I add an
expense and see it in the list».

Output: `docs/PLAN.md` from `../templates/PLAN.md`, one commit.

## Gate

- `docs/SPEC.md` missing → «run `/solo spec`».
- No `skeleton:` commit → «run `/solo skeleton`» (the user may override).
- `docs/PLAN.md` exists → **re-plan mode**: keep `[x]` slices exactly as they are; revise open
  slices, pull items from `Later`, or start a new version section (`## v2`) with ids continuing
  from the last one.

## Protocol

1. **Read** `docs/SPEC.md` (Core loop, v1 scope, Outcomes, Out of scope), `docs/DECISIONS.md`,
   `CLAUDE.md`, and the skeleton's folder structure (briefly).
2. **Draft the slices.**
   - **Order:** the first slices close the core loop end-to-end, ugly but working — the riskiest
     assumption first. Then breadth: the rest of the v1 scope. If the SPEC says «deployed», a
     deploy slice comes within the first 3.
   - **Each slice:** id `S01…`; a title phrased as a user-visible outcome; size `S` (≤1 h) or `M`
     (≤3 h) — anything larger is split now; `Done when` — 1–3 checks a person can see by running
     the app; `Covers` — the O-ids; `🔴` when it touches auth, money, user-data loss or security
     (→ test-first in the slice); `after Sxx` only when it depends on something other than the
     previous slice.
   - A typical v1 is 5–12 slices. More than ~15 → the v1 scope is too big; propose cuts into
     `Later`.
   - `## Chores` — technical tasks that are not user-visible, only when needed (ids `C01…`).
     `## Later` — everything out of v1 that came up.
3. **Coverage.** Every O-id from the SPEC is covered by ≥1 slice. A gap → add a slice, or ask the
   user to drop the outcome from the SPEC.
4. **Confirm.** Print the plan compactly (id · title · size · flags) and ask one
   `AskUserQuestion`: «Accept (Recommended)» / «Change the order» / «Cut scope» / «Split or merge
   slices». Apply; at most 2 rounds.
5. **Frontmatter:** `tidy_every: 4`; `review_with: codex` when `command -v codex` succeeds,
   else `review_with: claude` (say so in the handoff); `roles: auto`. In re-plan mode keep the
   existing values and add a missing key with its default.
   The sizes and `🔴` marks decide which roles run in each slice (`roles.md`) — mark `🔴`
   honestly; it buys the architect, QA and an acceptance step.
6. **Structural self-check (6)**: (1) every slice has an id, a title, a size in {S, M} and
   `Done when`; (2) the ids are unique; (3) every O-id is covered; (4) the frontmatter has
   `tidy_every`, `review_with` and `roles`; (5) ≤15 open slices in the current version; (6) the file is
   at `docs/PLAN.md`.
   Fix and re-check ≤2 cycles; report anything unresolved.
7. **Commit**: `plan: v1 slices` (re-plan: `plan: re-plan <version>`).
8. **Handoff** → forward, `/solo slice` (name S01 and its title).
