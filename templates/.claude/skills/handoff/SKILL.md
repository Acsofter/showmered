---
name: handoff
description: "Closes a session leaving the repo ready for the next one to start cold without losing anything: verified real state, journal up to date, uncommitted work resolved and a 5-line handover. Used before ending the day, when changing topic, or when the context goes past ~60% (better than compacting blindly). Runs by itself when the suggest-handoff hook warns of a long session, or when the owner says 'wrap up', 'let's leave it here' or 'we'll continue tomorrow'."
---

## 0. If you started by yourself (the owner did not ask for it)

A hook or your own judgment may start it. In that case, **nothing irreversible**:

- **Do not discard anything.** Experimental or doubtful work goes to a `wip/<topic>` branch, never in the
  bin.
- **Do not push, and do not delete branches or worktrees.** The owner decides that.
- **Only commit what is finished and verified.** If you are unsure about something, ask in the handover.
- If you were halfway through a step that cannot be interrupted, finish it first.

# Handoff · handing over to the next session

The next session does not have your memory. It only has the repo. Whatever is not written down here is
lost, and what gets lost the most is **the discarded hypotheses**, which are what avoids repeating work.

## 1. Real state (checked, not remembered)

Claude Code injects this when the skill is invoked (in another tool, run the commands yourself):

<!-- Portable injection block: Claude Code runs it with bash or PowerShell depending on the machine. No
     operators or redirections, and the last command always exits 0 (otherwise the skill aborts). -->
```!
git grep --untracked -n -e "^### \[ \]" -- "docs/prompt-*.md" ":(exclude)docs/prompt-EXAMPLE.md"
git grep --untracked -n -e "^ *- \[ \]" -- "docs/superpowers/plans/*.md"
git log --oneline -10
git worktree list
git status --short --branch
```

- Are there uncommitted changes? Open branches or worktrees that nobody is going to pick up?
- If you touched code in this session: run the area suite. Write down the **real count**.

## 2. Resolve what is left hanging

For each uncommitted change, one of three, explicitly:

- **Finished and verified** → commit.
- **Half done but coherent** → commit on a `wip/<topic>` branch, with the message saying what is missing.
- **Discarded experiment** → discard it, **but** the reason goes in the journal. (If you started by
  yourself, no: it goes to `wip/` and the owner decides.)

Never leave loose work on the main branch without saying so.

## 3. Journal

An entry that answers, in this order:

1. **What was done** (with commits).
2. **What was found to be false** or was discarded, and why. *The most valuable part.*
3. **What was left half done** and in exactly what state (branch, file, test failing on purpose).
4. **Concrete next step** — so concrete that a new session can start without asking.

If something changed that turns a doc into a lie (`docs/`, `AGENTS.md`, the test baseline), fix it now.
An outdated doc is worse than none: it lies with authority.

If a bug bit during the session, was the scar written? If not, `/scar` before going on.

## 4. Handover

End with 5 lines at most for the owner: where we left off, what is verified, what is not, and what the
first step of the next session is. Without repeating what is already in the journal.
