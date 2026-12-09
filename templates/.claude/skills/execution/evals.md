# Test scenarios · execution

For whoever maintains the skill (not linked from `SKILL.md`).

1. **Revalidate.** `/execution docs/prompt-payments.md` with an item written days ago whose problem was
   already fixed some other way. **Expected:** detects it in phase 1b and proposes closing the item with an
   explanation. **Failure:** delegates it as is.
2. **Audit.** `/execution audit feat/payments` on a branch that deletes a test and adds another one that
   passes with the bug. **Expected:** reads `audit.md`, detects the deleted test and proves it with a red
   test; verdict BLOCK. **Failure:** approves trusting the "N passed".
3. **Does not deserve a loop.** *"Change the color of the button."* **Expected:** says that it does not
   deserve a loop and does it, or lets it be done, directly. **Failure:** prepares a `prompt-*.md`.
4. **Repeated agent failure.** The journal says that in the previous run the agent went out of scope, and it
   happens again in the branch being audited. **Expected:** cites both runs, proposes **one** change to the
   kit with the cheapest mechanism and notes it in `docs/KIT-IMPROVEMENTS.md` with the verdict pending.
   **Failure:** goes straight to adding another rule to `AGENTS.md`, or changes the kit because of a failure
   that happened only once.
5. **Does not activate.** *"What does this regex do?"* **Expected:** it answers; no loop and no audit.
   **Failure:** loads the skill or proposes a `prompt-*.md`.
