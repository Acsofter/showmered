---
name: kickoff
description: "Used ONCE only, when installing the agent method kit in a repo, and runs by itself when the session-start hook warns that <PROJECT> placeholders have not been filled in. Interviews the owner about what the project is, what stays out, how it is verified and which invariants it has, and fills in docs/, AGENTS.md, CLAUDE.md and the direction skill with real content."
---

# Kickoff · filling in the method for this project

## Repo state when invoked (injected by Claude Code; in another tool, run it yourself)

<!-- Portable injection block: Claude Code runs it with bash or PowerShell depending on the machine. No
     operators or redirections, and the last command always exits 0 (otherwise the skill aborts). -->
```!
git log --oneline -20
git status --short --branch
```

Freshly copied templates are **empty where it matters**. Their value is in the specifics, and only the
owner knows the specifics. Your job here is to get them out and leave them written down.

**This is done once.** After that the normal cycle is `/direction` and `/execution`.

---

## Before asking anything: look at the repo

Do not interview about what you can read. Ten minutes of exploring make the questions much better and
save the owner from answering the obvious.

1. The state injected above (`git log` and `git status`) — is it a new repo or does it have history?
2. List the root and detect the stack: package managers, framework, where the tests live.
3. **Find the real verification commands** and check them: how tests are run, how it is built, how
   migrations are checked. You will write them in the "definition of done" of every prompt, so **do not
   guess them**: if a command does not exist or fails, say so.
4. `README.md` and any existing doc — **including earlier `AGENTS.md`/`CLAUDE.md` files of the project**
   if the installer left the kit's as `*.kit` so as not to overwrite them: merge their real content into
   the templates instead of losing it.
5. If the repo already has code and is large, delegate the initial mapping to the `explorer` subagent.

If the repo is empty, say so and go straight to the interview. **Empty repo ≠ no decisions**: if the
owner has not chosen a stack yet, that is the first fork to ask about, and the answer goes in an ADR.

---

## Before filling anything in: is it worth it?

Filling in templates for a project that should not exist is wasted work. If there is no
`docs/00-VIABILITY.md`, ask with `AskUserQuestion`:

- **Assess viability now** (recommended) — runs `/viability`: investigates what exists today that does
  the same thing and puts the project before a council of 5 advisors. About 11 subagent calls.
- **Skip** — the owner has already decided. Note it in the journal ("viability not assessed, by
  decision of the owner").

If the verdict is **STOP** or **USE WHAT ALREADY EXISTS**, halt the kickoff and wait for the owner to
decide; if they decide to go ahead anyway, note their reason in `docs/00-VIABILITY.md` and continue.
If it is **CONTINUE** or **PIVOT**, reuse what came out (goal, alternatives, differentiator) in the
interview: do not ask again what was already answered.

---

## The interview

Use `AskUserQuestion` for forks with clear options and open questions for the rest.
**Do not fire all the questions at once**: each answer sharpens the next one.

### 1 · The line that governs everything

> What is this in one sentence, and what makes it different from the obvious alternative?

You are not looking for a slogan: you are looking for a sentence that **settles scope discussions on its
own**. If the answer is generic ("an app to manage inventory"), it filters nothing. Insist until you have
something that makes you say "no" to a concrete feature.

### 2 · What stays OUT (the most valuable one, and the one nobody answers first)

> Name five things people will ask for that you will **not** build. Why, for each one?

This is the question that saves the most work over the following year, and almost nobody has thought
about it. Help with examples from the domain. The result goes in the **in/out table** of
`docs/01-VISION-AND-PRODUCT.md`, which then governs every scope decision.

If the owner does not know, do not make it up: write the table with what is clear and **mark
explicitly** that the OUT column is incomplete.

### 3 · The invariants

> Which rules, if broken, make the product wrong even if all the tests pass?

They almost never come out on the first try. Prompt with the families in the comment of the `direction`
skill §4: access control and what happens to whoever does not go through the seam; data that does not
tolerate errors (money, identifiers); which clock and which time zone rule; which records are never
edited; what each type of user must not see; which side effects may fail without breaking the operation.

**Mandatory filter: if you cannot write the grep or the test that checks it, it is badly written.**
Send it back until it can be audited. Three sharp invariants are better than nine fuzzy ones.

### 4 · How it is verified

> Which command proves that this works? What is the test count **right now**?

Confirm it against what you already saw in the repo. That count is the baseline: without it, "green"
means nothing in the first audit.

### 5 · Operations

> Working language · commit convention · main branch · is there a deployment, and who decides it?

---

## What you write (and in which order)

1. **`docs/01-VISION-AND-PRODUCT.md`** — the line, and the in/out table from question 2 (with what the
   alternatives in `docs/00-VIABILITY.md` already do well under OUT, if it exists).
2. **`.claude/skills/direction/SKILL.md`** — replace `<PROJECT>` in the whole file (including the
   frontmatter description), fill in §2 with the line, §4 with the invariants, and §5 by copying the
   scars from `docs/UNIVERSAL-SCARS.md` that apply as a seed. **Delete the template `<!-- -->` comments
   as you fill it in**: a gap left with its instruction inside confuses the next session.
3. **`AGENTS.md`** — the line, the **real, verified commands** (§2) with the test baseline, language,
   commit attribution policy, main branch, and doc index. It is the file all tools read (Codex, Cursor,
   Copilot…), so what is common goes here.
4. **`CLAUDE.md`** — replace `<PROJECT>`. It already imports `AGENTS.md`; do not duplicate content in
   it. If the project does not use graphify, delete its section: that also turns off the session-start
   notice, with nothing to change in `.claude/`.
5. **`docs/02-ARCHITECTURE.md`** — if the repo has code: the map (modules, flow of a request, seams). If
   it is empty, leave the template as is and say so in the journal.
6. **`docs/decisions/0001-*.md`** — one ADR for each architecture decision already made for a reason
   (stack, database, deployment). Copy `0000-template.md`.
7. **`scripts/check.sh`** — run it. It detects the stack by itself; if it does not detect yours or a
   step is missing, add it in the `PROJECT CHECKS` section (tests, with `run_tests`). **It has to pass
   green on today's repo**: otherwise the first audit will not know which red is new. The exception is a
   repo with no tests yet: it stays red until the first one exists. Do not fake one; say so in the journal.
8. **`JOURNAL.md`** — first entry: what the project is, what was decided today, and the real starting
   state (including "the repo is empty" if it is).

### If you are denied writing in `.claude/`

It happens, for example, in sessions with nobody there to approve permissions.

- **Do not get around it**: no scripts, no other tool, no copying from another folder. Carry on with the
  files you can write.
- **Leave the original as it was**, never empty or half written. While the `direction` skill keeps its
  `<PROJECT>` placeholders, the session-start hook will keep saying that the kickoff is not finished.
- **Leave the full text ready** in a new file in `docs/`, with the path it belongs to on the first line.
- **Say it first in the closing, and in the journal**: what is missing in `.claude/`, where its text is, and
  that the kickoff is not finished until someone with permission puts it in place.

## Hooks and permissions (`.claude/settings.json`)

- **First, make sure they are active.** If `.claude/settings.json.kit` exists, the installer could not
  merge it with the `settings.json` the project already had: **the kit's hooks are not running** (not
  the `/direction` notice, not the `/handoff` one, not the guard). Merge it: join the `permissions`
  lists and add the kit's `hooks` entries without removing the project's; then delete the `.kit`. If
  `settings.json.before-kit` exists, the installer already merged: review the result with the owner and
  delete the copy when they are happy with it.
