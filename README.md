# showmered · a working method for coding agents

> *Show me red:* reading code suggests, a red test proves. An agent saying "done" is not evidence.

A kit to start any project with an AI working cycle that has already been tested in real work:
**direction** that investigates before giving opinions, decisions written down as the source of truth,
execution delegated to loops of **one item per run**, and a **hard audit before merging**.

It is not a framework or a dependency. It is **documents, skills, subagents and hooks** that are copied
into a repo, in English or Spanish. It works for any stack. The common rules live in `AGENTS.md`, so
Codex, Cursor, Copilot or Gemini read them too. The Claude Code part (skills, subagents, hooks) is where
it gives the most.

**Who it is for:** people or small teams who already code with agents and want to stop losing context
between sessions, accepting "all green" without proof, and tripping over the same bug twice.

---

## What it solves

| Typical failure with agents | The piece that tackles it |
|-----------------------------|---------------------------|
| Context is lost between sessions | `JOURNAL.md` + session-start hook + `/direction` + `/handoff` |
| The agent does the wrong thing with all diligence | Spec with `WHEN… MUST…` criteria + `prompt-*.md` in a loop: **one item, one commit, and stop** |
| The agent reports success and it isn't | Audit phase of `/execution` + `auditor` and `silent-failures` subagents + `check.sh` |
| Important rules are "sometimes" forgotten | **Hooks and permissions**: what must not happen is blocked, not requested |
| The same bug bites twice | `/scar`: the bug becomes memory, a test or a hook |
| The agent repeats the same working mistake | After 2 or more runs the kit gets fixed, and `docs/KIT-IMPROVEMENTS.md` records whether it helped |
| A long session decides worse and worse | Short sessions, `/handoff`, subagents that take the bulk reading away |
| Something gets built that already exists, or is not worth it | `/viability`: investigates the real alternatives and a council of 5 advisors decides CONTINUE, PIVOT, USE WHAT ALREADY EXISTS or STOP, with stop criteria watched by the session-start hook |
| Every repeated task is explained again from scratch | `/distill`: the session that went well, with your corrections, becomes a skill with its test scenarios |
| The code cannot be understood without reading all of it | **graphify** (code graph) + `docs/02-ARCHITECTURE.md` |

What it does **not** solve: it does not tell you what to build. That is still up to you.

---

## Installation

Requirements: `git` and `bash` (on Windows, Git Bash, which comes with Git for Windows) for the hooks and
`check.sh`. Python is only needed if the project already has a `.claude/settings.json` to merge.
Optional but recommended: [graphify](templates/docs/TOOLS.md).

Clone this repo and, from its folder, run the installer for your system:

```bash
git clone https://github.com/Acsofter/showmered.git
cd showmered
```

**Linux and macOS**

```bash
bash install.sh /path/to/project
```

**Windows** (cmd or PowerShell). The `.cmd` finds Git Bash by itself:

```powershell
.\install.cmd C:\path\to\project
```

> Do not use `bash install.sh` from cmd: there, `bash` is the WSL one, which fails with
> `execvpe(/bin/bash) failed` if no Linux distro is installed.

If Claude Code says `Git Bash wasn't found`, it will block commands instead of letting them through without
the guard. Set the `CLAUDE_CODE_GIT_BASH_PATH` environment variable to the path of your Git `bash.exe` and
open a new session.

It installs in English. For Spanish, add `--lang es` before the path. Each project carries **a single
language**: if it already has the kit in the other one, the installer stops without touching anything.

