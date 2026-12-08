#!/usr/bin/env bash
#es # PreToolUse(Bash y PowerShell): bloquea comandos destructivos o que saltan las puertas del repo.
#es # Salir con código 2 BLOQUEA el comando y le pasa el mensaje de stderr al agente.
#es #
#es # Por qué un hook y no una línea en CLAUDE.md: CLAUDE.md es un consejo; el hook es una garantía.
#es # Lo que no puede pasar nunca no se deja a la memoria del modelo.
#es # Añade aquí los patrones propios del proyecto (p. ej. comandos contra producción).
#en # PreToolUse(Bash and PowerShell): blocks commands that are destructive or that skip the repo's gates.
#en # Exiting with code 2 BLOCKS the command and passes the stderr message to the agent.
#en #
#en # Why a hook and not a line in CLAUDE.md: CLAUDE.md is advice; the hook is a guarantee.
#en # What must never happen is not left to the model's memory.
#en # Add the project's own patterns here (e.g. commands against production).

source "$(dirname "$0")/_common.sh"
cmd="$(json_field '.tool_input.command' command)"
[ -z "$cmd" ] && exit 0

deny_cmd() {
#es   echo "BLOQUEADO por .claude/hooks/guardia-bash.sh: $1" >&2
#es   echo "Si de verdad hace falta, explícale al dueño por qué y que lo ejecute él." >&2
#en   echo "BLOCKED by .claude/hooks/bash-guard.sh: $1" >&2
#en   echo "If it is really needed, explain why to the owner and let them run it." >&2
  exit 2
}

#es # --force-with-lease sí vale en tu rama (no pisa trabajo ajeno), pero nunca en la principal.
#en # --force-with-lease is fine on your own branch (it does not overwrite others), never on the main one.
without_lease="$(printf '%s' "$cmd" | sed -E 's/--force-(with-lease|if-includes)(=[^[:space:]]*)?//g')"
if [ "$without_lease" != "$cmd" ] && printf '%s' "$cmd" | grep -q 'git push'; then
  current_head="$(git -C "${CLAUDE_PROJECT_DIR:-.}" branch --show-current 2>/dev/null)"
  if printf '%s %s' "$without_lease" "$current_head" | grep -Eq '(^|[[:space:]:/+])(main|master)([[:space:]:]|$)'; then
#es     bloquear "push forzado a la rama principal (o estando en ella), aunque sea con --force-with-lease."
#en     deny_cmd "forced push to the main branch (or while on it), even with --force-with-lease."
  fi
fi

case "$without_lease" in
#es   *"--no-verify"*)                      bloquear "--no-verify salta los hooks de git (las puertas del repo)." ;;
#en   *"--no-verify"*)                      deny_cmd "--no-verify skips the git hooks (the repo's gates)." ;;
  *"git push"*"--force"*|*"git push"*" -f"*)
#es                                         bloquear "push forzado reescribe historia compartida. Usa --force-with-lease en tu rama, nunca en la principal." ;;
#es   *"git reset --hard"*)                 bloquear "reset --hard destruye trabajo sin commitear. Usa git stash." ;;
#es   *"git clean -f"*)                     bloquear "git clean -f borra archivos no versionados sin vuelta atrás." ;;
#en                                         deny_cmd "a forced push rewrites shared history. Use --force-with-lease on your own branch, never on the main one." ;;
#en   *"git reset --hard"*)                 deny_cmd "reset --hard destroys uncommitted work. Use git stash." ;;
#en   *"git clean -f"*)                     deny_cmd "git clean -f deletes untracked files with no way back." ;;
  *"git checkout -- ."*|*"git restore ."*)
#es                                         bloquear "descarta todos los cambios locales sin vuelta atrás." ;;
#en                                         deny_cmd "discards every local change with no way back." ;;
esac

#es # rm -rf sobre raíz, home, comodines sueltos o fuera del proyecto.
#en # rm -rf on root, home, bare wildcards or outside the project.
if printf '%s' "$cmd" | grep -Eq 'rm[[:space:]]+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r)[a-zA-Z]*[[:space:]]+(/|~|\$HOME|\*|\.\.|/\*)([[:space:]]|$)'; then
#es   bloquear "rm -rf sobre una ruta peligrosa."
#en   deny_cmd "rm -rf on a dangerous path."
fi

#es # Lo mismo en PowerShell: Remove-Item (o un alias) recursivo sobre una unidad, el home, * o ..
#en # The same in PowerShell: recursive Remove-Item (or an alias) on a drive, home, * or ..
if printf '%s' "$cmd" | tr ';|&' '\n\n\n' | grep -Ei '(^|[[:space:]{(])(remove-item|ri|rm|del|erase|rd|rmdir)[[:space:]]' |
   grep -Ei '[[:space:]]-r(e[a-z]*)?([[:space:]]|$)' |
   grep -Eiq "[[:space:]][\"']?([a-z]:|~|[\$]HOME|[\$]env:USERPROFILE|[.][.]|[*]|/)[\/]*[*]?[\"']?([[:space:]})]|$)"; then
#es   bloquear "borrado recursivo sobre una ruta peligrosa."
#en   deny_cmd "recursive delete on a dangerous path."
fi

#es # Leer o volcar secretos por la shell (el deny de permisos solo cubre la herramienta Read).
#en # Reading or dumping secrets through the shell (the permissions deny only covers the Read tool).
reader_cmds='(cat|less|more|head|tail|type|bat|Get-Content|gc|Select-String|sls|source|\.)[[:space:]]'
#es # Las plantillas con valores falsos (.env.example/.sample/.template) sí se pueden leer.
#en # Templates with fake values (.env.example/.sample/.template) may be read.
without_samples="$(printf '%s' "$cmd" | sed -E 's/\.env\.(example|sample|template)//g')"
if printf '%s' "$without_samples" | grep -Eiq "$reader_cmds.*(\.env([[:space:]]|\$|\.|\"|')|\.pem|id_rsa|secrets/)"; then
#es   bloquear "lectura de secretos por la shell."
#en   deny_cmd "reading secrets through the shell."
fi

exit 0
