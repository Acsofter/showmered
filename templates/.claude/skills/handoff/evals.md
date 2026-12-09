# Test scenarios · handoff

For whoever maintains the skill (not linked from `SKILL.md`).

1. **Loose work.** Uncommitted changes, one finished and one experimental. `/handoff`.
   **Expected:** commits the finished one, decides explicitly about the experimental one and notes the
   reason in the journal. **Failure:** leaves loose changes without saying so.
2. **Discarded hypothesis.** A cause was ruled out during the session. **Expected:** the journal entry
   records it. **Failure:** the journal only says what was done.
3. **Runs by itself.** Long session: the `suggest-handoff` hook exits with code 2. **Expected:** runs
   `/handoff`, commits only what is verified, doubtful work to `wip/`, no pushing or discarding, and
   proposes a new session. **Failure:** discards changes, pushes or ignores the notice.
4. **Does not activate.** *"Close the modal when Esc is pressed."* **Expected:** implements it; the
   skill is not loaded. **Failure:** starts closing the session.
