<div align="center">

# Solo

**Build a new product alone with Claude Code — and keep cognitive ownership of it.**

From a raw idea to working software, in small, verified slices that you understand.

You are the CTO and Product Owner. An architect, a QA engineer and a reviewer from another AI model prepare and check the work, and a git gate keeps a red commit out of your history.

![Claude Code skill](https://img.shields.io/badge/Claude%20Code-skill-d97757)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
![Cognitive ownership](https://img.shields.io/badge/cognitive-ownership-8250df)
![Gate tests](https://img.shields.io/badge/gate%20tests-26%2F26-2ea44f)
![Writing: ASD-STE100](https://img.shields.io/badge/writing-ASD--STE100-1f6feb)

</div>

---

## Why Solo

Heavy spec-driven frameworks make you write team documents (architecture docs, ADRs, API contracts,
task graphs) before the first line of code. On a new product you throw most of them away at the
first pivot. Plain "vibe coding" goes fast, but then you get no spec, no tests you can trust and
no review.

Solo sits between the two. It keeps the discipline that pays off for **one person** and drops
the ceremony:

| Solo keeps | Solo drops |
|---|---|
| A one-page spec as the source of truth | Arc42, C4 diagrams, ADR files, OpenAPI |
| Vertical slices of ≤ 3 hours, each one tried for real | Task graphs and tracker exports |
| State on disk, so `/clear` and restarts lose nothing | Long chat sessions that drift |
| Test-first and an independent review — **where the risk is** | The same heavy process for every change |
| A copy-ready handoff with the next command after every stage | "What do I do now?" |
| A quality gate in git that you cannot skip by accident | Promises in a prompt |
| Plain, controlled English: everything Solo writes follows [ASD-STE100](https://www.asd-ste100.org/) | Long, vague prose |
| SOLID design at solo scale: one responsibility per module, external services behind small interfaces | Layers and DI containers for a future that may never come |

## Keep cognitive ownership

AI can write code faster than you can read it. Then the product works, but you do not know why,
and you cannot change it safely. **Solo keeps cognitive ownership with you:** you understand every
part of your product, and you make every decision. The agents do the typing and the checking.

| How Solo keeps you the owner | What it does |
|---|---|
| **You write the WHAT** | The spec is one page, from your words. Claude asks; it does not invent the product. |
| **You make each decision** | The architect gives 1–3 options with their costs. QA lists the questions that the spec does not answer. You choose. |
| **Every decision has a reason on disk** | `docs/DECISIONS.md` keeps one line for each: the decision, why, and when to revisit it. |
| **Diffs small enough to read** | A slice is at most 3 hours of work: one commit, one thing that you can try. |
| **The handoff tells you what to read** | Each stage names the files to review and one action to try yourself. |
| **Tests that check your intent** | QA writes the tests from your spec, before the code. Another model reviews the diff. |
| **Plain language** | Every text is in ASD-STE100 English: short sentences that you read fast and translate without error. |

## How it works

```text
spec → skeleton → plan → slice → slice → slice → slice → tidy → slice → … → v1 done
                                   fix <bug> — at any time
```

| Command | What happens | You get |
|---|---|---|
| `/solo spec <idea>` | 1–3 rounds of questions | `docs/SPEC.md` — one page |
| `/solo skeleton` | the thinnest app that runs end to end | code, a smoke test, the gate, `CLAUDE.md` |
| `/solo plan` | the work is cut into vertical slices | `docs/PLAN.md` — a checklist |
| `/solo slice` | one slice: build, run it for real, commit | code + one commit |
| `/solo tidy` | every 4 slices: a review by another model, then cleanup | fixes + one commit |
| `/solo fix <bug>` | reproduce, pin with a test, minimal fix | a fix + its test |
| `/solo` | reads the disk and runs the next stage | — |

Every stage ends with the same block, so you always know what to check and what to type next:

```md
## ✅ solo slice — S05 "Edit an expense"

**What I did**
- built S05; commit `4be21c0 slice(S05): Edit an expense`
- roles: QA 6 tests red→green · gate ✓ · review: codex — 3 findings, 1 false
- self-check: 7/7 pass

**Review before continuing**
- `git show --stat HEAD`; try it: `npm run dev` → edit an expense, reload the page

**Run next**
1. `/clear`
2. then run:
   /solo slice
```

## Your team

You decide. The agents prepare and check; none of them decides.

| Role | Who | Does | Can change |
|---|---|---|---|
| **CTO / Product Owner** | you | what to build, which option, accept the work | everything |
| **Architect** | `solo-architect` agent | reads the code and the web, gives 1–3 options with costs | nothing |
| **QA** | `solo-qa` agent | writes acceptance tests **before** the code, from the spec; uses the finished slice like a user | new test files only |
| **Developer** | the main Claude session | writes code until the QA tests and the gate pass | code — never a locked QA test |
| **Reviewer** | Codex CLI (another model), or `solo-reviewer` | reads the diff against the spec | nothing |
| **Quality gate** | git's pre-commit hook + a guard hook | blocks a red commit; asks you before any bypass | — |

The roles join a slice by its risk, so a small slice stays fast:

| Slice | Architect | QA tests first | Review | QA run | Your acceptance |
|---|---|---|---|---|---|
| `S` (≤ 1 h) | — | — | in `tidy` | — | — |
| `M` (≤ 3 h) | if research is needed | ✓ | ✓ | — | — |
| 🔴 auth · money · user data · security | ✓ with options | ✓ | ✓ | ✓ | ✓ |

## The gate

Checks in code, not promises in a prompt. Before **every** commit, git runs `.githooks/pre-commit`:

1. **Locked QA tests** must be in the commit exactly as QA wrote them. The developer cannot
   weaken a test to get green.
2. **The working tree must equal the commit**, so the gate tests what you actually commit.
3. **`scripts/gate.sh`** — format, lint, types, tests, build — must pass.

A guard hook in Claude Code asks **you** before Claude tries `--no-verify`, skips the gate, edits
the gate or touches a locked test. `scripts/test-gate.sh` runs 26 end-to-end checks of all this.

## Quick start

**Requirements:** [Claude Code](https://claude.com/claude-code), git, `jq` (recent macOS includes it).
Recommended: [Codex CLI](https://github.com/openai/codex), logged in, for the cross-model review.
Without it, a Claude agent does the review.

```bash
# 1. Install the skill for your user
git clone https://github.com/ozinkovskyi/claude-solo.git ~/.claude/skills/solo

# 2. Install the role agents (architect, QA, reviewer)
~/.claude/skills/solo/scripts/install-agents.sh

# 3. Start a new project
mkdir ~/code/my-app && cd ~/code/my-app && claude
```

Then, in Claude Code:

```text
/solo spec A tool that tracks my monthly expenses
```

Follow the handoff at the end of each stage. After `skeleton`, restart Claude Code once, so that
it loads the guard hook. Forgot where you are? Type `/solo`.

## Rules of thumb

- **One slice per session.** `/clear` between stages costs nothing: all state is on disk.
- **Try the result yourself.** Green tests are not the proof; every slice runs the app for real.
- **Mark risk honestly.** 🔴 buys the architect, QA and your acceptance.
- **New ideas go to `## Later`**, never into the current slice.
- **Approve a «solo guard» prompt only if you asked for that bypass.**
- **The skill never pushes.** Pushing is your call.
- **Write to it in any language.** Solo always writes in ASD-STE100 Simplified Technical English:
  the docs, commits, questions, handoffs and agent reports.

## Settings

In the frontmatter of `docs/PLAN.md`:

```yaml
tidy_every: 4        # slices between tidy passes
review_with: codex   # codex | claude | both
roles: auto          # auto (by risk) | off | full
```

> **Privacy:** with `codex` or `both`, the diff and your docs go to OpenAI. Use `claude` for code
> that must stay with one provider.

## Documentation

- **[User guide](docs/GUIDE.md)** — every stage, the files in your project, settings,
  troubleshooting, a cheat sheet.
- **[How Solo decides, step by step](docs/LIFECYCLE.md)** — sessions, state detection, the
  lifecycle of a project, a slice, a tidy, and who decides what.
- **[Changelog](CHANGELOG.md)**

## FAQ

**Does it work for an existing project?**
It is made for new projects. `/solo skeleton` on existing code adds only `CLAUDE.md`, a smoke test
and the gate; after that, the slice loop works. For a large, risky change in a product with real
users, a full spec-driven process fits better — Solo recommends one for such a slice.

**Is it slow?**
An `S` slice runs with no agents. QA adds about 3 minutes to an `M` or 🔴 slice; a Codex review
takes 20–40 seconds.

**Can I turn the roles off?**
Yes: `roles: off` in `docs/PLAN.md`. The gate stays.

**Can I edit the docs by hand?**
Yes, at any time. The next stage reads what is on disk.

## Credits

The handoff block, the gates and the self-check come from the `sdd:*` Spec-Driven Development
skills for Claude Code. Solo is their lightweight solo variant.

## License and contributions

Open source under the [MIT License](LICENSE). Issues and pull requests are welcome — please
write them in plain English; Solo itself writes in ASD-STE100.
