# Contributing

## The rule: what gets installed changes in both languages, together

If you are not fluent in one of them, open the PR anyway and say so: the translation gets reviewed, but it is
not left for later.

| What you change | Where |
|-----------------|-------|
| Documents, skills and agents | `templates/` (English) and `plantillas/` (Spanish) |
| Hooks, `check.sh`, `settings.json` and git fragments | `shared/`, a single source for both |
| README, method, this guide and the installers | The root, in English only |

- In `shared/`, logic is written once. Lines starting with `#es ` or `#en ` only come out in that language.
  Names are in English, and `shared/names.tsv` says what they are called in Spanish.
- A new file is registered in `shared/names.tsv`.
- Translate the meaning, not the words, and do not lose rules along the way. In the skills' `description`, use
  the phrases a speaker of that language would say: they decide whether the skill activates.
- **Do not change names already published** (files, skills, variables): there are projects using them.
- The ```` ```! ```` blocks have to work in bash and in PowerShell 5.1: no operators or redirections, and the last
  command always exiting 0.

## Before the PR

You need `git`, `bash` and Python 3. On Windows, from Git Bash:

```bash
bash tests/run.sh
```

While you work on one part, `bash tests/run.sh hooks` (or `parity`, `install`, `check`) runs only that
section; before the PR, run all of it.

It checks that both languages have the same files and the same structure and that there are no broken links,
and it really tries the installations, the hooks and `check.sh` in temporary folders. It does not test whether
a skill activates or helps: that is what the `evals.md` files are for, in new sessions, first without the
skill and then with it.
`python tests/evals_json.py <skill folder>` turns one into `evals/evals.json`, the format skill-creator
runs; `evals.md` stays the source.

Commits use Conventional Commits.
