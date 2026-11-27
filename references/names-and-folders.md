# Names and folders — code that reads as a map

A person, an AI agent and a code map tool learn the product from the names and the folders of the
code. A good name and a good folder tell what the code does, without a comment and without the
code around it. The developer, the architect, QA and the reviewer use these rules.

## Names

| Rule | Do | Not |
|---|---|---|
| A name tells what the thing is or does in the product. | `unpaidInvoices`, `sendInvoiceEmail` | `list2`, `doStuff`, `processData` |
| A function or a method starts with a verb. The object comes after the verb. | `findEntryFile`, `startServer` | `entry`, `server` |
| A boolean is a question with `is`, `has`, `can` or `should`. | `isInRepo`, `hasDescription` | `inRepo`, `flag` |
| A class, a type or a module is a noun. | `InvoiceRepository`, `CodeMap` | `ManageInvoices`, `Data` |
| An event handler starts with `on` and names the event. | `onFeatureSelect` | `handleClick2` |
| Name the domain, not the mechanism. | `activeUsers` | `filteredArray` |
| Use full words. Only the common short forms are permitted: `id`, `url`, `http`, `db`, `api`, `io`. | `configuration`, `message` | `cfg`, `msg`, `usr` |
| Use one word for one meaning in all of the code. One role has the same suffix in each feature. | `userRoutes`, `invoiceRoutes` | `userRoutes`, `invoiceRouter`, `paymentEndpoints` |
| The length of a name follows its scope. A local name in 3 lines can be short. An exported name is complete. | `i` in a short loop | `x` as an export |
| A file name tells its main export, in the case style of the language. | `find-entry-file.ts` → `findEntryFile` | `helpers.ts`, `stuff.py` |
| A test name tells the behaviour that the test checks. | `refuses a host that is not local` | `test1`, `works` |

- Do not use a generic name alone: `utils`, `helpers`, `common`, `misc`, `manager`, `data`,
  `info`, `item`, `handle`, `process`, `do`. Add the domain word (`dateFormat`, not `utils`), or
  find the one responsibility of the code and name it.
- A name that does not tell the truth is a bug. When the meaning of the code changes, change the
  name in the same commit.

## Folders

The first code stage chooses the folder architecture. `CLAUDE.md` → `Structure` records it, and
`## Decisions` in `docs/PLAN.md` has one line for it. The next stages keep it.

1. **Folders by feature, not by layer.** Each feature of the product has one folder:
   `src/features/invoices/`, `src/features/users/`. Do not make the top folders `controllers/`,
   `services/` and `models/`. The folder tree then shows the product.
2. **The roles in a feature.** A feature folder has only the roles that it needs. Each role has
   the same suffix in each feature: `invoices.routes.ts`, `invoices.service.ts`,
   `invoices.repository.ts`.
3. **One entrance for each feature.** Another feature uses only the public file of a feature
   (`index.ts`, `__init__.py`). It does not import a file inside the feature.
4. **Shared code.** `src/shared/` holds only the code that two or more features use. Shared code
   does not import a feature. Code that only one feature uses stays in that feature.
5. **External services.** An adapter for each external service (`src/adapters/stripe/`)
   implements an interface that the feature owns (`solid.md`, D).
6. **A thin entry point.** The entry point (`src/main.ts`, `bin/`) reads the configuration,
   connects the adapters and starts the app. It calls each feature through one function. These
   functions have names of the same form: `startInvoices` and `startUsers`, or `serveCommand` and
   `nameCommand`. The tree of the calls from the entry point then shows the features.
7. **Size.** When a feature folder has more than about 10 files, divide it into sub-features
   (`invoices/refunds/`). Do not make a folder for one file. Keep the code of a feature 3 folders
   deep or less below `src/features/`.
8. **The framework first.** When the framework has a folder convention (the Next.js `app/`, the
   apps of Django, Rails), use it. Put the features into it, and do not change the convention.

## Patterns — only where they are necessary

Use a pattern when a second case exists or a test needs it (`solid.md`, rule 2). Put the name of
the pattern into the file name: then the map shows it.

| Pattern | Use it for | File name |
|---|---|---|
| Adapter | an external service, the file system, the clock | `stripe-adapter.ts`, `clock.ts` |
| Repository | the data that a feature reads and writes | `invoices.repository.ts` |
| Registry (strategy) | a set of variants with one contract: payment methods, languages | `payment-methods.ts` |
| Composition root | the entry point that connects the parts | `main.ts` |

Do not add a factory, a builder, a visitor or an event bus for one case.

## Rules

1. Apply these rules to the code that the stage writes or changes. Each new name and each new file
   follows them.
2. Do not rename or move other code in the stage. A bad name or a wrong folder in other code goes
   to `## Later` in `docs/PLAN.md`. A move of folders is a stage of its own: the owner decides.
3. A review finding about a name or a folder names the cost: the reader who cannot find the code,
   or the map that does not show the feature. A finding without a cost is a style nit — drop it.
