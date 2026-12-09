#!/usr/bin/env bash
#es # SessionStart: lo que imprime aquí entra como contexto de la sesión.
#es # Objetivo: que ninguna sesión empiece sin saber "dónde quedamos", sin gastar una vuelta en leerlo.
#es # Barato a propósito: cada bloque lleva su tope de líneas. Si quieres más, que la sesión lea el archivo.
#en # SessionStart: whatever this prints enters the session as context.
#en # Goal: no session starts without knowing "where we left off", and without spending a turn reading it.
#en # Cheap on purpose: every block has a cap on its lines. If you want more, let the session read the file.

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
#es cat >/dev/null  # consumir stdin
#en cat >/dev/null  # consume stdin

#es echo "## Estado al abrir la sesión (hook inicio-sesion)"
#en echo "## State at session start (session-start hook)"

if [ -f JOURNAL.md ]; then
  echo
#es   echo "### BITACORA.md (lo más reciente)"
#es   # Primeras dos entradas: desde el primer '## ' hasta antes del tercero.
#en   echo "### JOURNAL.md (most recent)"
#en   # First two entries: from the first '## ' up to just before the third.
  awk '/^## /{n++} n>=1 && n<=2' JOURNAL.md | head -40
fi

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo
  echo "### git"
  git status -sb 2>/dev/null | head -15
  echo
  git log --oneline -5 2>/dev/null
fi

open_loops=$(grep -l '^### \[ \]' docs/prompt-*.md 2>/dev/null | grep -v EXAMPLE || true)
if [ -n "$open_loops" ]; then
  echo
#es   echo "### Loops con ítems pendientes"
#en   echo "### Loops with open items"
#es   # Línea a línea: un nombre con espacios es un solo archivo.
#en   # Line by line: a name with spaces is a single file.
  printf '%s\n' "$open_loops" | head -10 | while IFS= read -r f; do
#es     echo "- $f: $(grep -c '^### \[ \]' "$f") pendiente(s); siguiente: $(grep -m1 '^### \[ \]' "$f" | sed 's/^### \[ \] //')"
#en     echo "- $f: $(grep -c '^### \[ \]' "$f") open; next: $(grep -m1 '^### \[ \]' "$f" | sed 's/^### \[ \] //')"
  done
fi

#es # Solo si el proyecto usa graphify: si no, /arranque borra su sección de CLAUDE.md y aquí no se avisa.
#en # Only if the project uses graphify: if not, /kickoff deletes its CLAUDE.md section and nothing is said.
if ! grep -qs '^## graphify' CLAUDE.md; then :
elif ! command -v graphify >/dev/null 2>&1; then
  echo
#es   echo "> graphify no está en el PATH de esta sesión. Revisa el PATH antes de asumir que no está instalado (docs/HERRAMIENTAS.md)."
#en   echo "> graphify is not on this session's PATH. Check the PATH before assuming it is not installed (docs/TOOLS.md)."
elif [ ! -f graphify-out/graph.json ]; then
  echo
#es   echo "> graphify instalado pero este repo no tiene grafo: corre 'graphify . --code-only' y 'graphify hook install'."
#en   echo "> graphify is installed but this repo has no graph: run 'graphify . --code-only' and 'graphify hook install'."
fi

#es # Criterios de parada vencidos (los escribe /viabilidad): "- [ ] ... revisar el YYYY-MM-DD".
#en # Overdue stop criteria (written by /viability): "- [ ] ... review on YYYY-MM-DD".
if [ -f docs/00-VIABILITY.md ]; then
  today_date=$(date +%Y-%m-%d)
  overdue_items=$(grep -E '^- \[ \].*[0-9]{4}-[0-9]{2}-[0-9]{2}' docs/00-VIABILITY.md | while IFS= read -r l; do
    f=$(printf '%s' "$l" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' | tail -1)
    [ -n "$f" ] && [ ! "$f" \> "$today_date" ] && printf '%s\n' "$l"
  done)
  if [ -n "$overdue_items" ]; then
    echo
#es     echo "### ⚠️ Criterios de parada vencidos (docs/00-VIABILIDAD.md)"
#en     echo "### ⚠️ Overdue stop criteria (docs/00-VIABILITY.md)"
    printf '%s\n' "$overdue_items" | head -5
#es     echo "> Revísalos con el dueño ANTES de la tarea, y propón /viabilidad si alguno no se cumple."
#en     echo "> Review them with the owner BEFORE the task, and propose /viability if any is not met."
  fi
fi

#es # Qué skill toca primero. Lo lanza el agente, así que al dueño no se le puede olvidar.
#en # Which skill goes first. The agent runs it, so the owner cannot forget.
echo
if grep -qs '<PROJECT>' CLAUDE.md AGENTS.md .claude/skills/direction/SKILL.md; then
#es   echo "> **El kit está sin rellenar** (quedan huecos <PROYECTO>). Antes de cualquier otra tarea, lanza"
#es   echo "> la skill /arranque y díselo al dueño."
#en   echo "> **The kit has not been filled in** (<PROJECT> placeholders remain). Before any other task, run"
#en   echo "> the /kickoff skill and tell the owner."
else
#es   echo "> Antes de la primera tarea de la sesión, lanza la skill /direccion para ponerte al día, salvo"
#es   echo "> que el dueño pida algo puntual que no lo necesite."
#en   echo "> Before the first task of the session, run the /direction skill to get up to speed, unless the"
#en   echo "> owner asks for something small that does not need it."
fi

exit 0
