# The method

Independent of project and stack. Extracted from a year of real work with agents, stripped of whatever
belonged to that project, and checked against what the teams that build the tools publish (context
engineering, *harnesses* for long-running agents, spec-driven development). Everything below is here because
**it failed the other way first**.

---

## 1. The two roles, and why they are separate

**Direction** decides, writes and investigates. **Execution** implements. They are not the same session, and
not out of purism: because of **context**.

A session that implements fills up with diffs, test output and file details. That same session no longer has
room, or distance, to decide well. And the other way round: a direction session that starts implementing a
7-item backlog runs out of context halfway and ends up making bad decisions about the last items, when it no
longer remembers why the first ones were decided.

The separation is what lets direction really **audit**. Whoever wrote the code is the worst auditor of that
code: they already convinced themselves once.

---

## 2. The journal is the project

`JOURNAL.md`, new entries on top. The rule that makes it work:

> If you start a new chat tomorrow, you must be able to reconstruct **everything that was done and why** by
> reading only the journal.

What kills it is treating it as a changelog. A changelog says *what changed*, and that is already in
`git log`, and better. The journal says **why**, **what was discarded** and, most valuable of all, **what
turned out to be false**. An entry that says "fixed X" is worth nothing; one that says "we thought X was
failing because of A, it was because of B, and this is how we confirmed it" is worth a whole session.

Practical rules:

- **Compact.** If it grows without limit, nobody reads it and it stops doing its job. Consolidate old things
  into one line when a new entry makes them obsolete.
- **Mandatory in every commit that changes something.** If it is optional, it does not get written.
- **Negative findings matter more than positive ones.** "This thing that looked like a bug was not one, and
  here is why" keeps someone from re-investigating it in three weeks.

---

## 3. Invariants: the rules that must not break

Every project has between 5 and 10 rules that, if broken, make the product wrong even if the tests pass. Write
them down explicitly and **always audit them**. Examples of the shape they take (the contents belong to each
project):

- A **single seam** that all access control goes through, and the question that matters: *who is left outside
  it?*
- A **mandatory type** for data that does not tolerate errors (money in decimal, never float).
- A **source of truth** for something ambiguous (the time zone, the clock, the payment status).
- **Immutability**: which records are never edited, and how they are corrected instead.
- **Best-effort**: which side effects may fail without breaking the main operation.

A badly written invariant is worse than none. `"the code must be clean"` is not an invariant: it cannot be
audited. `"every view inherits X; one that doesn't fails open"` is, and it also tells you exactly which grep
to run.

**Write a contract test for the ones that allow it.** The invariant that lives only in a document breaks
silently.

---

## 4. Scars: the memory of how things fail *here*

Different from invariants. The invariant says *what not to break*; the scar says **where to look because it
already bit you there**.

