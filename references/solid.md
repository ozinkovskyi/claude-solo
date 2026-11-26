# Design — SOLID, at solo scale

The developer, the architect, QA and the reviewer use the SOLID principles. Use them so that the
code is easy to change and easy to test. They are not a reason to add layers.

| Principle | Rule | Do | Too far |
|---|---|---|---|
| **S** — Single responsibility | A module, a class or a function has one reason to change. | Keep the HTTP handler, the business rule and the database access in different functions or files. | One file for each line of logic. |
| **O** — Open/closed | Add a new behaviour with new code, not with changes to stable code. | A new payment method is a new entry in a map, not a new `if` in five places. | A plug-in system for one case. |
| **L** — Liskov substitution | A subtype can replace its base type with no surprise. | Each implementation of an interface keeps the same contract: the same inputs, outputs and errors. | — |
| **I** — Interface segregation | A client depends only on the methods that it uses. | Give a function the small interface that it needs (`saveExpense`), not the full repository. | One interface for each method by default. |
| **D** — Dependency inversion | Business logic depends on abstractions. The details connect at the edge. | Put an external service behind a small interface and pass it in. A test then uses a fake. | A DI container. Interfaces for code with one implementation and no test need. |

## Rules

1. Apply SOLID to the code that the stage writes or changes. Do not refactor other code in the
   stage. A design problem in other code goes to `## Later` in `docs/PLAN.md`.
2. Add an abstraction when a second case exists or a test needs a fake. Do not add one for a
   future that the plan does not have.
3. Always put these behind a small interface, so that tests are deterministic: external services
   (payments, email, LLM APIs), the clock, random values, and the file system when logic depends
   on it.
4. When SOLID and «simple» disagree for v1, choose simple. Write a `## Decisions` line in `docs/PLAN.md` with
   a «revisit if» trigger.
5. A review finding about SOLID names the concrete cost: the change or the test that is difficult
   now. A finding without a cost is a style nit — drop it.
