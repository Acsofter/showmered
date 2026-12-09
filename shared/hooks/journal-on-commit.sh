#!/usr/bin/env bash
#es # PostToolUse(Bash y PowerShell): tras un `git commit` que tocó código sin tocar BITACORA.md, se lo recuerda al
#es # agente (código 2 = el mensaje de stderr le llega como feedback; el commit NO se deshace).
#es #
#es # Por qué: "la bitácora es obligatoria" escrita en prosa se cumple el 80 % de las veces. El 20 %
#es # restante es justo el commit con prisa cuyo "por qué" más falta va a hacer en tres semanas.
#en # PostToolUse(Bash and PowerShell): after a `git commit` that touched code but not JOURNAL.md, reminds the agent
#en # (exit code 2 = the stderr message reaches it as feedback; the commit is NOT undone).
#en #
#en # Why: "the journal is mandatory" written as prose is followed 80% of the time. The other 20% is
#en # exactly the rushed commit whose "why" you will miss most in three weeks.

source "$(dirname "$0")/_common.sh"
cmd="$(json_field '.tool_input.command' command)"
case "$cmd" in *"git commit"*) ;; *) exit 0 ;; esac

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
git rev-parse --verify HEAD >/dev/null 2>&1 || exit 0

#es # Solo si el commit es de ahora mismo (si el commit falló, HEAD es viejo y no hay nada que avisar).
#en # Only if the commit just happened (if it failed, HEAD is old and there is nothing to flag).
now_ts=$(date +%s); commit_ts=$(git log -1 --format=%ct HEAD 2>/dev/null || echo 0)
[ $((now_ts - commit_ts)) -gt 120 ] && exit 0

#es # --root: el primer commit del repo no tiene padre y, sin esto, saldría vacío.
#en # --root: the repo's first commit has no parent and, without it, would come out empty.
changed_files=$(git diff-tree --no-commit-id --name-only -r --root HEAD 2>/dev/null)
echo "$changed_files" | grep -qx 'JOURNAL.md' && exit 0
#es # Commits que solo tocan docs o la propia config no lo exigen.
#en # Commits that only touch docs or the config itself do not need it.
code_files=$(echo "$changed_files" | grep -Ev '^(docs/|\.claude/|README|CHANGELOG|.*\.md$)' || true)
[ -z "$code_files" ] && exit 0

#es echo "El commit $(git log -1 --format=%h) toca código pero no BITACORA.md." >&2
#es echo "Si cambió algo con un 'por qué' que no está en el mensaje de commit, añade la entrada y haz" >&2
#es echo "un commit 'docs(bitacora): ...'. Si de verdad no lo necesita (refactor trivial), sigue." >&2
#en echo "Commit $(git log -1 --format=%h) touches code but not JOURNAL.md." >&2
#en echo "If it changed something whose 'why' is not in the commit message, add the entry and make a" >&2
#en echo "'docs(journal): ...' commit. If it really does not need one (trivial refactor), carry on." >&2
exit 2