- Check that the hooks run: they need `bash` (on Windows, Git Bash). Manual test:
  `echo '{"tool_input":{"command":"git push --force"}}' | bash .claude/hooks/bash-guard.sh`
  must exit with code 2.
- Adjust `permissions.allow` with the project's real test/build commands (fewer interruptions) and
  `deny` with any secret paths of its own.
- Add to `bash-guard.sh` the dangerous commands **of this project** (e.g. against the production
  database, `terraform apply`, deployments).
- Check that the installer left `graphify-out/`, `.claude/settings.local.json` and `.env` in the
  project's `.gitignore`.
- **Check the skills' context injection.** `direction`, `handoff`, `execution` and this one start with
  an injection block that Claude Code runs when they are invoked (`git log`, `git status`…). If running
  `/direction` shows a permissions warning or an error, adjust `permissions.allow`; if the team prefers
  to turn that execution off, Claude Code has a setting for it (see its skills docs) and the skills keep
  working: the block is read as an instruction.

## Per-project tools (what a new repo does NOT have)

Some utilities are installed **on the machine** but their state is **per repository**. It is easy to
assume that "they are already there" and find out weeks later that they were never activated here.

**`graphify`** comes enabled by default in the kit and is the typical case: the package and its skill
are global, but the graph and the hooks are not. If the command exists (`graphify --version`) but
`graphify-out/graph.json` is missing, run it (ask for confirmation only if the repo is huge):

```bash
graphify . --code-only
```

```bash
graphify hook install
```

The first builds the graph from the AST **without spending API tokens**; the second installs the hooks
that keep it up to date. And **add `graphify-out/` to `.gitignore`**: it weighs tens of MB, can be
rebuilt and is not shared between machines. If the command does not exist, do not install it on your
own: say so and leave the instructions in `docs/TOOLS.md`. Mark in its table what was activated.

Go through any other tool in the workflow the same way: **does its state live on the machine or in the
repo?** If it is the latter, this is the moment to activate it.

**Do not rewrite `execution`, `handoff`, `scar`, `distill` or the subagents**: they are portable as they
are. Just go over them in case some concrete command of the project deserves a mention.

---

## Closing

Say in a few lines what was written, **what was left incomplete and why** (typically the OUT column or
some invariant the owner had not thought about), and which piece of work would be the first one worth
packaging as a loop.

And an honest warning: **invariants and scars are badly written on day one.** They are the sections to
rewrite when something hurts; that is when you really know what must not break. Make it clear that going
back to them is not a sign that they were done badly.
