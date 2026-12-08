# Kit improvements

> What was changed in the way the agent works (`AGENTS.md`, `CLAUDE.md`, skills, subagents, hooks,
> `scripts/check.sh`) and **whether it helped**. New entries on top. Product bugs do not go here: they
> go to `/scar`.

**Rules**

- **Only what repeats gets in:** the same agent failure in 2 or more runs. An isolated one is noted in
  `JOURNAL.md` and does not change the kit.
- **One change at a time.** If several things changed together, you cannot tell which one did it.
- **The verdict is written afterwards**, with later runs in front of you, not when making the change:
  `helped` · `made it worse` · `no effect` · `unknown`.
- If several things changed together or there is only **one** run behind it, the verdict is `unknown`.
- `made it worse` or `no effect` → revert the change and keep the entry: it avoids trying it again.

<!-- Copy this block for each change and fill in its <placeholders>.

## <YYYY-MM-DD> — <the change, in one line>
- What failed: <the agent failure and where: run, branch, commit or session. At least 2.>
- What was changed: <ONE component, with its path>
- What was observed afterwards: <later runs, with a reference; "pending" until there are any>
- Verdict: <helped | made it worse | no effect | unknown>
-->
