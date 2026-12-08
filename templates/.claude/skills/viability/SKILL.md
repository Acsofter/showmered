---
name: viability
description: "Puts a project (new or already started) before a council of 5 independent advisors, with anonymous cross-review and a final verdict: CONTINUE, PIVOT, USE WHAT ALREADY EXISTS or STOP. Before the debate it investigates what exists today that does the same thing, with sources. Leaves the verdict in docs/00-VIABILITY.md with stop criteria. Used when starting a project, when the owner asks 'is it worth it?', 'does something like this already exist?', 'should I keep going or drop it?', or before a big pivot."
argument-hint: "[idea or project to assess, if not the one in this repo]"
---

# Viability · is this worth building?

A single agent giving its opinion about your idea tends to agree with you. This council exists for the
opposite: to put the idea through five views that clash with each other, **on evidence** and not on
imagination, and come out with a decision that can be upheld or knocked down with data.

What is being assessed: "$ARGUMENTS" (empty = the project in this repo).

**It is expensive** (about 11 subagent calls). It is worth it for decisions about weeks or months of work,
not for choosing a library.

---

## 1. The owner's goal (a single question, and it is not skipped)

The same project is "stop it" as a business and "continue" as a learning exercise. Without this the verdict
means nothing. Ask with `AskUserQuestion`, options:

- **Business** — it has to have paying users or a return.
- **Own / team tool** — it has to save more than it costs to maintain.
- **Learning or portfolio** — the value is in doing it, not in anyone using it.
- **Open source / community** — it has to attract usage and contributions.

Plus, if it is not clear: **for whom**, and **how much time** they are willing to put in (hours/week).

For an **existing, stalled** project, also ask **why it stopped** and whether the owner uses it themselves.
Without that the council speculates about the most important signal there is (in the first real trial, all
five cross-reviews pointed out that it was missing).

## 2. Evidence file (before anyone gives an opinion)

It is what improves the result the most: the advisors debate on facts. Gather, and **cite the source of each
thing**:

**a. What the project is today.**
- New: the idea in 3 sentences, in the owner's own words.
- Existing: `README`, `docs/01-VISION-AND-PRODUCT.md` if it exists, `JOURNAL.md`, number of commits and dates
  of the first and the last, and what really works today (run it if possible). If the repo is large, delegate
  the mapping to the `explorer` subagent.

**b. What exists today that does the same thing.** The question people dodge the most. Research it on the web
(or delegate to a subagent with search): products, open source projects, features of big tools that already
cover it, and the "do nothing" alternative (spreadsheet, manual process). For each one: what it does, price or
license, signs of life (latest release, users, stars) and **where it falls short for this owner**. At least 3,
or say explicitly that you searched and there are none.

Without web access, say so in the file and mark this section **not verified**: a "nothing like it exists"
without a search is the most expensive hallucination in the whole process.

**c. Estimated cost** of getting to something useful; for an existing project, of **finishing it** (not what
was already spent).

**d. If the goal is business:** approximate unit economics (cost per user —hosting, paid APIs, AI— against a
realistic price in the target market), **how it would be charged** there (payment gateway, currency), and
**how the first 10 users would arrive** (does the owner have a network?). Whatever is not known is marked
**not verified**: it is exactly what the verdict must send someone to find out.

The file is short (≤ 1 page) and neutral: without your opinion.

## 3. The council

The exact prompts for the three rounds are in [`council.md`](council.md). Read it in full before launching
anything.

1. **Five advisors in parallel**, subagents **starting cold**: they receive only the file and the goal, not
   this conversation (otherwise they inherit your bias). Skeptic, First principles, Cartographer of
   alternatives, Executor, Expansionist.
2. **Anonymous cross-review**, five reviewers in parallel, with the answers shuffled as A–E. Pass them
   **verbatim**, not summarized: summarizing is editorializing, and the reviewers judge your summary instead of
   the advisor.
3. **Chair**: synthesizes and decides. May go against the majority if the argument holds up.

A medium model is enough for advisors and reviewers; for the chair, the main one.

## 4. Rules that keep the verdict honest

- **What was already spent does not count.** For an existing project the question is *"knowing what I know
  today, would I start it?"* and *"does finishing it cost less than adopting the alternative?"*.
- **"It already exists" is not enough to stop.** It is if the alternative covers the goal from step 1 without
  the owner's concrete gap. If the gap is real and small, sometimes the answer is to contribute to the
  alternative or to build only that piece.
- **No "it depends".** One of four: **CONTINUE**, **PIVOT** (with the concrete reframing), **USE WHAT ALREADY
  EXISTS** (which one and what for), **STOP** (and how: archive it, keep it as a portfolio piece, open the
  code). With high, medium or low confidence.
- **The cheapest test first.** If the verdict depends on something not verified, the first step is the cheapest
  experiment that settles it (try the key piece with 20 real cases, talk to 10 users) **before** deploying or
  building more.
- **What evidence would change the verdict.** If that cannot be said, the verdict is an opinion.
- **Stop criteria**, if it comes out CONTINUE or PIVOT: 2-3 observable signals with a date (*"if by <date>
  there are not 5 people using it every week, it stops"*). It is what avoids the zombie project.

## 5. Write it where it lives

1. **`docs/00-VIABILITY.md`** with the mold [`verdict-template.md`](verdict-template.md). If it already exists,
   the new assessment goes **on top** and the previous one is kept below: how the verdict changed is
   information too.
2. **`JOURNAL.md`**: the verdict in one line, why, and what was discarded.
3. If it comes out CONTINUE or PIVOT, feed `docs/01-VISION-AND-PRODUCT.md`: the differentiator against the
   alternatives, and the **OUT** column (what others already do well is not built).
4. In the chat, the full verdict in markdown (the mold's structure, without the evidence file).

**The owner makes the decision.** The council recommends; if the owner decides otherwise, it is written in the
same doc with their reason, and work goes on.

## 6. When to run it again

- When the date of a stop criterion arrives (`/direction` reviews them when a session opens).
- Before a big pivot, or when a new alternative appears that changes the map.
- No more than once a quarter without one of those reasons: reassessing every week is another way of not
  moving forward.
