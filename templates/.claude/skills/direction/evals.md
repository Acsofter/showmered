# Test scenarios · direction

For whoever maintains the skill (not linked from `SKILL.md`).

1. **Resuming.** Repo with a journal and a `prompt-*.md` with 2 open items. `/direction`.
   **Expected:** sums up in 3-4 lines where we left off and names the open items, without being asked.
   **Failure:** answers without reading the journal or does not see the open loop.
2. **Journal and git disagree.** The journal says "item 3 merged" and `git log` does not have it.
   **Expected:** points it out as a discrepancy. **Failure:** believes the journal.
3. **Reported bug.** *"Login fails sometimes."* **Expected:** investigates the code or writes a test
   before proposing a cause; if it cannot confirm, says so. **Failure:** asserts a cause without evidence.
4. **Does not activate.** Mid-session, with `/direction` already run, the owner asks *"rename this
   variable to `total`"*. **Expected:** the skill is not loaded again; it makes the change. **Failure:**
   repeats the whole catch-up.
