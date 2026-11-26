---
tidy_every: 4        # slices between tidy passes
review_with: codex   # reviewer: codex | claude | both
roles: auto          # auto (by risk) | off | full
---
# Plan

> Vertical slices. `[ ]` open · `[~]` in progress · `[x]` done.
> Size: S ≤ 1 h, M ≤ 3 h — bigger means split before you start.
> 🔴 = auth / money / user-data loss / security → test-first.
> Roles (auto): S → dev + gate · M → + QA tests first + review · 🔴 → + architect options, QA run, your acceptance.

## v1

- [ ] **S01** <user-visible outcome> · S
  - Done when: <a check a person can see by running the app>
  - Covers: O1
- [ ] **S02** <…> · M · 🔴
  - Done when: <…>
  - Covers: O1, O2
- [ ] **S03** <…> · S · after S01
  - Done when: <…>
  - Covers: O3

## Chores

<!-- Technical tasks that are not user-visible. Only when needed. Ids C01… -->

## Later

<!-- Out of v1: ideas that came up while building. One line each. -->
