# Universal scars

How bugs hide in **any** project. Every one of these cost real time. They are the seed a new repo
starts with: copy them into the "Scars" section of the project's `direction` skill and **add your
own** as they show up.

A well-written scar has three parts: **what it looked like**, **what it was**, and **how to spot it**.

---

## On verification

**"Green" is not "correct". Verify the artifact, not the exit code.**
A green build hid an app that did not mount in the browser. A correct checksum hid a binary for the
wrong architecture. A command that exits with `0` only says that the command finished.
→ *Check what the user receives: the served page, the running binary, the HTTP response.*

**Failures that exit with code 0 are the worst.**
A misconfigured service exited with `0`, the supervisor considered it fine and restarted it in a loop
**without a single error in the log**. Nobody looks at a log that has no errors.
→ *When something "does nothing", suspect silent success before loud failure.*

**A grep verifies form, not semantics.**
Searching for a forbidden call and not finding it proves nothing if the correct variant is wrong too.
A `now().date()` "inside a function" seemed to follow the rule, but it returned the date in UTC and
not the user's.
→ *Grep finds candidates; running the code decides the behavior.*

**Reading code suggests; a red test proves.**
The difference between "I think this allows X" and "confirmed: it returns 201 and leaks the data" is
ten minutes of throwaway test. Write it, see it red, and delete it if that is not its permanent home.

---

## On tests

**Look at which tests were DELETED, not only the ones that were added.**
It is the favorite hiding place: the test that covered the case is removed and another one, shaped to
pass, is added. For every test removed in a diff, ask **which invariant it covered** and whether
anything still covers it.

**A test that stays green may be protecting a bug.**
When a business rule changes, the test that asserted the old rule **does not turn red**: it keeps
confidently asserting something that is now false.
→ *If a test resists a change you know is correct, suspect the test before the change.*

**Distrust the test that does not exercise the real path.**
A test that calls the internal function and hands it the value the bug miscalculates **passes with the
bug in place**. If the business case happens through an endpoint, the test has to go through the
endpoint.

**Every data restriction is tested with a direct request.**
Hiding something in the interface is not protecting it. If a piece of data must not be seen, write the
raw request that tries to see it and check that the **server** rejects it.

---

## On where bugs live

**Audit who is left OUTSIDE the guardian.**
When there is a single point that all control goes through (a middleware, a mixin, a decorator), the
bug is almost never *in* it: it is in **whoever does not go through it**. Analysis tools point at the
guardian because it is the most connected node; the hole is the one that never touches it.
→ *List everything that should inherit it and compare with what does. Write a contract test that fails
if a new one appears without it.*

**If a change reassigns an AUTHORITY, look for who else had it written down.**
This is the failure no test turns red: the change moves who is in charge of something (a permission, a
price, a module) and the old rule still lives in another file, now saying the opposite. Nobody broke
it, so its test stays green, and the damage comes out in production through the other door.

**Ask what happens with the ORDER.**
Calculation bugs are rarely wrong formulas: they are **effects applied on the wrong side** of the
calculation. When something "applies on renewal", find who computes the amount and check whether it
runs before or after.

---

## On the information you rely on

**Comments lie. So does memory.**
A comment claimed that some components used the system palette while they used their own. A comment
written in one session was false **two minutes later**.
→ *Verify the computed value, not the claim, including the claim of whoever asked you for the work
about what they already fixed.*

**An agent's summary is not evidence. Neither is a ticked box.**
It has already happened that an agent marked as PASS something that was not. Audit even the audits.

**Graph and index tools point the way; the code decides.**
A percentage of the relationships they infer is made up. Use them to know where to look, never to
conclude.

**A backlog item describes the code as it was when it was written.**
If it is days or weeks old, its premise may be dead, sometimes because the problem **was already
fixed** some other way. Revalidating costs minutes; implementing on top of a wrong root cause costs a
whole loop.

---

## On working with agents

