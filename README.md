<div align="center">

# Solo

**Build a new product alone with Claude Code. You design it; Claude builds it.**

You dictate or type the idea and the plan; Claude records them as structured prompts.
Before each stage, Claude says what it will do and waits for your «go».
No interviews, no option menus — and a git gate keeps a red commit out of your history.

![Claude Code skill](https://img.shields.io/badge/Claude%20Code-skill-d97757)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
![Cognitive ownership](https://img.shields.io/badge/cognitive-ownership-8250df)
![Gate tests](https://img.shields.io/badge/gate%20tests-58%2F58-2ea44f)
![Writing: ASD-STE100](https://img.shields.io/badge/writing-ASD--STE100-1f6feb)

</div>

---

## Why Solo

Heavy spec-driven frameworks interview you, write team documents and make a plan for you before
the first line of code. Plain "vibe coding" goes fast, but you lose the plan, the tests and the
control. Solo keeps you in the architect's seat and keeps the discipline that pays off for one
person:

| Solo keeps | Solo drops |
|---|---|
| Your idea and your plan, on disk, as structured prompts of what you said | Interviews, question rounds, «which assumptions are wrong?» |
| A short talk before each stage: «What I will do» → your «go» | Option menus to pick from |
| One recommendation when you ask for a proposal | A plan that the tool writes for you |
| State on disk, so `/clear` and restarts lose nothing | Long chat sessions that drift |
| Each stage run for real, one commit per stage | Arc42, C4 diagrams, ADR files, OpenAPI, task graphs |
| A quality gate in git that you cannot skip by accident | Promises in a prompt |
| Architect, UX/UI designer, QA and a cross-model review — **when you ask** | The same heavy process for every change |
| Files in [ASD-STE100](https://www.asd-ste100.org/) English; the chat in your language | Long, vague prose |
| Names that tell what the code does, one folder for each feature: the code reads as a map | `utils.ts`, `helpers/`, folders by layer |

## Keep cognitive ownership

AI can write code faster than you can read it. Then the product works, but you do not know why.
**Solo keeps cognitive ownership with you:** you design every part, and you accept every stage
before Claude builds it.

| How Solo keeps you the owner | What it does |
|---|---|
| **Your request first** | You dictate or type; Claude writes it as a structured prompt, shows it and records it. Claude adds nothing and drops nothing. |
| **You write the plan** | You name the stages and their order. Claude reviews the plan in at most 5 short remarks; you decide. |
| **A talk before each stage** | Claude shows the files, the commands and the tests it will write, and «Done when». You say «go» or change it. |
| **Details when the stage starts** | Say «ask me when we reach X» — Claude asks at X, not before. |
| **Proposals only when you ask** | «You can propose the stack» → one table, a reason on each line. No menu. |
| **Decisions on disk** | `docs/PLAN.md` keeps one line for each decision: what and why. |
| **Small commits you can try** | Each stage ends with a real run, one commit and one thing to try yourself. |

## How it works

```text
idea → plan (yours) → review → [talk → go → build] → [talk → go → build] → … → plan done
            review — before «go», when you ask · fix <bug> · qa — any time, when you ask
            designer — UX/UI for your users: before «go», after the build, or on the whole product
```

| Command | What happens | You get |
|---|---|---|
| `/solo idea <text>` | Claude writes your idea as a structured prompt and records it — no questions | `docs/IDEA.md` |
| `/solo plan <stages>` | Claude writes your stages as a structured prompt, records them, reviews them, starts the talk of the first stage | `docs/PLAN.md` |
| `/solo stage` | the talk before the stage; on «go» Claude builds it, runs it, commits | code + one commit |
| `/solo review [focus]` | before «go», when you ask: Codex (another model) checks the card of Claude against your request, the decisions and the code | verified findings; you take the ones you want |
| `/solo designer [design\|audit] [focus]` | when you ask: a UX/UI designer agent gives one design for the stage before «go», or uses the built stage or the whole product in a browser like a new user | a better card, or verified UX findings; you say what to fix |
| `/solo fix <bug>` | reproduce, pin with a test, minimal fix | a fix + its test |
| `/solo qa` | when you ask: a review by Codex (another model) or a Claude agent, then cleanup | fixes + one commit |
| `/solo` | reads the disk and runs the next step | — |

**Structured prompts, by default.** Dictation is loose: repetitions, false starts, recognition errors.
Before any work, Claude writes your text as a structured prompt in English (goal, context, tasks,
constraints, done when) and shows it. `docs/IDEA.md` and `docs/PLAN.md` get the structured prompt, not
the raw dictation. To keep your own words, say «record it as I said it».

You can also type plain text after `/solo`: with no idea on disk it is the idea; with no plan it is
the plan; after that it is your answer in the current talk.

### A session, for example

```text
you:    /solo idea A local tool that shows an existing codebase as a tree of features
claude: Structured prompt: <goal, tasks> — recorded in docs/IDEA.md. Tell the plan: the stages in order.
you:    1) stack — you can propose  2) init  3) core engine — ask me when we get there
claude: Structured prompt: <goal, 3 tasks> — recorded in docs/PLAN.md. Review: 2 remarks. S01 — my stack proposal: <table>
you:    ok, fix the stack, go to init
claude: S01 done. S02 — What I will do: <8 bullets> · Done when: <2 checks>. Say "go".
you:    go
claude: Done: S02 built · commit 4be21c0 stage(S02): Initialize the project
        S03 — tell me how you see the core engine.
```

The plan in `docs/PLAN.md`:

```md
| Id  | Stage                                   | Talk            | Status |
|-----|-----------------------------------------|-----------------|--------|
| S01 | Stack choice                            | Claude proposes | done   |
| S02 | Initialization of the project           | —               | done   |
| S03 | Core engine: the engine that draws links | ask the owner   | todo   |
```

## Your team

You decide. Without a request, a stage runs with Claude as the developer and the gate. The
agents join **only when you ask** in words:

| You say | Who joins | Does | Can change |
|---|---|---|---|
| «research X», «architect» | `solo-architect` | reads the code and the web; Claude turns it into one recommendation | nothing |
| `/solo designer`, «designer» (a stage in `talk`) | `solo-designer` (DESIGN) | finds the problem of your users; gives one design: the flow, the states, the visible text, accessibility; Claude writes the card from it | nothing |
| «QA on this stage» | `solo-qa` (TESTS) | writes acceptance tests **before** the code; they are locked | new test files only |
| «check it like a user» | `solo-qa` (RUN) | uses the finished stage with edge cases | nothing |
| `/solo designer` (after the build, or no open stage), «check the UX» | `solo-designer` (AUDIT) | uses the app in a browser like a new user, at desktop and phone width; at most 10 UX/UI findings, the largest harm to the user first | nothing |
| `/solo review` | Codex CLI, or `solo-reviewer` | reads the card of Claude before «go», against your request, the decisions and the code | nothing |
| «review this stage», `/solo qa` | Codex CLI, or `solo-reviewer` | reads the diff against your idea and the stage | nothing |

## The gate

Checks in code, not promises in a prompt. Before **every** commit, git runs `.githooks/pre-commit`:

1. **Locked QA tests** must be in the commit exactly as QA wrote them. The developer cannot
   weaken a test to get green.
2. **The working tree must equal the commit**, so the gate tests what you actually commit.
3. **`scripts/gate.sh`** — format, lint, types, tests, build — must pass.

A guard hook in Claude Code asks **you** before Claude tries `--no-verify`, skips the gate, edits
the gate or touches a locked test. `scripts/test-gate.sh` runs 58 end-to-end checks of all this. Claude installs the gate in the
first code stage; you can remove it from the card.

## Quick start

**Requirements:** [Claude Code](https://claude.com/claude-code), git, `jq` (recent macOS includes it).
Recommended: [Codex CLI](https://github.com/openai/codex), logged in, for the cross-model review.
Without it, a Claude agent does the review.

```bash
# 1. Install the skill for your user
git clone https://github.com/ozinkovskyi/claude-solo.git ~/.claude/skills/solo

# 2. Install the role agents (architect, designer, QA, reviewer)
~/.claude/skills/solo/scripts/install-agents.sh

# 3. Start a new project
mkdir ~/code/my-app && cd ~/code/my-app && claude
```

Then, in Claude Code:

```text
/solo idea A tool that tracks my monthly expenses
```

Then tell the plan, and say «go» at each talk. After the stage that installs the gate, restart
Claude Code once, so that it loads the guard hook. Forgot where you are? Type `/solo`.

## Rules of thumb

- **Say «ask me when we reach X»** for a stage that you want to design yourself.
- **Say «you can propose»** for a stage where you want one recommendation.
- **Try the result yourself.** Green tests are not the proof; every stage runs the app for real.
- **New ideas go to `## Later`**, never into the current stage.
- **Approve a «solo guard» prompt only if you asked for that bypass.**
- **The skill never pushes.** Pushing is your call.
- **Talk in any language.** The chat follows you; the files are in ASD-STE100 English.
- **From solo ≤ 0.5?** `docs/SPEC.md`, `docs/DECISIONS.md` and a checkbox `docs/PLAN.md` still
  work; `spec` and `slice` are aliases of `idea` and `stage`.

> **Privacy:** a Codex review sends the diff and your docs to OpenAI. Say «review with Claude»
> for code that must stay with one provider.

## Documentation

- **[User guide](docs/GUIDE.md)** — every command, the files in your project, the talk modes,
  troubleshooting, a cheat sheet.
- **[How Solo decides, step by step](docs/LIFECYCLE.md)** — sessions, state detection, the
  lifecycle of a project, a stage, a `qa` review, and who decides what.
- **[Changelog](CHANGELOG.md)**

## FAQ

**Does it work for an existing project?**
Yes. Tell the idea and the plan as usual; the first stage can be «add `CLAUDE.md`, a smoke test
and the gate». For a large, risky change in a product with real users, a full spec-driven process
fits better — Solo says so in one line for such a stage.

**Is it slow?**
A stage runs with no agents unless you ask for one. The talk before a stage is one short card. QA
adds about 3 minutes; a Codex review takes 20–40 seconds.

**Can I skip the talk?**
Yes: say «go» in the same message, or «build the next stages without a talk».

**Can I edit the docs by hand?**
Yes, at any time. The next stage reads what is on disk.

## Credits

The handoff block, the gates and the self-check come from the `sdd:*` Spec-Driven Development
skills for Claude Code. Solo is their lightweight solo variant.

## License and contributions

Open source under the [MIT License](LICENSE). Issues and pull requests are welcome — please
write them in plain English; Solo itself writes in ASD-STE100.
