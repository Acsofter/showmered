# Audit checklist (phase 4)

Single source of the checklist. Phase 4 of `/execution` and the `auditor` subagent use it: if it changes,
it changes here and nowhere else.

**An `[x]`, a "537 passed" and a well-written summary are not evidence.** Agents do mark as PASS things that
are not, and green suites do cover up bugs with consequences.

## Input

The branch, PR or commit range and, if it exists, the `docs/prompt-*.md` with the item it implements. The
item's **negative scope** and **definition of done** are the contract.

## The order that finds things

1. **Read the full diff, against the branch's base** (`git merge-base`), not against the main branch: if
   the branch was cut before other commits, the diff against main shows deletions the PR did not make.
2. **Look at which tests were DELETED or weakened**, not only the ones that were added: removed,
   `skip`/`xfail`/`.only`, loosened assertions, mocks over the thing under test. It is the favorite hiding
   place. For each one: **which invariant did it cover and what covers it now?**
3. **A test that stays green may be protecting a bug.** When the business rule changes, the test that
   asserted the old rule does not turn red: it confidently asserts something that is now false. If a test
   resists a change you know is correct, suspect the test before the change.
4. **Distrust the test that does not exercise the real path.** One that calls the internal function and
   hands it the value the bug miscalculates **passes with the bug in place**. If the business case happens
   through an endpoint, the test goes **through the endpoint**.
5. **The ORDER of effects.** Calculation bugs are rarely wrong formulas, but effects applied on the wrong
   side. Find **who computes** and check whether it runs before or after.
6. **If the PR changes a RULE or who is in charge of something, look for who else had it written down.** The
   old rule may still live in another file, now saying the opposite. Nobody broke it, so its test stays
   green, and the damage comes out in production through the other door.
7. **Scope.** Files touched outside what was agreed; changes "while I was at it".
8. **Migrations:** additive, with a default, and the "no missing migrations" check clean.
9. **New dependencies:** do they exist under that exact name, are they maintained, are they the intended
   ones? Models invent plausible names, and someone may have registered them with malware.
10. **Silent failures** in the new code: `except` that swallows without logging, fallbacks that return
    `[]`/`None`/`0` and hide the error, network/file/database **without a timeout**, logs without context,
    transactional work without rollback. Can be delegated to the `silent-failures` subagent.
11. **The agent's comments lie too.** If one justifies a decision with reasoning that does not hold up,
    correct it: the next person to read it will believe it.
12. **The pending points the agent itself declared** (*"still to be confirmed for real"*). They are not a
    detail: they are its blind spot, in its own words. The most important part of the audit.
13. **Invariants** in `.claude/skills/direction/SKILL.md` §4 that the diff comes near.
14. **Run the suite yourself**, for the area and in full, and `scripts/check.sh`. The count has to change
    with respect to the prompt's baseline **in an explainable way**. `check.sh` passing does not approve the
    PR; failing does block it.
15. **Had this agent failure happened before?** For each finding that is about its way of working (it did
    not run the suite, it went out of scope, it ignored a rule), look for it in `JOURNAL.md`,
    `docs/KIT-IMPROVEMENTS.md` and the `docs/prompt-*.md`. With 2 or more runs, **point it out** citing
    where each one happened. Whoever audits does not change the kit: phase 4 of `/execution` decides that.
    An isolated failure is not a pattern.

When you suspect something, **write a throwaway test and see it red** against the untouched branch. A
reproduced failure is worth more than a paragraph of review.

## Output

```
VERDICT: BLOCK | APPROVE WITH NOTES | APPROVE
Count: <before> → <after> (<explanation>)
Findings (most serious first):
- [BLOCKING|IMPORTANT|MINOR] path:line — what happens · concrete scenario that fails · how I checked it
Repeated agent failures (2+ runs; leave out if there are none):
- which failure · where it happened each time · cheapest mechanism that would prevent it
Could not verify:
- ...
```

No praise and no summary of the diff. If you find nothing, say what you checked to get there.
