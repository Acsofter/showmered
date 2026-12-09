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

#es # Saltarse los hooks de git: --no-verify, -n en un commit o un core.hooksPath puesto para este comando.
#en # Skipping the git hooks: --no-verify, -n on a commit, or a core.hooksPath set just for this command.
case "$cmd" in
#es   *"--no-verify"*) bloquear "--no-verify salta los hooks de git (las puertas del repo)." ;;
#en   *"--no-verify"*) deny_cmd "--no-verify skips the git hooks (the repo's gates)." ;;
esac
if printf '%s' "$cmd" | grep -Eiq '(^|[[:space:]])git[[:space:]].*-c[[:space:]]*core\.hookspath='; then
#es   bloquear "cambiar core.hooksPath en el comando salta los hooks de git (las puertas del repo)."
#en   deny_cmd "setting core.hooksPath in the command skips the git hooks (the repo's gates)."
fi

#es # Los comandos de git se miran por tramos (separados por ; | & o saltos de línea), con cada texto entre
#es # comillas cambiado por Q y sin las opciones globales de git (-C dir, -c clave=valor, --no-pager...).
#es # Así `git -C . reset --hard` es un reset --hard, `git commit -m "quita -n"` no lleva -n y
#es # `git push; rm -f x` no es un push forzado.
#en # git commands are looked at in parts (split on ; | & or new lines), with every quoted text replaced by Q
#en # and without git's global options (-C dir, -c key=value, --no-pager...). That way
#en # `git -C . reset --hard` is a reset --hard, `git commit -m "drop -n"` has no -n, and
#en # `git push; rm -f x` is not a forced push.
no_quotes="$(printf '%s' "$cmd" | sed -E "s/\"[^\"]*\"/Q/g; s/'[^']*'/Q/g")"
#es # --force-with-lease sí vale en tu rama (no pisa trabajo ajeno), pero nunca en la principal.
#en # --force-with-lease is fine on your own branch (it does not overwrite others), never on the main one.
main_branch="$(git -C "${CLAUDE_PROJECT_DIR:-.}" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null)"
main_branch="${main_branch#origin/}"
current_head="$(git -C "${CLAUDE_PROJECT_DIR:-.}" branch --show-current 2>/dev/null)"

while IFS= read -r cmd_part; do
  git_cmd="$(printf '%s' "$cmd_part" |
    sed -E 's/(^|[[:space:]])git(([[:space:]]+-[Cc][[:space:]]+[^[:space:]]+)|([[:space:]]+--[a-z-]+(=[^[:space:]]+)?))*[[:space:]]+/\1git /g')"
  is_git() { printf '%s' "$git_cmd" | grep -Eq "(^|[[:space:]])git[[:space:]]+$1([[:space:]]|\$)"; }
  has() { printf '%s' "$git_cmd" | grep -Eq "$1"; }

  if is_git commit && has '[[:space:]]-[a-zA-Z]*n[a-zA-Z]*([[:space:]]|$)'; then
#es     bloquear "git commit -n es --no-verify: salta los hooks de git (las puertas del repo)."
#en     deny_cmd "git commit -n is --no-verify: it skips the git hooks (the repo's gates)."
  fi
  if is_git push; then
    without_lease="$(printf '%s' "$git_cmd" | sed -E 's/--force-(with-lease|if-includes)(=[^[:space:]]*)?//g')"
    if [ "$without_lease" != "$git_cmd" ] &&
       printf '%s %s' "$without_lease" "$current_head" |
         grep -Eq "(^|[[:space:]:/+])(main|master${main_branch:+|$main_branch})([[:space:]:]|\$)"; then
#es       bloquear "push forzado a la rama principal (o estando en ella), aunque sea con --force-with-lease."
#en       deny_cmd "forced push to the main branch (or while on it), even with --force-with-lease."
    fi
#es     # --force, -f (también dentro de -uf) o una rama con + delante (git push origin +main).
#en     # --force, -f (also inside -uf) or a branch with a + in front (git push origin +main).
    if printf '%s' "$without_lease" | grep -Eq '[[:space:]](--force|-[a-zA-Z]*f[a-zA-Z]*|\+[^[:space:]]+)([[:space:]]|$)'; then
