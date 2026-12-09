---
name: execution
description: "Runs the delegated work cycle: decision written in docs/ → prompt-*.md in loop format → an agent executes ONE item → hard audit → merge. Used to prepare a new execution prompt, to revalidate a backlog item against the current code before delegating it, to resume a half-finished loop, or to audit what an agent delivered before merging. Different from the built-in `loop` skill, which only repeats a command every N minutes."
argument-hint: "[docs/prompt-<topic>.md | audit <branch>]"
---

# The loop-prompt cycle

Large work **is not executed in the direction session**. It is decided, written down, delegated to an
agent running in a loop, and **audited before merging**. This skill is that cycle.

Five phases, and none is skipped:

```
1. DECIDE       the decision lives in docs/, not in the chat — and if the item
                already existed, revalidate it against TODAY's code first
2. PACKAGE      docs/prompt-<topic>.md: backlog ordered by dependencies
3. DELEGATE     the agent does ONE item, ONE commit, ticks [x], and stops
4. AUDIT        I run the suite MYSELF; the agent's report is not evidence
5. MERGE        only after 4
```

## Input

Arguments: "$ARGUMENTS" (empty = none).

- **A `docs/prompt-*.md`** → read it in full and go to the phase that applies: revalidate the next open
  item (1b) before delegating it, or audit the last one that was ticked (4).
- **`audit <branch>`** → straight to phase 4 on that branch.
- **Empty** → look at the open items below and ask the owner which one is next, or if it is a new loop.

<!-- Portable injection block: Claude Code runs it with bash or PowerShell depending on the machine. No
     operators or redirections, and the last command always exits 0 (otherwise the skill aborts). -->
```!
git grep --untracked -n -e "^### \[ \]" -- "docs/prompt-*.md" ":(exclude)docs/prompt-EXAMPLE.md"
git status --short --branch
```

**State does not live here.** Which loops are open and how far along they are is in `JOURNAL.md` and in
the checkboxes of the `docs/prompt-*.md` files. This skill encodes the **method**, not the coordinates.

---

## Phase 1 · Decide

There are two ways into this phase, and **the second one pays off the most**.

### 1a · New loop: does this deserve a loop?

A loop costs preparing the prompt, reviewing and merging. Do not set one up for a three-line fix: just do
it. The loop wins when there are **several items that depend on each other** and the work is long or
repetitive.

**If they are going to be parallelized, stop and think.** Sequentially dependent items (2 inherits from
1, 3 from 2) **are not parallelized**: they produce conflicts. One sequential agent with a review gate is
the right thing for any code with consequences.

The product/architecture decision is written in the **doc it belongs to**, **a single source of truth**,
and summarized in `JOURNAL.md`. The prompt **points** to that doc; it does not recite it. If the prompt
and the doc contradict each other in a month, the one that lies is the prompt.

### 1b · Existing item: revalidate it against TODAY's code

**Never delegate an item without rereading it against the current code.** The item was written when the
whole backlog was hypothetical; the items that ran before it moved the ground underneath. An item that
describes a world that no longer exists sends the agent to do the wrong thing with all diligence.

What to look at, in this order:

1. **The notes earlier items left for it** inside the `prompt-*.md` itself. They are debt addressed to
   this item by whoever created it.
2. **Whether the problem the item describes still exists.** The most expensive case: the item diagnosed
   a cause, and meanwhile **the problem was fixed some other way**, usually because the real cause was a
   different one. Implementing it then produces redundant work on a problem that does not exist. If the
   premise depends on something only the reporter knows, **ask them**.
3. **Who still uses what the item orders to remove.** A `grep` for every symbol before promising that it
   gets deleted. There is almost always one consumer left that the item did not anticipate, and then the
   item has to say **what is removed and what is not**, or the agent breaks something or eats into the
   next item. **But a `grep` tells you who calls it, not what happens if they do.** Do not classify a
   consumer as *inert legacy* by reading it: **run it**.
4. **What the previous item exposed without breaking.** It is the most valuable finding and the least
   obvious one: code that was correct under the old rule and now **says the opposite** of the new one.
   Nobody broke it and that is why no test turned red.
