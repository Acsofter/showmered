---
name: scar
description: "Turns a bug that just bit into repo memory: writes the scar (what it looked like · what it was · how to spot it) in the direction skill and, if possible, raises it to a contract test, a hook or a rule in the check script. Used right after closing a bug that cost time, or when the owner says 'this must never happen again' or 'let's not get bitten by this twice'."
argument-hint: "[which bug bit, in one sentence]"
---

# Scar · so the same bug does not bite twice

Scars are what gains the most value in the repo, and the section that **never** gets written if you leave
it for later. They are written **now**, while the detail is fresh.

Bug to turn into a scar: "$ARGUMENTS" (if empty, the last bug closed in this session; if none is clear,
ask which one).

## 1. Gather the facts (don't remember them: check them)

- **What it looked like** — the symptom and the first hypothesis (almost always false).
- **What it was** — the real cause, with `file:line` or the command that showed it.
- **How it was confirmed** — the red test, the log, the raw request.
- **How to spot it next time** — the question, grep or check that would have caught it in minutes.

If any of this is not confirmed, say so in the scar. A false scar is worse than none.

## 2. Move the scar up the ladder of guarantees

From weakest to strongest. **Get as high as you can:**

| Level | Where | Guarantee |
|-------|-------|-----------|
| 1. Text | `.claude/skills/direction/SKILL.md` §5 | The agent *may* read it |
| 2. Rule in a prompt | "Known trap ⚠️" in the `docs/prompt-*.md` item that comes near it | Whoever touches that area reads it |
| 3. Contract test | Test suite | Fails if it happens again |
| 4. Mechanical gate | `scripts/check.sh` or a hook in `.claude/hooks/` | Blocks it before it arrives |

Level 1 always. Then ask: **can a test or a grep be written that fails if it comes back?**
If so, write it (or package it as an item) and say so in the scar: *"Covered by `test_x`"*.

## 3. Write it

Format in `direction` §5 (max. 4 lines: if it does not fit, you do not understand the cause yet):

```
- **<Title that names the pattern, not the incident>.** It looked like <symptom/hypothesis>; it was <real cause>
  (`file:line`). → *How to spot it: <question or check>.* <Covered by: test/hook, if applicable>
```

If the pattern is **not from this project** but from any project, propose to the owner adding it to the
kit's `UNIVERSAL-SCARS.md` as well.

## 4. Close

Entry in `JOURNAL.md` (what was believed, what it was, how it was confirmed) and a
`docs(scar): <pattern>` commit, or together with the fix if it has not been committed yet.
