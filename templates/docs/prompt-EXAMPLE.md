# LOOP prompt · <what is achieved when this is finished>

<!--
  COMMENTED MOLD. Copy this file to `docs/prompt-<topic>.md` and fill it in.
  The HTML comments explain why each section exists; DELETE THEM when writing yours.

  Golden rule: this file is the CONTRACT with the agent. Anything not written here, the agent will
  decide on its own, usually by widening the scope with good intentions.
-->

> **Loop format.** Each run does **ONE** item, validates it, makes **ONE** commit and **stops**.
> Tick the `[x]` box in this file within that commit. Do not get ahead on other items.
> When all of them are `[x]`, answer "backlog complete" and do nothing else.

<!--
  If the order between two items matters for correctness or security, say it UP HERE and say why.
  An agent that does not know the order matters will reorder for convenience. Real example:

  > ⚠️ **The order of items 3 and 4 is not negotiable.** Item 3 closes the vector that item 4 opens.
  > Implementing 4 first leaves, for the whole time in between, a hole that does not exist today.
  > **Do not reorder or merge them.**
-->

Context: <where this work comes from, date>. The product decision lives in
[`<doc>`](<doc>) — **read it before starting**; here you only find the how.

<!--
  The prompt POINTS to the doc, it does not recite it. If you copy the decision, in a month the prompt
  and the doc say different things, and the one that lies is the prompt.
-->

## At the start of each run (before touching anything)

1. Read `JOURNAL.md` (recent entries) and `git log --oneline -10`.
2. Look in this file for **notes addressed to your item** left by earlier runs.
3. Run `scripts/check.sh --quick`. **If it is already red, stop and report it**: do not start an item on
   a broken base. Expected baseline: `<n>` tests.
4. Pick the **first** `[ ]` item. Only that one.

## Starting state (verified, do not re-investigate it)

<!--
  What you ALREADY checked against the code, with `file:line` references. It saves half a run and keeps
  the agent from reaching a different conclusion from yours about the same file.

  Mark what is verified and what is assumed. If you write as fact something you deduced, the agent
  builds on top without checking it again.
-->

- **<verified fact>** (`file.py:NN`).
- **<what already exists and must NOT be touched>** — say it explicitly.

## Negative scope (what is NOT included)

<!--
  The section that saves the most work. Without it the agent stretches the scope with good intentions
  and hands you a PR that touches three times what was agreed. Be concrete: "do not touch the server",
  "the redesign of X is not included", "this does not migrate the database".
-->

- <something that is NOT done and, if needed, why>

## Hard rules

<!--
  ONLY the invariants this work comes near (not the whole list in `/direction` §4): a rule that does not
  apply is noise that hides the one that does. Plus the repo's permanent ones.
-->

1. **Test first.** An item is not done if its test does not exist.
2. **Invariants this work comes near:** <the concrete ones, by name>.
3. **If an item cannot be done as written**, do the part that does belong, leave the rest untouched, and
   **write the debt as a note in this file** addressed to the item that inherits it. Do not "complete"
   an item by breaking what comes next.
4. **Additive** migrations, never destructive.
5. **<Language>.** Conventional Commits, **no AI attribution**.
6. `JOURNAL.md` in every commit.
7. **Do not weaken tests** (deleting, `skip`, loosening assertions) to get to green. If a test looks
   wrong, stop and explain why.
8. **You only touch your own item's checkbox.** Do not rewrite or reorder other items in this file; if
   you think one is wrong, leave it a note.
9. **New dependencies:** only if the item asks for them, and confirming that the package exists under
   that exact name.

## Definition of "done" (per item)

Test that fails before and passes after · area suite green + full suite green (**state the real
count**) · clean migrations · green build if you touched the interface · source-of-truth doc updated ·
journal · `[x]` box · **one** commit · **stop**.

**Say HOW you verified it**, not that it "should work".

---

## Backlog

<!--
  Ordered by dependencies. Each item: what to touch, which tests, and its commit message already
  written. If an item needs more than ~15 lines of spec, it is probably two items.
-->

### [ ] 1 · <item title>

<!-- Put the small, independent item first if there is one: it lands quickly and builds confidence in
     the rest of the loop. If an item fixes something already exploitable, it goes first by definition. -->

**<What has to be achieved, in one sentence.>**

- **<Concrete sub-point>:** <what to change, where>.
- **<Known trap>:** ⚠️ <what will go wrong if the agent doesn't know it: repo scar, infrastructure
  detail, order of operations>. This is the most valuable part of the whole item.

Acceptance criteria (each one → at least one test):

- WHEN <situation>, the system MUST <observable result>.
- WHEN <edge case or error>, the system MUST <result>.
- <What must NOT happen>: IF <situation>, the system MUST NOT <effect>.

Tests: <concrete cases, including the one that fails today>.

Doc: `<doc to update>`.

Commit: `<type>(<scope>): <message already written>`

---

### [ ] 2 · <title>

...

---

## Item closed without implementing (example of how to mark it)

<!--
  When you revalidate an item and its premise is dead, it is marked [x] WITH THE EXPLANATION. It is not
  deleted: the next session would propose it again. Like this:
-->

### [x] N · <title> — **CLOSED WITHOUT IMPLEMENTING**

**Do nothing in this item. Move on to the next one.**

Revalidated on <date>: <why its premise was false, and what the real cause turned out to be>.
<What was verified today and with what result.>

---

## Open topic this loop does NOT solve (do not try)

<!--
  What you will run into along the way and is not to be decided here. Without this section, the agent
  bumps into it and designs a solution on its own inside a PR that was about something else.
-->

**<Open question>** — <why it is out of scope>. **If you run into it, write it down, don't design
it.**