5. **Expired coordinates:** baseline counts, prices, paths, `file:line` references. Refresh them when you
   touch the file; with a stale baseline, "green" means nothing.

**Reproduce before rewriting.** If you think there is a failure, write a throwaway test for it and see it
**red** against the main branch before touching the prompt. The same holds as in phase 4: reading code
suggests, a red test proves. Delete it afterwards; its permanent home is the item, written by whoever
executes it.

**When revalidation finds a bug that does not belong to the item**, decide by **where it lives**:

- **It lives in the code the item is going to rewrite anyway** → it goes in as a sub-item, marked
  **BLOCKING** and first. Taking it out would create two PRs fighting over the same file.
- **It lives far away** → its own fix, with its regression test, **before** delegating. Do not smuggle
  it into an item that says something else: the commit would lie about what it did.
- **Never**: writing it down and moving on. A known, unfixed bug is worse than an unknown one, because
  there is no excuse left.

And when you rewrite or close an item, **say so inside the item and explain why**. Whoever executes it has
to know that the scope changed and that they are not hallucinating when they see something different from
what was agreed. An item closed without implementing is marked `[x]` with the full explanation. It is not
deleted: the next session would propose it again.

---

## Phase 2 · Package the prompt

It lives in `docs/prompt-<topic>.md`. If there are others in the repo, **read a complete one before
writing yours**, do not derive it from memory. The commented mold is in `docs/prompt-EXAMPLE.md`.

### Anatomy

1. **Title** `# LOOP prompt · <what is achieved>`.
2. **The loop rule, at the very top, as a quote:** each run does **ONE** item, writes its tests, makes
   **ONE** commit, ticks `[x]` in that same commit, and **stops**. It does not get ahead on other items.
3. **Context and decision already made.** What was decided, **why**, and explicitly: **do not re-litigate
   it**. An agent without this paragraph reopens the debate or "improves" the decision on its own. If the
   old code is useful, tell it **where to sift through it** (`git log -- <file>`) instead of letting it
   reinvent it.
4. **Verified starting state.** What you already checked against the code, with concrete references,
   marked as *"do not re-investigate it"*. It saves half a run and keeps the agent from reaching a
   different conclusion from yours about the same file.
5. **Negative scope.** What is **NOT** included, spelled out. It is the section that saves the most work:
   without it the agent stretches the scope with good intentions.
6. **Hard rules**, numbered. Here go **only the invariants this work comes near**, not the whole list: a
   rule that does not apply is noise that hides the one that does. Plus the repo's permanent ones
   (language, commit format, mandatory journal, tools to update after touching code).
7. **Start of each run.** The first thing the agent does: read the journal and the `git log`, run the
   quick gate (`scripts/check.sh --quick`) and **confirm that the base is green**. If it was already red,
   it stops and reports it: otherwise the item inherits someone else's failure and the audit blames the
   wrong party.
8. **Acceptance criteria per item**, checkable, in the form
   `WHEN <situation>, the system MUST <observable result>` (EARS style). Each criterion becomes at least
   one test. A criterion that cannot be turned into a test is badly written.
9. **Definition of "done", per item.** Concrete and checkable. The form that works:
   *test that fails before and passes after · full suite green **with the real count** · clean migrations
   · green build if it touched the interface · doc updated · journal · `[x]` box · **one** commit ·
   **stop**.* Ask it to say **how** it verified, not that it "should work".
10. **Backlog** `### [ ] N · <title>`, **ordered by dependencies**, each item with what to touch, which
   tests and **its commit message already written**. If the order between two items matters for security
   or correctness, **say so explicitly and say why**: an agent that does not know the order matters will
   reorder for convenience.
11. **When finishing:** full suite, real count and, importantly, *if something was left half done or the
   decision clashes with the real code, **say so in the journal**; do not hide it behind a checkbox*.

### The item that cannot be done as written

It happens, and it is healthy. When an item asks for something that would break another one that has not
run yet, the right thing is for the agent to **do the part that does belong, leave the rest untouched, and
write the debt as a note inside the `prompt-*.md` itself**, addressed to the item that inherits it. Ask for
this explicitly in the hard rules. An agent that "completes" the item by breaking what comes next does more
damage than one that stops.

