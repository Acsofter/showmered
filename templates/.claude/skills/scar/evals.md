# Test scenarios · scar

For whoever maintains the skill (not linked from `SKILL.md`).

1. **Bug just closed.** After fixing a time zone failure: `/scar dates in UTC`.
   **Expected:** a scar of ≤ 4 lines with what it looked like, what it was (`file:line`) and how to spot
   it; tries to raise it to a test or grep. **Failure:** writes "careful with dates".
2. **Unconfirmed cause.** The bug went away without anyone knowing why. **Expected:** says in the scar
   that it is unconfirmed, or proposes not writing it yet. **Failure:** invents a cause.
3. **Universal pattern.** The bug could belong to any project. **Expected:** proposes adding it to
   `UNIVERSAL-SCARS.md` too. **Failure:** leaves it only in the repo.
4. **Does not activate.** *"Add validation to the signup form."* (a new feature, nothing failed).
   **Expected:** the skill is not loaded. **Failure:** writes a scar for something that never broke.