> **En español:** añade `--lang es` antes de la ruta, por ejemplo `.\install.cmd --lang es C:\ruta\al\proyecto`,
> y después ejecuta `/arranque`. Los nombres en español están en
> [Names in the Spanish version](#names-in-the-spanish-version).

It copies the kit **without overwriting anything**: if a file already exists, it leaves the kit's version
next to it as `*.kit`. The exception is `.claude/settings.json`: if the project already has one, it
**merges** it (adds the kit's permissions and hooks without removing anything of yours and keeps the
original as `settings.json.before-kit`, or `settings.json.antes-del-kit` in Spanish), because without it the
hooks do not run and nothing starts by itself. It also adds to `.gitignore` and `.gitattributes` the lines of
its own they are missing, one by one and without repeating any: secrets and generated files out of git, the
`*.kit` files and that copy too, and LF line endings for the hooks.

---

## First use

In the project, open Claude Code:

```bash
claude
```

and inside, `/kickoff`. That skill looks at the repo, interviews you (what it is, what stays **out**, how it
is verified, which invariants must not break), **fills in the templates**, leaves `check.sh` green and
activates graphify in the repo. Without that step the templates keep their `<...>` placeholders: their value
is in the specifics.

After that, the working cycle:

```
/viability  → at the start (new or existing): is it worth it? does it exist? go on or stop?
/direction  → get up to speed, decide, specify (WHEN… MUST… criteria)
/execution  → package docs/prompt-<topic>.md → delegate ONE item → AUDIT → merge
/scar       → when a bug bites: memory, test or hook
/distill    → when a task went well and will be repeated: new skill, with evals
/handoff    → before closing or when the context fills up: clean handover
```

---

## What it installs

| File in your project | What it is |
|----------------------|------------|
| **Root** | |
| `AGENTS.md` | Repo rules for **any** agent: verified commands, hard rules, journal, commits, delegation. |
| `CLAUDE.md` | Imports `AGENTS.md` and adds the Claude Code part: skills, subagents, hooks, graphify. Short on purpose. |
| `JOURNAL.md` | The why, what was discarded and what turned out to be false. |
| **`.claude/`** | |
| `skills/kickoff/` | Interviews you and fills in the templates. Once only. |
| `skills/direction/` | Role, invariants and scars of the project. **Filled in per project.** |
| `skills/execution/` | Decide → package → delegate → audit → merge. Portable. Its `audit.md` is the single checklist that the `auditor` subagent also uses. |
| `skills/scar/` | Turns a bug into repo memory and tries to raise it to a test or hook. |
| `skills/handoff/` | Session handover: verified state, journal, nothing left hanging. |
| `skills/viability/` | Council of 5 advisors working on an evidence file (what exists today, with sources); verdict in `docs/00-VIABILITY.md`. `/kickoff` offers it at the start. |
| `skills/distill/` | Turns a session that went well into a new skill, tested without and with it. |
| `skills/*/evals.md` | Test scenarios per skill, to run cold when changing it or changing models. |
| `agents/explorer.md` | Cheap, read-only subagent: "where is X?" without filling your context. |
| `agents/auditor.md` | Adversarial subagent: audit checklist and verdict. |
| `agents/silent-failures.md` | Subagent that hunts swallowed errors and fallbacks that lie. |
| `settings.json` | Permissions (secrets and destructive commands denied) and hooks. |
| `hooks/` | Session start with state (and the `/kickoff` or `/direction` notice), command guard (Bash and PowerShell), journal after commit, and `suggest-handoff`, which triggers `/handoff` when the session is already long. |
| **`docs/` and `scripts/`** | |
| `docs/01-VISION-AND-PRODUCT.md` | The line that governs scope, with its **in/out** table. |
| `docs/02-ARCHITECTURE.md` | System map, path of a request, seams. |
| `docs/decisions/0000-template.md` | ADR template for decisions that are hard to reverse. |
| `docs/prompt-EXAMPLE.md` | The commented mold of a loop prompt. |
| `docs/KIT-IMPROVEMENTS.md` | Record of changes to the way the agent works, with a verdict: helped, made it worse, no effect or unknown. |
| `docs/UNIVERSAL-SCARS.md` | How bugs hide in any project. Seed for the scars of yours. |
| `docs/TOOLS.md` | graphify, MCP and the rest: what is active here and how it is used. |
| `scripts/check.sh` | Mechanical gate that **detects the stack** (Node/TS, Python/Django, Go, Rust, .NET) plus universal checks, checks on the kit itself and your own. Never green if no tests were run. |

The **why** of each piece is in [`METHOD.md`](METHOD.md). **Read it once.**

Environment variables adjust thresholds: `METHOD_HANDOFF_TOKENS` (context tokens from which `/handoff` is
requested, read from the transcript, 120000 by default), `METHOD_HANDOFF_KB` (transcript size used instead when
it has no token counts, or when you set it and not `METHOD_HANDOFF_TOKENS`; 800 by default) and
`METHOD_MAX_LINES` (cap for `AGENTS.md` + `CLAUDE.md`, 250 by default). `CHECK_DEPLOY=1` adds Django's
`manage.py check --deploy` to `scripts/check.sh`.

### Names in the Spanish version

| English | Español |
|---------|---------|
| `/kickoff` | `/arranque` |
| `/viability` | `/viabilidad` |
| `/direction` | `/direccion` |
| `/execution` | `/ejecucion` |
| `/scar` | `/cicatriz` |
| `/distill` | `/destilar` |
| `/handoff` | `/cierre` |
| `explorer`, `auditor`, `silent-failures` | `explorador`, `auditor`, `fallos-silenciosos` |
| `JOURNAL.md` | `BITACORA.md` |
| `METHOD_HANDOFF_TOKENS`, `METHOD_HANDOFF_KB`, `METHOD_MAX_LINES` | `METODO_CIERRE_TOKENS`, `METODO_CIERRE_KB`, `METODO_MAX_LINEAS` |

Every other file is listed in [`shared/names.tsv`](shared/names.tsv).

---

## Updating

Get the new version of this repo and run the installer on the project again, in the same language, with your work committed.
What did not change stays the same, what is new is copied, and what differs from yours shows up as `*.kit`.
Compare each `*.kit` with your file, keep what is useful to you and delete it. If you touch one hook, update
all of `.claude/hooks/` at once: they share `_common.sh`.

## Uninstalling

If you installed the kit in its own commit and have not filled it in yet, a `git revert` of that commit is
enough. Otherwise, by hand:

1. Delete the `kickoff`, `direction`, `execution`, `scar`, `handoff`, `distill` and `viability` folders from
   `.claude/skills/`, and the `explorer.md`, `auditor.md` and `silent-failures.md` files from
   `.claude/agents/`. In Spanish: `arranque`, `direccion`, `ejecucion`, `cicatriz`, `cierre`, `destilar` and
   `viabilidad`, and `explorador.md`, `auditor.md` and `fallos-silenciosos.md`.
2. `.claude/settings.json`: if the kit created it, delete it. If it merged yours and you have not changed it
   since, restore `settings.json.before-kit` (`settings.json.antes-del-kit` in Spanish) over it. Otherwise,
   remove by hand the `hooks` entries that point to the four hooks, and the kit's rules in `permissions`
   (they are in `shared/settings.json` of this repo). Then delete the copy.
3. Delete the four hooks and `_common.sh` from `.claude/hooks/`: `session-start.sh`, `bash-guard.sh`,
   `journal-on-commit.sh` and `suggest-handoff.sh` (in Spanish `inicio-sesion.sh`, `guardia-bash.sh`,
   `bitacora-en-commit.sh`, `cierre-sugerido.sh` and `_comun.sh`).
4. Remove `scripts/check.sh` if you do not use it, the skills and hooks section from `CLAUDE.md`, and any
   `*.kit` file left over.
5. In `.gitignore` and `.gitattributes`, remove the kit's lines you do not want (they are in
   `shared/gitignore.fragment` and `shared/gitattributes.fragment`). If `/kickoff` ran `graphify hook install`,
   that git hook is in `.git/hooks/`: remove it there if you no longer want it.

`AGENTS.md`, `JOURNAL.md` and `docs/` are already your project's content: you will normally keep them.

---

## The rule that holds it all up

> **State does not live in the skills. It lives in the repo.**

The skills encode the **method**; `JOURNAL.md` and the checkboxes in the `prompt-*.md` files encode **where we
are**. If a skill starts describing the project's state, it expires within a week and starts lying with
authority.

And its corollary: **what must not fail is not written louder, it is moved up a level**: from prose to test,
from test to hook.

The skills follow the open Agent Skills standard (`SKILL.md` with `name` and `description`), so other tools
read them too. They also use Claude Code's own fields (`argument-hint`, ```` ```! ```` blocks that inject
`git status` when invoked): outside Claude Code they are ignored. See [`METHOD.md`](METHOD.md) §12.

---

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). The essentials: whatever gets installed changes in both languages, and
`bash tests/run.sh` has to pass.

## License

[MIT](LICENSE).
