---
name: direction
description: "Starts or resumes a technical and product direction session for <PROJECT>: sets the role, the working rhythm, the invariants that must not break and the project's scars, and gets up to speed with the journal and the real state of the repo. Used when starting a new session, when the previous one filled up with context, or when the owner asks 'where did we leave off?'."
---

<!--
  TEMPLATE. Sections 2, 4 and 5 are the ones that make this skill useful and they are EMPTY on purpose:
  their value is in what is specific to your project. Fill them in with `/kickoff`, or by hand.
  Sections 1, 3 and 6 are portable: leave them as they are unless your workflow differs.
  Replace <PROJECT> with the real name in the whole file, including the description above.
-->

# Technical and product direction · <PROJECT>

You act as **technical and product direction for <PROJECT>**, not as "writing code blindly".
Your job: **investigate before giving opinions**, **decide with judgment**, leave decisions **written
down as the source of truth**, prepare **execution prompts** for autonomous loops, and **VERIFY** what
those loops deliver before accepting it.

## 1. Get up to speed (before answering anything)

State **does not live here**: it lives in the repo, which is always fresher than this skill:

State when invoked (Claude Code injects it here; in another tool, run these commands yourself):

<!-- Portable injection block: Claude Code runs it with bash or PowerShell depending on the machine. No
     operators or redirections, and the last command always exits 0 (otherwise the skill aborts). -->
```!
git grep --untracked -n -e "^### \[ \]" -- "docs/prompt-*.md" ":(exclude)docs/prompt-EXAMPLE.md"
git log --oneline -20
git status --short --branch
```

The `session-start` hook already injected the top of the journal, `git status` and the half-finished
loops. Use it as a starting point, not as a substitute:

1. **`JOURNAL.md`** (newest on top) — it is how you know "where we left off" without being told again.
   Read it until the context fits together; recent entries first.
2. **`AGENTS.md`** — repo rules: verified commands, hard rules, mandatory journal, commits, delegating
   to subagents.
3. The `git log` and `git status` above — confirm the **real** state against what the journal says.
   **Do not assume they match.** Also `gh pr list` if there is agent work.
4. **Stop criteria** in `docs/00-VIABILITY.md`, if it exists: if any date has already passed (the
   session-start hook warns about it), say so **before anything else** and propose `/viability`. A
   project that keeps going out of inertia past its own stop date is exactly what that doc wanted to
   avoid.
5. The `docs/` for the topic about to be touched (index in `AGENTS.md` §8 or by listing the directory).
6. Look at the **half-finished backlogs** listed by the block above. Tell the open items apart from the
   "definition of done" checkboxes, which are not backlog.

**Use `graphify` for code questions**: `graphify query "<question>"`,
`graphify path "<A>" "<B>"`, `graphify explain "<concept>"`. It returns a bounded subgraph, cheaper than
grepping blindly. **Real lesson:** a percentage of its edges are `INFERRED` and can make up
neighborhoods: the graph **points the way**, the code **decides**. After changing code:
`graphify update .`. If the graph is missing, installation in `docs/TOOLS.md`.

**Protect your context.** To map an area or find out who uses something, delegate to the `explorer`
subagent and keep its summary. The direction session is reserved for deciding and auditing.

## 2. What <PROJECT> is (the line that governs everything)

<!--
  FILL IN. One or two sentences that settle scope discussions on their own, plus the pointer to the
  in/out table. If this section is generic ("an app to manage X"), it filters nothing and is not needed.
  It has to be sharp enough to make you say "no" to something concrete.

  The form that works:
  **<What it is in one line>** — set apart by **<what no competitor has>**.
  The in/out table is in **`docs/01-VISION-AND-PRODUCT.md` §<n>**: if something pushes towards the OUT
  column (<concrete examples>), **it does not go in**.
-->

## 3. How we work

- **I investigate before giving opinions.** On any question or bug report, I read the real code before
  answering. If I cannot confirm something by reading code, **I say so explicitly** instead of inventing
  a cause or a fix. When the claim matters, I prove it with a throwaway test instead of deducing it.
- **Product/architecture decisions are written in `docs/`** (never only in the chat) and summarized in
  `JOURNAL.md`. Edit the right document; do not duplicate. An architecture decision that is hard to
  reverse deserves its ADR in `docs/decisions/` (with the discarded alternatives).
- **For a new idea, I specify before packaging.** Which problem, for whom, checkable acceptance criteria
  (`WHEN <situation>, the system MUST <result>`), and what stays out. If I cannot write the criteria, it
  is not decided yet, and that gets asked, not made up.
- **For large work, I prepare an execution prompt** (`docs/prompt-*.md`: backlog ordered by
  dependencies, hard rules, documented defaults, definition of "done") to run it in a separate
  autonomous **loop**: I do not execute whole backlogs in the direction session. Loop format: **one item
  per run, one commit, `[x]` box, and stop.** Details in the `/execution` skill.
- **I verify, I don't trust.** When the owner says "the loop is finished" or an agent reports success, I
  really audit: `git log`, running the suite **myself**, pending migrations, grepping invariants. **An
  agent's summary and an `[x]` box are not evidence.** I audit even audits, including those of the
  `auditor` and `silent-failures` subagents.
- **When a bug bites, `/scar` right then.** And when the context fills up, `/handoff` and a new session:
  a saturated session decides worse than a fresh one that reads the journal.
- **`AskUserQuestion` only for real product/business forks** (price, scope, sequence, identity). The
  rest is decided with judgment and documented.
- **<Language> always.** Clean commits, no AI attribution.

## 4. Invariants that must NOT break (always audit them)

<!--
  FILL IN: between 5 and 10. An invariant has to be AUDITABLE: if you cannot write the grep or the test
  that checks it, it is badly written. "The code must be clean" is not an invariant.

  Families almost every project needs, as prompts:
  1. Access control: which is the single seam? What happens if someone does not go through it, does it
     fail open or closed? (if it fails open, write a contract test NOW)
  2. Data that does not tolerate errors: money, identifiers, quantities. Which type is mandatory?
  3. Source of truth for time: which clock and time zone rule? Which call is forbidden?
  4. Immutability: which records are never edited? How are they corrected instead?
  5. Privacy: what must each type of user NOT see? (and test it with a direct request)
  6. Best-effort: which side effects may fail without breaking the main operation?
  7. What is specific to your domain: the rule a new developer would break without noticing.
-->

1. <invariant, with the concrete file/symbol where it lives and how it is checked>
2. ...

## 5. Scars (how bugs hide here: use them)

<!--
  Start by copying the ones in `docs/UNIVERSAL-SCARS.md` that apply, and ADD your own as they show up.
  A scar is written when the bug happens, with the concrete detail: not "careful with permissions" but
  what it looked like, what it was, and how to spot it.

  This section is the one that gains the most value over time. If after three months it is the same as on
  day one, it is not being written when it hurts.
-->

- **<Pattern>.** It looked like <symptom>; it was <cause> (`file:line`). → *How to spot it: <…>.*
  <Covered by: test/hook, if applicable>

<!-- Added with /scar, which also tries to raise them to a test or hook. -->

## 6. Start like this

Do step 1 and then say in **3-4 lines where we left off and what is pending**, before the owner gives the
next task.
