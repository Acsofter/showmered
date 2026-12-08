---
name: <lowercase-name-with-hyphens>
description: "<What it does, in the third person and with concrete verbs>. Used when <situation>, or when the owner says '<literal phrase they would use>'."
# Optional Claude Code fields (delete the ones that don't apply):
# disable-model-invocation: true      # it has effects: only the owner runs it
# argument-hint: "[<argument>]"       # and use $ARGUMENTS in the body
---

<!-- /distill mold. Body < 500 lines. No project state. Delete this comment. -->

# <Title> · <what it achieves>

<1-2 sentences: why it exists and what goes wrong without it.>

## Before starting

<!-- Optional: live repo state. It runs in bash or PowerShell depending on the machine: no operators or
     redirections, and the last command must exit 0 or the skill aborts. Remove the block if not needed. -->
```!
git status --short --branch
```

## Steps

1. <Step, with the exact command if it is fragile.> **Verify:** <what must come out>.
2. <Step.> Only go on if <condition>; otherwise, go back to 1.
3. ...

## Rules that come from corrections

<!-- Each one came from a correction by the owner. Format: X, not Y, because Z. -->
- <X>, not <Y>, because <Z>.

## Example

**Input:** <real, trimmed>
**Output:** <real, trimmed>

## What it does NOT do

- <negative scope: what looks like part of this and is not>.