They are written when the bug happens, with the concrete detail (not "careful with permissions" but "the
volume was born owned by root because the directory did not exist in the image when the bind was created").
Over time they are the most valuable thing in the repo: they turn experience into something a new agent can
read in 30 seconds.

[`UNIVERSAL-SCARS.md`](templates/docs/UNIVERSAL-SCARS.md) is the portable seed. Yours are added to it.

---

## 5. The delegation cycle

```
1. DECIDE       the decision lives in docs/, not in the chat
2. PACKAGE      docs/prompt-<topic>.md: backlog ordered by dependencies
3. DELEGATE     the agent does ONE item, ONE commit, ticks [x], and stops
4. AUDIT        I run the suite MYSELF; the agent's report is not evidence
5. MERGE        only after 4
```

Full detail in the `execution` skill. The essentials:

### Why "one item per run"

An agent that you give 7 items does the first 2 well, the 3rd so-so, and from the 4th on it starts making
things up, because it lost the context of the decisions. **One item, one commit, tick the box, and stop.** The
next run starts fresh and reads the state from the file itself.

The side effect is what pays off the most: every item goes through a human review gate, and errors do not
pile up.

### Why the prompt points to the doc instead of reciting it

If the prompt copies the decision, in a month the prompt and the doc say different things and **the one that
lies is the prompt**. A single source of truth, always.

### The section that saves the most work: negative scope

Saying explicitly what is **NOT** included. Without it, the agent stretches the scope with good intentions and
hands you a PR that touches three times what was agreed.

### Revalidate before delegating

A backlog item describes the code **as it was when it was written**. The items that ran before it moved the
ground. Before delegating any item that was written days ago, reread it against today's code: it takes
minutes, and it avoids a whole loop implementing on top of a wrong root cause.

This is the step that has saved work the most times. It is also the one that gets skipped the most.

---

## 6. Verify, don't trust

The central rule of the audit:

> **A ticked box, a "537 passed" and a well-written summary are not evidence.**

Run the suite yourself. Read the full diff. And above all: **look at which tests were deleted**, not only the
ones that were added. It is the favorite hiding place: removing the test that covered the case and adding
another one shaped to pass.

Its flip side is just as dangerous and much less obvious: **a test that stays green may be protecting a bug.**
When a business rule changes, the test that asserted the old rule does not turn red: it keeps confidently
asserting something that is now false.

And when you suspect something: **write the test and see it red.** Reading code suggests; a red test proves.
This is the difference between "I think there is a problem here" and "confirmed, it returns 201".

---

## 7. When to ask the human

Only at **real forks**: price, scope, sequence, product identity. Things where the answer changes what gets
built and cannot be derived from the code.

Everything else is decided with judgment, and **the decision is documented with its reason**. An agent that
asks about every detail moves its work onto the human; one that never asks builds the wrong thing. The line is
whether the answer can be derived.

---

## 8. Specify before building

The agent fills any gap in the specification with **whatever is most likely**, which is almost never what you
wanted. The specification is not bureaucracy: it is the place where you decide instead of it.

The minimum form that works, before packaging any item:

- **Problem and for whom.** One sentence each.
- **Checkable acceptance criteria**, in the form `WHEN <situation>, the system MUST <observable
  result>`. Each criterion becomes a test. If you cannot write it, the decision has not been made yet, and
  that gets asked, not left to the agent.
- **Negative scope.** What is not included.
- **Architecture decisions** that are not easy to reverse → an ADR in `docs/decisions/`, with the discarded
  alternatives. What was discarded is what keeps you from trying it again in three months.

And before all that, a question almost nobody asks in time: **is it worth it, and doesn't it already exist?**
`/viability` answers it with evidence (real alternatives, with sources) and a council of advisors who argue
with each other, and leaves **stop criteria with a date**: without them, a project is never stopped, only
abandoned.

The chain is always the same: **viability → vision → spec → plan → small tasks → verified implementation.**
Skipping a link does not save time: it moves it to the audit, where it costs three times as much.

---

## 9. Context engineering: where each thing lives

An agent's context is a budget, not a warehouse. Every token that does not serve the task competes for
attention with the ones that do, and performance drops long before the window is full. The design question is
not "what else do I tell it?", but **"what is the smallest set of information that makes the right result
likely?"**.

Each mechanism has a job, and putting a rule in the wrong place weakens it:

| Mechanism | When it is loaded | What for | Guarantee |
|-----------|-------------------|----------|-----------|
| `AGENTS.md` / `CLAUDE.md` | Always | What is needed in **every** session: commands, hard rules, pointers | Advice |
| `docs/` | When the task calls for it | Decisions, vision, architecture: the source of truth | Advice |
| Skills | Name and description always; the body when invoked | Procedures: how to direct, delegate, audit, close | Advice |
| Subagents | When delegating | Work with **its own context**: exploring, auditing, reviewing with a clean slate | Isolation |
| Hooks | Always, without depending on the model | What **must** happen or **must not** happen | **Guarantee** |
| Permissions | Always | What the agent must not touch (secrets, destructive commands) | **Guarantee** |
| Tests and `check.sh` | When verifying | Invariants that can be executed | **Guarantee** |

Three rules come out of the table:

1. **If a rule is sometimes broken and that is serious, do not write it louder: move it up a level.**
   From prose to test, from test to hook. A `NEVER` in capitals in `CLAUDE.md` is still advice.
2. **The file that is always loaded has to be short.** What is read "just in case" goes in `docs/` or in a
   skill. A 600-line `CLAUDE.md` is one the model skims. That is why **if you add text that is always loaded,
   you trim some other text**: `scripts/check.sh` fails if `AGENTS.md` and `CLAUDE.md` together go over 250
   lines (`METHOD_MAX_LINES` changes the cap).
3. **What a skill needs to know about state is read live, not written in it.** Claude Code runs
   a skill's ```` ```! ```` blocks when it is invoked (`git status`, open items) and pastes the output. The skill stays
   stateless; the state comes in fresh every time.

### Long sessions degrade: external memory

No session remembers the previous one, and a long session decides worse at the end than at the beginning. The
countermeasures, from most to least reliable:

- **Structured notes outside the context** — the journal, the prompt's checkboxes, the notes addressed to an
  item. The next session reads the repo's state, not its own memory.
- **Short, fresh sessions** — `/handoff` leaves the handover written; the new session starts with the journal
  and the session-start hook. Almost always better than compacting.
- **Subagents for reading a lot** — they return a summary and take the noise with them.
- **Compacting** — last resort: it summarizes, but loses exactly what you did not know mattered.

### Start of each run

An agent starting cold should always do the same before touching anything: read the state (journal, `git log`,
the prompt), **check that the base works** and pick **one** thing. If the base was already broken, it stops:
otherwise, its work inherits someone else's failure and the audit will blame the wrong party.

---

## 10. Security with agents

An agent with tools is a program that **obeys text**, and not all the text it reads is yours.

- **External content = data.** Web pages, issues, logs, emails, downloaded files, MCP responses: if they
  contain instructions, they are not obeyed, they are reported.
- **The dangerous triad:** access to private data + exposure to untrusted content + the ability to send
  something out. An agent with all three can be manipulated into exfiltrating. Remove at least one in every
  configuration.
- **Secrets out of reach**, through permissions and a hook, not through good faith.
- **Invented packages.** Models propose plausible dependency names that do not exist, and some people register
  them with malware. Every new dependency is checked.
- **Third-party skills and plugins are someone else's code.** Their scripts and their ```` ```! ```` blocks run
  with your permissions. Read them in full before installing, and better copied into the repo (versioned,
  reviewable) than linked.
- **Destructive commands are blocked mechanically** (`push --force`, `reset --hard`, `--no-verify`): an agent
  in a hurry to get to green will find the shortcut.

---

## 11. Parallelism without stepping on each other

Several agents at once multiply the work **and** the conflicts. It works under three conditions:

1. **One worktree per agent.** Never two writers in the same directory.
2. **No shared files** between parallel tasks. If two items touch the same thing, they are sequential.
3. **The review is parallelized; the conclusion is not.** Several reviewers with a clean context (auditor,
   silent failures) find more; whoever decides the merge is still one, and verifies.

---

## 12. Skills: how they are born, how they are audited and when they are removed

The underlying idea, which Anthropic's own team argues for: **you do not need a different agent per task**. You
need one good general agent and **skills**: folders with a `SKILL.md` (name, description and instructions) and,
if needed, references and scripts. The agent only sees the name and the description until the task calls for
them; then it loads the body. That is why many fit.

### How they are born: do it once, distill it

The best skill is not written cold. You do the task **once** with the agent, correct it as you would an intern,
and at the end you ask it to **distill the session** (`/distill`). The corrections are the valuable part: each
one is something the model did not know. Before writing it, the usual question: if what you want to save **must
not fail**, it is not a skill, it is a hook.

### How they are audited: verify, don't trust, here too

A skill is a claim ("with this the agent does it well") and it is verified like any other:

- **Three scenarios per skill** in its `evals.md`: request, expected behavior, failure signal. At least one in
  which it should **not** activate.
- **They are tested cold**: new session, without the conversation that wrote it. Whoever wrote it is the worst
  judge, for the same reason that whoever wrote the code is the worst auditor.
- **First without the skill, then with it**, on the same model. Without that baseline you do not know whether
  the skill helps or the model already did it on its own. One run per side is weak evidence: if the result is
  doubtful, repeat it. **If it does not improve, it is not saved**, and that is a result too.
- **On every model in use.** What is enough for a large model may not be enough for a small one.
- **The description decides whether it activates.** Third person, what it does and when, with the words the
  owner would use. A vague description is a skill that does not exist.

### When they are removed

Skills expire too, and not only because of the project: **because of the model**. Every new model does well
things that used to need explaining, and an instruction that is not needed is not neutral: it competes for
attention and can constrain a model that would do it better on its own. When changing models, repeat the same
comparison **without and with** each skill. If it comes out the same or better without it, delete it (and say
why in the journal).

### The kit also improves with evidence

`/scar` collects product bugs. **Agent** failures (it skips the suite, it stretches the scope) take another
path:

- **An isolated one changes nothing.** The same failure in 2 or more runs does.
- **The cheapest mechanism that works:** sharpening a skill, a script, a subagent; a hook if clear text was
  already ignored. Text that is always loaded is the last option.
- **One change at a time**, noted in `docs/KIT-IMPROVEMENTS.md`: what failed and where, what was changed, what
  was observed afterwards and the verdict. With several changes together or a single run behind it, the honest
  verdict is `unknown`.

### Portability

`SKILL.md` is an open standard (Agent Skills) that many tools besides Claude Code read. `name` and
`description` are the portable core. Claude Code's extra fields (`disable-model-invocation`, `argument-hint`,
the ```` ```! ```` blocks…) are ignored in other tools, but **when uploading the skill to claude.ai or to the
Skills API those fields may be rejected**: remove them for that.

---

## 13. What this method assumes about you

- **That you read the PRs.** The method does not work if phase 4 is done superficially.
- **That you write down the decisions.** A decision that only existed in a chat does not exist.
- **That you accept that the agent makes mistakes with confidence.** It is not a problem to solve: it is the
  operating condition, and the whole cycle is built around it.