#es       bloquear "push forzado reescribe historia compartida. Usa --force-with-lease en tu rama, nunca en la principal."
#en       deny_cmd "a forced push rewrites shared history. Use --force-with-lease on your own branch, never on the main one."
    fi
  fi
  if is_git reset && has '[[:space:]]--hard([[:space:]]|$)'; then
#es     bloquear "reset --hard destruye trabajo sin commitear. Usa git stash."
#en     deny_cmd "reset --hard destroys uncommitted work. Use git stash."
  fi
  if is_git clean && has '[[:space:]](-[a-zA-Z]*f[a-zA-Z]*|--force)([[:space:]]|$)'; then
#es     bloquear "git clean -f borra archivos no versionados sin vuelta atrás."
#en     deny_cmd "git clean -f deletes untracked files with no way back."
  fi
#es   # checkout o restore de todo el árbol (. o :/). restore --staged solo saca del índice: no borra nada.
#en   # checkout or restore of the whole tree (. or :/). restore --staged only unstages: it deletes nothing.
  if { is_git checkout || { is_git restore &&
         ! { has '[[:space:]](--staged|-S)([[:space:]]|$)' && ! has '[[:space:]](--worktree|-W)([[:space:]]|$)'; }; }; } &&
     has '[[:space:]](\.|:/)([[:space:]]|$)'; then
#es     bloquear "descarta todos los cambios locales sin vuelta atrás."
#en     deny_cmd "discards every local change with no way back."
  fi
done <<EOF
$(printf '%s\n' "$no_quotes" | tr ';|&' '\n\n\n')
EOF

#es # rm recursivo sobre la raíz, el home, el propio proyecto (.), comodines sueltos o una ruta que sube
#es # con .. (fuera del proyecto). Cada argumento por separado, sin comillas y sin / ni /* al final.
#en # Recursive rm on the root, home, the project itself (.), bare wildcards or a path that goes up with ..
#en # (outside the project). Each argument on its own, without quotes and without a trailing / or /*.
if printf '%s\n' "$cmd" | tr -d "\"'" | tr ';|&' '\n\n\n' | awk '
  { for (i = 1; i <= NF; i++) if ($i == "rm" || $i ~ /\/rm$/) {
      r = 0; d = 0; bad = 0
      for (j = i + 1; j <= NF; j++) {
        a = $j
        if (!d && a == "--") { d = 1; continue }
        if (!d && a == "--recursive") { r = 1; continue }
        if (!d && a ~ /^-[a-zA-Z]+$/) { if (a ~ /[rR]/) r = 1; continue }
        if (!d && a ~ /^-/) continue
        sub(/(\/+\*?)+$/, "", a)
        if (a == "" || a == "~" || a == "$HOME" || a == "${HOME}" || a == "*" || a == "." || a == ".." || a ~ /^\.\.\//) bad = 1
      }
      if (r && bad) found = 1
  } }
  END { exit !found }'; then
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

#es # Leer o volcar secretos por la shell (el deny de permisos solo cubre la herramienta Read). Cada tramo
#es # por separado: un lector en un tramo y un .env en otro no es leer el .env.
#en # Reading or dumping secrets through the shell (the permissions deny only covers the Read tool). Each
#en # part on its own: a reader in one part and a .env in another is not reading the .env.
reader_cmds='(^|[[:space:](])(cat|less|more|head|tail|type|bat|Get-Content|gc|Select-String|sls|source|\.|grep|egrep|fgrep|rg|awk|base64|xxd|od|strings|nl|sort)[[:space:]]'
#es # Las plantillas con valores falsos (.env.example/.sample/.template) sí se pueden leer.
#en # Templates with fake values (.env.example/.sample/.template) may be read.
without_samples="$(printf '%s' "$cmd" | sed -E 's/\.env\.(example|sample|template)//g')"
if printf '%s\n' "$without_samples" | tr ';|&' '\n\n\n' |
   grep -Eiq "$reader_cmds.*(\.env([[:space:]]|\$|\.|\"|')|\.pem|\.key([[:space:]]|\$|\"|')|\.p12|id_rsa|id_ed25519|id_ecdsa|secrets/)"; then
#es   bloquear "lectura de secretos por la shell."
#en   deny_cmd "reading secrets through the shell."
fi

exit 0