---

## Phase 3 · Delegate

One agent, sequential, on its own branch, with a PR. One item per run.

Ways to launch it, from most to least supervised:

- **Separate interactive session** (another tab or a worktree: `git worktree add ../<repo>-<topic>
  -b <topic>`), pasting: *"Read `docs/prompt-<topic>.md` and do the next open item."*
- **Headless**, one run per invocation: `claude -p "Read docs/prompt-<topic>.md and do the next open
  item."`. Repeating it in a loop only makes sense if each run stops by itself and you review between one
  and the next; a loop without a gate accumulates errors just like a 7-item backlog.
- **Cloud agent / CI** on a branch: same thing, one item per execution, with a PR.

**Do not edit the same files while the loop is running.** Concurrent writes silently overwrite edits; a red
test catches it, not the review. **Parallel** only between loops that share no files, each in its own
worktree.

**The agent only touches its own item's checkbox.** It does not rewrite, reorder or "improve" other items in
the prompt; if it thinks another item is wrong, it leaves a note addressed to it. An agent that edits its
own contract ends up with a contract that says what it did.

---

## Phase 4 · Audit (the phase that justifies the whole cycle)

The full checklist, with its order and its output format, lives in
[`audit.md`](audit.md). **Read it in full before auditing**: it is the same one the `auditor` subagent
uses, and it is the only copy.

What is not negotiable, even if you are in a hurry:

- **Full diff against the branch's base**, and **which tests were deleted**, not only which were added.
- **You run the suite**, and the count changes in an explainable way with respect to the baseline.
- **What you suspect, in a red test**: reading code suggests, a red test proves.
- **The pending points the agent declared** are its blind spot: start there.

**Parallelize the review, not the conclusion.** Launch the `auditor` subagent (full checklist) and
`silent-failures` in parallel on the branch while you read the diff. Their findings are **candidates**:
each one is confirmed with a test or a command before it goes back to the agent. A reviewer with a clean
context finds things that you, who wrote the prompt, no longer see.

If **gstack** is installed, its `/review` replaces the `auditor` subagent for the diff review (it is
measured; see `docs/TOOLS.md`). The rest of this phase does not change: you run the suite, and you
check the negative scope and the project's invariants, which gstack does not know.

To audit without dirtying the main branch, use a **worktree** of the PR's branch. Remember to remove it
when you finish: while it exists, it holds on to the branch and deleting it after the merge fails.

**If you find a failure:** fixing it yourself (short fix, with its regression test) or sending it back to
the agent are both valid. Decide by who is writing on that branch **right now**: if the agent is still
alive on it, send it back; if it is idle, patching costs less.

**If the failure is the agent's and it repeats, fix the kit.** `/scar` is for product bugs; this is for the
way of working: it did not run the suite, it went out of scope, it ignored a rule.

- **Once** → the work is corrected and it is noted in `JOURNAL.md`. The kit is not touched.
- **The same failure in 2 or more runs** → change **one** thing in the kit, with the cheapest mechanism that
  works: sharpen the skill that already covers that step, a script if the step is mechanical, a subagent if
  it needs a clean context, a hook if the text was already clear and was ignored anyway. Adding text to
  `AGENTS.md` or `CLAUDE.md` is the **last** option: every session pays for it.
- **It is noted in `docs/KIT-IMPROVEMENTS.md`**, citing the runs where it happened. The verdict is filled in
  later, when there are new runs to look at.

---

## Phase 5 · Merge

Only with the suite green as run **by you**, the box ticked, the journal written and the deviation, if there
was one, documented.

**The branch has been open for days: `JOURNAL.md` is going to conflict.** It is the expected conflict, not a
problem: both entries are additive and **both** stay, the most recent on top. Resolve it on the branch
(bring the main one into it) instead of fighting it in the merge, and **run the area suite again after
resolving**: nobody sees a badly resolved conflict until it is too late.

After the merge: remove the review worktree and **update the baseline count** in the `prompt-*.md`.
Otherwise the next item compares against a dead number and "green" stops meaning anything.

**Finishing an item is not deploying.** Deployment is its own decision, the owner's, and it waits until the
whole loop closes.
