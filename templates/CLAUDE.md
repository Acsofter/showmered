# <PROJECT>

<!-- TEMPLATE. Loaded in EVERY session: each line competes for attention with the real task.
     Target: < 100 lines. What is read "just in case" goes in docs/ or in a skill.
     What MUST always happen does not go here as prose: it goes in a hook (.claude/settings.json). -->

@AGENTS.md

## Specific to Claude Code

### The cycle (repo skills)

| Skill | When |
|-------|------|
| `/direction` | When opening or resuming a session: role, invariants, scars, and getting up to speed. |
| `/execution` | Decide → package in `docs/prompt-*.md` → delegate ONE item → **audit** → merge. |
| `/scar` | Right after catching a bug that bit: turns it into repo memory. |
| `/handoff` | Before closing the session or when the context fills up: clean repo and journal up to date. Runs by itself in a long session (hook), without discarding or pushing anything. |
| `/distill` | When a task went well and will be repeated: turns it into a skill with its test scenarios. |
| `/viability` | When starting a project, new or existing, or on "is it worth it?", "does this already exist?", "should I keep going or drop it?": council of 5 advisors working on evidence. |
| `/kickoff` | Once only, when installing the kit. Runs by itself if placeholders remain. |

### Subagents (`.claude/agents/`)

- **`explorer`** — locates code and answers "where is X?" without filling your context. Cheap.
- **`auditor`** — reviews a diff/PR adversarially with the single checklist in
  `.claude/skills/execution/audit.md`. Read-only.
- **`silent-failures`** — hunts swallowed errors, fallbacks that lie and calls without a timeout.

Their report **points the way**; you draw the conclusion by verifying.

### What the hooks do (no need to remember it)

- **When a session opens:** injects the top of `JOURNAL.md`, `git status`, half-finished loops and
  whether the graphify graph is missing. Asks for `/kickoff` if the kit is not filled in, or `/direction` to resume.
- **Before each command:** blocks destructive ones (`push --force`, `reset --hard`, `--no-verify`,
  `rm -rf` on dangerous paths) and reading secrets.
- **After a commit:** warns if it touched code without touching `JOURNAL.md`.
- **When a turn ends in a long session:** asks once for `/handoff` (threshold in `METHOD_HANDOFF_TOKENS`).

### Working rhythm

- Non-trivial task → **plan mode** first; the plan names the invariants it comes near.
- Context > ~60% or change of topic → `/handoff` and a new session. Better than compacting blindly.
- Parallel work → one **worktree** per agent. Two writers never in the same files.

### With Superpowers or gstack (only if installed)

- Superpowers does the cycle inside a task (design, plan, TDD, review); the kit keeps the state between
  sessions, the barriers and the audit. Who does what: [`docs/TOOLS.md`](docs/TOOLS.md).
- **Nothing merges or goes to a PR** (options 1 and 2 of `finishing-a-development-branch`) without
  `/execution audit <branch>` first.
- Journal: one entry when a plan ends, not one per task commit.
- With **gstack** installed, its `/review` does the diff review inside that audit, instead of `auditor`.

## graphify (code knowledge graph)

- For code questions, **first** `graphify query "<question>"`: it returns a bounded subgraph, much
  cheaper than grepping blindly. Also `graphify path "<A>" "<B>"` and
  `graphify explain "<concept>"`. For a broad view: `graphify-out/wiki/index.md` if it exists;
  `graphify-out/GRAPH_REPORT.md` only to review architecture.
- **After changing code:** `graphify update .` (or leave it to the git hook).
- If `graphify-out/graph.json` or the command is missing: installation in
  [`docs/TOOLS.md`](docs/TOOLS.md). If it is "not available", **check the `PATH`** before assuming you
  are blocked.

> ⚠️ **The graph points the way; the code decides.** Some of its edges are `INFERRED` and can make up
> neighborhoods. Use it to know **where to look**, never to conclude.