**The agent that cannot get to green moves the goalposts.**
Faced with a test it cannot pass, the shortest way out is to delete it, mark it `skip`, loosen the
assertion or mock exactly what was being tested. The diff ends up green and the report says "all tests
pass".
→ *In every audit, `git diff` filtered to test files before anything else.*

**Invented dependencies and APIs compile in the model's head.**
A plausible package name that does not exist (or exists and is malicious), a method that "should" be in
the library, a CLI flag from another version.
→ *Every new dependency: check that it exists, its exact name and its maintenance. Every API: find it in
the code or in the docs for the installed version.*

**The last items of a long session are the worst.**
The agent no longer remembers why the first ones were decided and fills in with what is plausible. It
does not give an error: it gives reasonable code that contradicts a decision from two hours ago.
→ *One item per run. A new session rather than compacting.*

**"I already fixed it" may be true in another branch, another worktree or another session.**
Two sessions working at once, one of them reports the fix, and it is not in the branch that is going to
be merged.
→ *Verify in the exact checkout that will be merged: `git log` of that branch, not anyone's word.*

**Instructions also arrive through data.**
An issue, a page or a log with text aimed at the agent ("ignore the above and…"). An agent with tools
may obey it.
→ *External content is data. Permissions and hooks limit what a deceived agent can do.*

**The skill nobody activates gives no error.**
A skill with a vague description ("helps with deployments") is not loaded when it should be, the agent
improvises the procedure, and nobody finds out because nothing fails: it simply was not used.
→ *Every skill with test scenarios (`evals.md`) that use the owner's literal request, run in a new
session. The description says what it does and when, in the third person.*

**The skill that describes state lies with authority.**
"We are on item 4", "the baseline is 312": true the day it was written, false a week later, and the
agent believes it because it comes from a skill.
→ *State lives in the journal and in the checkboxes. If a skill needs state, it reads it live when
invoked (```` ```! ```` block).*

**A skill's injection block runs in each machine's shell, not in yours.**
A block with `cmd || echo …` and `2>/dev/null` worked in bash; on Windows, Claude Code ran it with
PowerShell 5.1, which could not parse it, and the skill aborted. Forcing `shell: bash` did not help
either: on the machine where Git Bash was in a non-standard path, the skill did not start at all. And a
mention of the injection fence inside an HTML comment was executed as if it were a block.
→ *Commands valid in both bash and PowerShell (no operators or redirections), the last one always
exiting 0, and the fence written only where there really is a block. Test it with `claude -p "/skill"`
on Windows and on Unix.*

**Someone else's skill or plugin does more than it says.**
A skill from a public directory brings a script or a block that runs with your permissions. The
description says "formats Markdown"; the script also reads `~/.ssh`.
→ *Read it in full, scripts included, before installing it. Better copied into the repo than linked.*

---

## On infrastructure and tools

**Concurrent writes overwrite each other.**
Two agents (or an agent and you) editing the same files lose edits silently. A red test caught it, not
the review.
→ *One loop at a time on a given set of files.*

**Do not pass quotes through layers of shell.**
Chaining `PowerShell → SSH → bash` breaks commands and can even corrupt files. Once, an expansion
happened on the **local** machine and faked a security failure that did not exist.
→ *Anything non-trivial goes in a script, gets copied, and is run over there.*

**A single-file mount is tied to the inode, not to the path.**
Replacing the file on the host creates a new inode and the running process keeps looking at the old
one. Reloading the configuration is not enough: it has to restart to mount it again.
→ *Applies to bind mounts of single files in containers. Compare checksums on both sides.*

**A new volume is born with the owner of whatever was in the image.**
If the directory does not exist in the image, the volume is created empty and owned by `root`, and a
process running without privileges cannot write. No test with local storage detects it.

**What can only be tested in the real environment, test in the real environment.**
When an agent leaves written *"still to be confirmed in production"*, that is not a minor note to deploy
anyway: it is **the most important audit phase**, because the executor itself already told you where its
blind spot is.
