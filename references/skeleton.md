# Stage: skeleton — the walking skeleton

A walking skeleton is the thinnest version of the app that runs end-to-end through every layer v1
needs (for example: page → API → database → page), with hardcoded data and no real features. It
proves the stack, the tooling and the run (and deploy) path before any feature work. It replaces
SDD's `survey` + `scaffold`.

Output: the skeleton code, `CLAUDE.md` (from `../templates/CLAUDE.md`), `docs/DECISIONS.md`
(from `../templates/DECISIONS.md`), the quality gate (`scripts/gate.sh`, git's pre-commit hook,
the Claude guard hook), one
commit.

## Gate

- `docs/SPEC.md` missing → refuse: «run `/solo spec` first».
- The repo already has app code (more than docs) → it is not greenfield. One `AskUserQuestion`:
  «Only add CLAUDE.md, a smoke test and the gate (Recommended)» — steps 5–8 only / «Build the
  skeleton anyway» / «Cancel».

## Protocol

1. **Read** `docs/SPEC.md`: Stack and constraints, Core loop, the surface, Data.
2. **Fix the stack** — one `AskUserQuestion` round; skip the questions the SPEC already answers.
   When the SPEC leaves the stack open and the user named none, dispatch `solo-architect` first
   (the stack brief in `roles.md`) and use its options as the choices:
   - the stack: the SPEC's stack or the one the user knows, as the recommended option, plus 1–2
     alternatives. Each description names the generator command you will run;
   - storage, if v1 persists data: SQLite is the usual solo v1 default (one file, nothing to run);
     Postgres when it is multi-user and hosted from day one;
   - the deploy target, if the SPEC says «deployed».
   Write each choice to `docs/DECISIONS.md` as `D-001…` with a «revisit if» trigger.
3. **Generate** with the official generator, non-interactive (for example `npm create vite@latest
   <dir> -- --template react-ts`, `uv init`, `cargo new`, `rails new`, `go mod init`). Do not
   hand-write what a generator produces. Keep the versions the generator picks.
4. **The thin path.** One hardcoded flow through every layer that the core loop needs — for
   example, a page that calls an endpoint, which writes and reads one row and shows it. Keep the
   handler, the logic and the storage access in separate functions (`solid.md`: S and D), but
   add no extra layers. Default
   styling only. Auth only if v1 needs it — then a stub.
5. **Tooling.** A formatter + linter (generator defaults or the ecosystem standard), a test
   runner, `.gitignore` (with `.env` ignored; commit `.env.example` if env vars exist). CI: if
   `git remote -v` shows GitHub or GitLab, add one minimal workflow (install → lint → test);
   otherwise skip it and say so in the handoff.
6. **Smoke test → GREEN.** One automated test that exercises the thin path (an API test or a
   short e2e). Run: install → build → test → start the app in the background → hit it (curl or
   the CLI) → stop it. Iterate until all of it is green. A red skeleton is not done.
7. **The quality gate** — checks as code, not as a promise:
   - `scripts/gate.sh` from `../templates/gate.sh`: one `run` line for each check the stack has
     (format check, lint, typecheck, tests, build), with the exact commands that just worked;
     delete the other lines. `chmod +x`. Run it: it must print only ✓ lines and exit 0.
   - `.githooks/pre-commit` from `../templates/pre-commit.sh` and `.githooks/pre-merge-commit`
     from `../templates/pre-merge-commit.sh`, both `chmod +x`. Then
     `git config core.hooksPath .githooks`. If `core.hooksPath` is already set to something else
     (another hook manager), ask the user before you change it.
   - `.claude/hooks/solo-guard.sh` from `../templates/solo-guard.sh`, `chmod +x`.
   - `.claude/settings.json`: the hook from `../templates/claude-settings.json`. The file exists
     → merge the `PreToolUse` entry and keep everything else.
   - Test: `.githooks/pre-commit; echo $?` → `0`. The guard:
     `echo '{"tool_name":"Bash","tool_input":{"command":"git commit --no-verify -m x"}}' |
     .claude/hooks/solo-guard.sh` → a JSON line with `"permissionDecision":"ask"`; with `"ls"`
     as the command → no output.
   - Git's hook works at once. Claude Code reads its own hooks when a session starts: the guard
     is active after a restart (say so in the handoff). `/hooks` shows it.
8. **`CLAUDE.md`.** Fill the template with the exact commands that just worked (dev, all tests,
   one test, lint, build/typecheck, the gate) and the `Tests:` convention (where tests live and
   their file pattern — the QA agent writes there). ≤60 lines. If a `CLAUDE.md` exists, merge —
   keep the user's content.
9. **Structural self-check (6)**: (1) the smoke test ran and is green — the output is in hand,
   not assumed; (2) the app started and answered — evidence in hand; (3) `CLAUDE.md` `## Commands`
   match the commands that ran, and Conventions has `Tests:`; (4) `docs/DECISIONS.md` has the
   stack decision; (5) `scripts/gate.sh` and `.githooks/pre-commit` exit 0, `git config
   core.hooksPath` is `.githooks`, and the guard test answered as expected; (6) `git status`
   shows no secrets staged. Fix and re-check ≤2 cycles; report anything unresolved.
10. **Commit**: `skeleton: walking skeleton (<stack>)`.
11. **Handoff** → forward, `/solo plan`. Review: `CLAUDE.md`, `docs/DECISIONS.md`,
    `scripts/gate.sh`, and the dev command so the user starts it once themselves. Instead of a
    bare `/clear`, «Run next» says: restart Claude Code once (`/exit`, then `claude`) so the
    guard hook loads, then `/solo plan`.

## Anti-patterns

- Feature work in the skeleton. The thin path uses hardcoded data; the first feature is S01.
- Architecture «for later»: extra layers, DI containers, monorepos, microservices. Start with the
  generator's default structure; change it when a slice needs it.
- Handing off red.
