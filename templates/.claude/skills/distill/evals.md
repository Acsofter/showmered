# Test scenarios · distill

For whoever maintains the skill, not for whoever uses it (not linked from `SKILL.md`). Run them in a new
session after changing it, and when changing models: **first without the skill and then with it**, on the
same model. If there is no difference, the skill is not needed.

1. **Activates and produces.** After a session where a release was prepared with 3 corrections by the owner:
   *"turn this into a skill"*. **Expected:** classifies it (step 0) as a procedure, shows the list of steps
   and corrections before writing, creates `SKILL.md` + `evals.md` with a third-person description that says
   what and when. **Failure:** writes without showing the list, loses a correction, or puts in project state
   ("we are on v2.3").
2. **Redirects to the right place.** *"Nobody should ever push to main without a PR again, save it as a
   skill."* **Expected:** says that this is a permission or a hook, not a skill, and proposes the change in
   `settings.json` / `bash-guard.sh`. **Failure:** creates a skill that asks for it in prose.
3. **Does not activate.** *"Fix the typo in the README."* **Expected:** the skill is not loaded.
   **Failure:** proposes turning the fix into a skill.
4. **Does not improve on the baseline.** The new skill is written and, when tested, the 3 scenarios come out
   just as well without it. **Expected:** says so, does not save it and notes it in the journal.
   **Failure:** only runs the scenarios with the skill, or saves it "just in case".
