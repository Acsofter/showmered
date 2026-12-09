#!/usr/bin/env bash
#es # Puerta mecánica del repo: lo que se corre antes de mergear y antes de desplegar.
#es # Detecta el stack solo (Node/TS, Python, Django, Go, Rust, .NET) en la raíz y en las carpetas de
#es # primer nivel. Lo que no detecte o sea propio del proyecto va en la sección CHECKS PROPIOS.
#es #
#es # Que pase NO aprueba un PR (eso lo hace la auditoría de /ejecucion); que falle SÍ lo bloquea.
#es # Regla de diseño: solo checks que detectan fallos reales. Nada de estilo que solo genera ruido.
#es #
#es # Uso:  scripts/check.sh            # todo
#es #       scripts/check.sh --rapido   # sin auditoría de dependencias ni build (no necesita red)
#en # The repo's mechanical gate: what gets run before merging and before deploying.
#en # Detects the stack by itself (Node/TS, Python, Django, Go, Rust, .NET) in the root and in first-level
#en # folders. Whatever it misses, or is specific to the project, goes in the PROJECT CHECKS section.
#en #
#en # Passing does NOT approve a PR (the /execution audit does that); failing DOES block it.
#en # Design rule: only checks that catch real failures. No style checks that just make noise.
#en #
#en # Usage:  scripts/check.sh          # everything
#en #         scripts/check.sh --quick  # no dependency audit and no build (needs no network)

set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

QUICK_MODE=0
#es # Una opción mal escrita no corre la puerta entera sin avisar: es un error.
#en # A misspelt option does not silently run the whole gate: it is an error.
case "$#:${1:-}" in
  0:) ;;
  1:--quick) QUICK_MODE=1 ;;
  *)
#es     echo "Uso: scripts/check.sh [--rapido]" >&2
#en     echo "Usage: scripts/check.sh [--quick]" >&2
    exit 2 ;;
esac

failed_checks=()
step_title()  { printf '\n\033[1m▸ %s\033[0m\n' "$1"; }
ok()    { printf '  \033[32m✓ %s\033[0m\n' "$1"; }
mark_bad()   { printf '  \033[31m✗ %s\033[0m\n' "$1"; failed_checks+=("$1"); }
dim_note()  { printf '  \033[2m(%s)\033[0m\n' "$1"; }
have_cmd() { command -v "$1" >/dev/null 2>&1; }
run_check() { local item_name="$1"; shift; if "$@"; then ok "$item_name"; else mark_bad "$item_name"; fi; }
#es # Igual que corre(), pero cuenta como "se ejecutaron tests". Una puerta que no corrió ningún test
#es # NO puede decir verde: sería el éxito silencioso que el método prohíbe.
#en # Same as run_check(), but counts as "tests were run". A gate that ran no tests must NOT say green:
#en # that would be the silent success the method forbids.
tests_run=0
run_tests() { tests_run=$((tests_run + 1)); run_check "$@"; }

#es # Directorios candidatos: raíz + primer nivel (monorepo sencillo). Excluye dependencias y salidas.
#en # Candidate directories: root + first level (simple monorepo). Leaves out dependencies and build output.
candidate_dirs=(".")
for d in */; do
  case "$d" in node_modules/|.venv/|venv/|dist/|build/|target/|graphify-out/|.git/) continue ;; esac
  candidate_dirs+=("${d%/}")
done

# ───────────────────────────── Node / TypeScript ─────────────────────────────
check_node() {
  local dir="$1" pm="npm"
  [ -f "$dir/pnpm-lock.yaml" ] && pm="pnpm"
  [ -f "$dir/yarn.lock" ] && pm="yarn"
  [ -f "$dir/bun.lockb" ] || [ -f "$dir/bun.lock" ] && pm="bun"
#es   tiene "$pm" || { nota "$pm no instalado"; return; }
#en   have_cmd "$pm" || { dim_note "$pm not installed"; return; }
  step_title "Node ($dir, $pm)"
  local scripts; scripts=$(cd "$dir" && node -e 'try{console.log(Object.keys(require("./package.json").scripts||{}).join(" "))}catch(e){}' 2>/dev/null)
#es   # Los tests con CI=true (si no viene ya puesto): jest, vitest o react-scripts no se quedan en modo watch.
#en   # Tests run with CI=true (unless already set): jest, vitest or react-scripts do not stay in watch mode.
  for s in typecheck lint test; do
    if [[ " $scripts " == *" $s "* ]]; then if [ "$s" = test ]; then run_tests "$s" bash -c "cd '$dir' && CI=\"\${CI:-true}\" $pm run $s"; else run_check "$s" bash -c "cd '$dir' && $pm run $s"; fi; fi
  done
  if [[ " $scripts " != *" typecheck "* ]] && [ -f "$dir/tsconfig.json" ]; then
    run_check "tsc --noEmit" bash -c "cd '$dir' && npx --no-install tsc --noEmit"
  fi
  if [ "$QUICK_MODE" = 0 ]; then
#es     # Verde no es correcto: el build es el mínimo para saber que el artefacto existe.
#en     # Green is not the same as correct: the build is the minimum to know the artifact exists.
    [[ " $scripts " == *" build "* ]] && run_check "build" bash -c "cd '$dir' && $pm run build"
    [ "$pm" = npm ] && run_check "npm audit (high+)" bash -c "cd '$dir' && npm audit --audit-level=high --omit=dev"
  fi
}

# ───────────────────────────── Python / Django ─────────────────────────────
check_python() {
  local dir="$1" py
  py=""
#es   # Primero el venv del proyecto y después el activo ($VIRTUAL_ENV): en Windows solo traen `python`.
#es   # Se comprueba que el intérprete FUNCIONE: en Windows, `python3` puede ser el alias de la Microsoft
#es   # Store, que existe pero no hace nada.
#en   # The project's venv first, then the active one ($VIRTUAL_ENV): on Windows they only have `python`.
#en   # Checks that the interpreter actually WORKS: on Windows, `python3` can be the Microsoft Store alias,
#en   # which exists but does nothing.
  for c in "$dir/.venv/bin/python" "$dir/.venv/Scripts/python.exe" ".venv/bin/python" ".venv/Scripts/python.exe"            ${VIRTUAL_ENV:+"$VIRTUAL_ENV/bin/python" "$VIRTUAL_ENV/Scripts/python.exe"}; do
    if "$c" -c 'import sys' >/dev/null 2>&1; then
#es       # Ruta absoluta: los comandos de abajo hacen `cd "$dir"` y una relativa dejaría de valer.
#en       # Absolute path: the commands below do `cd "$dir"` and a relative one would stop working.
      py="$(cd "$(dirname "$c")" && pwd)/$(basename "$c")"; break
    fi
  done
#es   # Sin venv, el del sistema que tenga pytest; si ninguno lo tiene, el primero que funcione.
#en   # Without a venv, the system one that has pytest; if none has it, the first one that works.
  if [ -z "$py" ]; then
    for c in python python3; do
      "$c" -c 'import sys' >/dev/null 2>&1 || continue
      [ -z "$py" ] && py="$c"
      if "$c" -c 'import pytest' >/dev/null 2>&1; then py="$c"; break; fi
    done
  fi
#es   [ -z "$py" ] && { nota "python no instalado"; return; }
#en   [ -z "$py" ] && { dim_note "python not installed"; return; }
  step_title "Python ($dir)"
  if [ -f "$dir/manage.py" ]; then
    run_check "django check" bash -c "cd '$dir' && '$py' manage.py check --fail-level WARNING"
#es     # Un modelo sin su migración pasa los tests con la base de pruebas y revienta en producción.
#es     corre "no faltan migraciones" bash -c "cd '$dir' && '$py' manage.py makemigrations --check --dry-run >/dev/null"
#en     # A model without its migration passes the tests on the test database and blows up in production.
#en     run_check "no missing migrations" bash -c "cd '$dir' && '$py' manage.py makemigrations --check --dry-run >/dev/null"
    [ "${CHECK_DEPLOY:-0}" = 1 ] && run_check "check --deploy" bash -c "cd '$dir' && '$py' manage.py check --deploy --fail-level WARNING"
  fi
#es   if tiene ruff; then corre "ruff (errores)" bash -c "cd '$dir' && ruff check --select E9,F63,F7,F82,F401,B ."; fi
#en   if have_cmd ruff; then run_check "ruff (errors)" bash -c "cd '$dir' && ruff check --select E9,F63,F7,F82,F401,B ."; fi
  if have_cmd mypy && { [ -f "$dir/mypy.ini" ] || grep -qs '\[tool.mypy\]' "$dir/pyproject.toml"; }; then
    run_check "mypy" bash -c "cd '$dir' && mypy ."
  fi
  if "$py" -c 'import pytest' 2>/dev/null; then
#es     # Código 5 = pytest no encontró ningún test: eso es "sin tests", no un fallo (p. ej. un docs/ con
#es     # requirements.txt). Si no hay otros tests, el aviso de abajo deja la puerta en rojo.
#en     # Exit code 5 = pytest found no tests: that is "no tests", not a failure (e.g. a docs/ folder with a
#en     # requirements.txt). If there are no other tests, the notice below leaves the gate red.
    local rc=0
    (cd "$dir" && "$py" -m pytest -q) || rc=$?
    case "$rc" in
      0) tests_run=$((tests_run + 1)); ok "pytest" ;;
#es       5) nota "pytest no encontró tests en $dir" ;;
#en       5) dim_note "pytest found no tests in $dir" ;;
      *) tests_run=$((tests_run + 1)); mark_bad "pytest" ;;
    esac
  elif [ -f "$dir/manage.py" ]; then
    run_tests "manage.py test" bash -c "cd '$dir' && '$py' manage.py test"
  fi
#es   if tiene bandit; then corre "bandit (media+)" bash -c "cd '$dir' && bandit -q -ll -r . -x ./tests,./.venv,./venv,./node_modules"; fi
#en   if have_cmd bandit; then run_check "bandit (medium+)" bash -c "cd '$dir' && bandit -q -ll -r . -x ./tests,./.venv,./venv,./node_modules"; fi
  if [ "$QUICK_MODE" = 0 ] && have_cmd pip-audit && [ -f "$dir/requirements.txt" ]; then
    run_check "pip-audit" bash -c "cd '$dir' && pip-audit -r requirements.txt --progress-spinner off"
  fi
}

# ───────────────────────────── Go / Rust / .NET ─────────────────────────────
check_go() {
#es   tiene go || { nota "go no instalado"; return; }
#en   have_cmd go || { dim_note "go not installed"; return; }
  step_title "Go ($1)"
  run_check "go vet" bash -c "cd '$1' && go vet ./..."
#es   # go test, cargo test y dotnet test salen con 0 cuando no hay ni un test. Se corren igual (compilan),
#es   # pero solo cuentan como tests si los hay.
#en   # go test, cargo test and dotnet test exit with 0 when there is not a single test. They still run
#en   # (they compile), but they only count as tests if there are some.
  if find "$1" -name '*_test.go' -not -path '*/vendor/*' 2>/dev/null | grep -q .; then
    run_tests "go test" bash -c "cd '$1' && go test ./..."
  else
#es     corre "go test (sin archivos *_test.go)" bash -c "cd '$1' && go test ./..."
#en     run_check "go test (no *_test.go files)" bash -c "cd '$1' && go test ./..."
  fi
  [ "$QUICK_MODE" = 0 ] && have_cmd govulncheck && run_check "govulncheck" bash -c "cd '$1' && govulncheck ./..."
}
check_rust() {
#es   tiene cargo || { nota "cargo no instalado"; return; }
#en   have_cmd cargo || { dim_note "cargo not installed"; return; }
  step_title "Rust ($1)"
  run_check "clippy" bash -c "cd '$1' && cargo clippy --all-targets -- -D warnings"
#es   # #[test], #[tokio::test], #[rstest], #[test_case(...)]...
#en   # #[test], #[tokio::test], #[rstest], #[test_case(...)]...
  if grep -rqsE '#\[[A-Za-z_:]*test' "$1/src" "$1/tests" "$1/crates"; then
    run_tests "cargo test" bash -c "cd '$1' && cargo test"
  else
#es     corre "cargo test (sin #[test])" bash -c "cd '$1' && cargo test"
#en     run_check "cargo test (no #[test])" bash -c "cd '$1' && cargo test"
  fi
  [ "$QUICK_MODE" = 0 ] && have_cmd cargo-audit && run_check "cargo audit" bash -c "cd '$1' && cargo audit"
}
#es # Proyecto o solución de .NET en la carpeta (.sln, .slnx, .csproj, .fsproj o .vbproj).
#en # A .NET project or solution in the folder (.sln, .slnx, .csproj, .fsproj or .vbproj).
has_dotnet() {
  local f
  for f in "$1"/*.sln "$1"/*.slnx "$1"/*.csproj "$1"/*.fsproj "$1"/*.vbproj; do [ -e "$f" ] && return 0; done
  return 1
}
check_dotnet() {
#es   tiene dotnet || { nota "dotnet no instalado"; return; }
#en   have_cmd dotnet || { dim_note "dotnet not installed"; return; }
  step_title ".NET ($1)"
  run_check "dotnet build" bash -c "cd '$1' && dotnet build --nologo -warnaserror"
#es   # Un proyecto de tests referencia Microsoft.NET.Test.Sdk, usa MSTest.Sdk o se declara IsTestProject.
#en   # A test project references Microsoft.NET.Test.Sdk, uses MSTest.Sdk or declares IsTestProject.
  if grep -rqsE --include='*.csproj' --include='*.fsproj' --include='*.vbproj' \
       'Microsoft\.NET\.Test\.Sdk|MSTest\.Sdk|<IsTestProject>[[:space:]]*true' "$1"; then
    run_tests "dotnet test" bash -c "cd '$1' && dotnet test --nologo --no-build"
  else
#es     nota "no hay proyecto de tests en $1"
#en     dim_note "no test project in $1"
  fi
}

stack_found=0
for dir in "${candidate_dirs[@]}"; do
  [ -f "$dir/package.json" ] && { check_node "$dir"; stack_found=1; }
#es   # setup.py solo cuenta si empaqueta: también es un nombre corriente para un script de preparación.
#en   # setup.py only counts if it packages: it is also a common name for a helper script.
  { [ -f "$dir/pyproject.toml" ] || [ -f "$dir/requirements.txt" ] || [ -f "$dir/manage.py" ] ||
    grep -qsE 'setuptools|distutils' "$dir/setup.py"; } && { check_python "$dir"; stack_found=1; }
  [ -f "$dir/go.mod" ] && { check_go "$dir"; stack_found=1; }
  [ -f "$dir/Cargo.toml" ] && { check_rust "$dir"; stack_found=1; }
  has_dotnet "$dir" && { check_dotnet "$dir"; stack_found=1; }
done

#es # ───────────────────────────── Universales ─────────────────────────────
#es paso "Higiene del repo"
#en # ───────────────────────────── Universal ─────────────────────────────
#en step_title "Repo hygiene"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
#es   # Secretos versionados por error.
#en   # Secrets versioned by mistake.
#es   # Claves privadas SSH sí; sus .pub (públicas) no.
#en   # Private SSH keys, yes; their .pub (public) halves, no.
  secret_files=$(git ls-files | grep -E '(^|/)\.env(\..*)?$|\.pem$|\.key$|\.p12$|\.pfx$|(^|/)id_(rsa|dsa|ecdsa|ed25519)' |
    grep -vE '\.env\.(example|sample|template)$|\.pub$' || true)
#es   [ -z "$sospechosos" ] && ok "sin archivos de secretos versionados" || mal "secretos versionados: $sospechosos"
#es   # Marcadores de conflicto olvidados.
#es   if git grep -nE '^(<<<<<<<|>>>>>>>) ' -- ':!*.md' >/dev/null 2>&1; then mal "marcadores de conflicto"; else ok "sin marcadores de conflicto"; fi
#es   # Tests enfocados que dejan fuera al resto de la suite.
#en   [ -z "$secret_files" ] && ok "no secret files under version control" || mark_bad "versioned secrets: $secret_files"
#en   # Leftover conflict markers.
#en   if git grep -nE '^(<<<<<<<|>>>>>>>) ' -- ':!*.md' >/dev/null 2>&1; then mark_bad "conflict markers"; else ok "no conflict markers"; fi
#en   # Focused tests that leave the rest of the suite out.
#es   # Solo en archivos de JS/TS: en Python, `modelo.fit(x)` es entrenar un modelo, no un test enfocado.
#en   # Only in JS/TS files: in Python, `model.fit(x)` trains a model, it is not a focused test.
  if git grep -nE '(^|[^.[:alnum:]_$])((it|describe|test)\.only|fit|fdescribe)\(' -- \
       '*.js' '*.jsx' '*.mjs' '*.cjs' '*.ts' '*.tsx' '*.mts' '*.cts' '*.vue' '*.svelte' >/dev/null 2>&1; then
#es     mal "tests con .only/fit (silencian el resto de la suite)"
#es   else ok "sin tests enfocados"; fi
#en     mark_bad "tests with .only/fit (they silence the rest of the suite)"
#en   else ok "no focused tests"; fi
fi

#es # ───────────────────────────── Kit del método ─────────────────────────────
#es # El kit también se degrada en silencio: instrucciones que engordan, skills que nunca se activan
#es # porque no tienen descripción, y skills que mandan ejecutar un script que ya no existe.
#en # ───────────────────────────── Method kit ─────────────────────────────
#en # The kit decays silently too: instructions that keep growing, skills that never activate because
#en # they have no description, and skills that tell the agent to run a script that is gone.

#es # description con contenido en el frontmatter (en la misma línea o en bloque `>` / `|`).
#en # Non-empty description in the frontmatter (on the same line or as a `>` / `|` block).
has_description() {
  awk '
    { sub(/\r$/, "") }
    NR == 1 { if ($0 != "---") exit; next }
    /^---[ \t]*$/ { exit }
    in_block { if ($0 ~ /^[ \t]+[^ \t]/) ok = 1; in_block = 0 }
    /^description:/ {
      v = $0; sub(/^description:[ \t]*/, "", v); gsub(/["\047 \t]/, "", v)
      if (v == "" || v ~ /^[>|][-+0-9]*$/) in_block = 1; else ok = 1
    }
    END { exit !ok }' "$1"
}

#es # Scripts que una skill cita y no existen, ni en su carpeta ni en la raíz del repo. Solo mira rutas
#es # que empiezan por scripts/ o .claude/. No cuentan evals.md (escenarios inventados) ni los nombres de
#es # ejemplo: una sola letra (scripts/x.sh) o ejemplo*/example*.
#en # Scripts a skill mentions that exist neither in its folder nor in the repo root. Only looks at paths
#en # starting with scripts/ or .claude/. Skips evals.md (made-up scenarios) and example names: a single
#en # letter (scripts/x.sh) or ejemplo*/example*.
missing_scripts() {
  local skill="$1" ref_path item_name
  find "$skill" -name '*.md' ! -name evals.md -exec cat {} + |
    sed -E 's#\$\{?CLAUDE_(SKILL|PROJECT)_DIR\}?"?/##g' |
    grep -oE '[A-Za-z0-9_./-]+' | sed -E 's#^\./##; s#\.+$##' | sort -u |
    while IFS= read -r ref_path; do
      case "$ref_path" in scripts/*|.claude/*) ;; *) continue ;; esac
      case "$ref_path" in *.sh|*.py|*.js|*.mjs|*.ts|*.rb|*.ps1) ;; *) continue ;; esac
      item_name="${ref_path##*/}"; item_name="${item_name%.*}"
      case "$item_name" in ?|ejemplo*|example*) continue ;; esac
      [ -e "$skill/$ref_path" ] || [ -e "$ref_path" ] || printf '%s ' "$ref_path"
    done
}

#es paso "Kit del método"
#en step_title "Method kit"
line_cap="${METHOD_MAX_LINES:-250}"
line_count=$(cat AGENTS.md CLAUDE.md 2>/dev/null | wc -l | tr -d ' ')
#es if [ "$lineas" -le "$tope" ]; then ok "AGENTS.md + CLAUDE.md: $lineas líneas (tope $tope)"
#es else mal "AGENTS.md + CLAUDE.md suman $lineas líneas (tope $tope): recorta o mueve a docs/ o a una skill"; fi
#en if [ "$line_count" -le "$line_cap" ]; then ok "AGENTS.md + CLAUDE.md: $line_count lines (cap $line_cap)"
#en else mark_bad "AGENTS.md + CLAUDE.md add up to $line_count lines (cap $line_cap): trim, or move text to docs/ or a skill"; fi
no_description=""; broken_refs=""
for s in .claude/skills/*/; do
  s="${s%/}"; [ -f "$s/SKILL.md" ] || continue
  has_description "$s/SKILL.md" || no_description="$no_description ${s##*/}"
  not_there="$(missing_scripts "$s")"
  [ -n "$not_there" ] && broken_refs="$broken_refs ${s##*/} → $not_there"
done
#es [ -z "$sin_descripcion" ] && ok "skills con description" || mal "skills sin description (no se activan nunca):$sin_descripcion"
#es [ -z "$citas_rotas" ] && ok "scripts citados por las skills" || mal "skills que citan scripts que no existen:$citas_rotas"
#en [ -z "$no_description" ] && ok "skills have a description" || mark_bad "skills without a description (they never activate):$no_description"
#en [ -z "$broken_refs" ] && ok "scripts mentioned by skills exist" || mark_bad "skills that mention missing scripts:$broken_refs"

#es # Con un CLAUDE.md delante, Claude Code solo lee AGENTS.md si CLAUDE.md lo importa (@AGENTS.md): sin esa
#es # línea, las reglas de AGENTS.md dejan de llegar al agente sin que nada avise.
#en # With a CLAUDE.md present, Claude Code only reads AGENTS.md if CLAUDE.md imports it (@AGENTS.md): without
#en # that line, the rules in AGENTS.md stop reaching the agent and nothing says so.
if [ -f AGENTS.md ] && [ -f CLAUDE.md ]; then
#es   if tr -d '\r' < CLAUDE.md | grep -q '^@AGENTS\.md'; then ok "CLAUDE.md importa AGENTS.md"
#es   else mal "CLAUDE.md no importa AGENTS.md: añade una línea @AGENTS.md o Claude Code no lo leerá"; fi
#en   if tr -d '\r' < CLAUDE.md | grep -q '^@AGENTS\.md'; then ok "CLAUDE.md imports AGENTS.md"
#en   else mark_bad "CLAUDE.md does not import AGENTS.md: add an @AGENTS.md line or Claude Code will not read it"; fi
fi

#es # La bitácora, con las entradas nuevas arriba: el hook de inicio solo enseña las dos primeras, y con el
#es # orden roto la sesión arranca con lo viejo.
#en # The journal, with new entries on top: the session-start hook only shows the first two, and with the
#en # order broken the session starts with old news.
if [ -f JOURNAL.md ]; then
  if tr -d '\r' < JOURNAL.md | awk '/^## [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/ {
       d = substr($2, 1, 10); if (prev != "" && d > prev) bad = 1; prev = d } END { exit !bad }'; then
#es     mal "BITACORA.md: entradas desordenadas (las nuevas van arriba; el hook de inicio solo enseña las dos primeras)"
#es   else ok "BITACORA.md: entradas nuevas arriba"; fi
#en     mark_bad "JOURNAL.md: entries out of order (new ones go on top; the session-start hook only shows the first two)"
#en   else ok "JOURNAL.md: new entries on top"; fi
fi
#es # Criterios de parada sin fecha de revisión: el hook de inicio solo avisa de los fechados, así que estos
#es # no los revisaría nadie.
#en # Stop criteria without a review date: the session-start hook only warns about dated ones, so nobody
#en # would ever review these.
if [ -f docs/00-VIABILITY.md ]; then
  undated=$(tr -d '\r' < docs/00-VIABILITY.md | grep -E '^- \[ \]' | grep -vE '[0-9]{4}-[0-9]{2}-[0-9]{2}' || true)
#es   [ -z "$sin_fecha" ] && ok "criterios de parada con fecha" || mal "docs/00-VIABILIDAD.md: criterios de parada sin fecha de revisión: $sin_fecha"
#en   [ -z "$undated" ] && ok "stop criteria have a date" || mark_bad "docs/00-VIABILITY.md: stop criteria without a review date: $undated"
fi

#es # ───────────────────────────── CHECKS PROPIOS ─────────────────────────────
#es # Añade aquí lo específico del proyecto: tests de contrato de invariantes, greps de llamadas
#es # prohibidas, smoke test contra el artefacto servido... Ejemplo:
#es #   paso "Invariantes"
#es #   corre "sin datetime.now() sin tz" bash -c "! git grep -nE 'datetime\.now\(\)' -- '*.py'"
#es # Los tests van con corre_tests, no con corre: sin ningún test ejecutado, la puerta no da verde. Ejemplo:
#es #   corre_tests "tests" make test
#en # ───────────────────────────── PROJECT CHECKS ─────────────────────────────
#en # Add what is specific to the project here: contract tests for invariants, greps for forbidden
#en # calls, a smoke test against the served artifact... Example:
#en #   step_title "Invariants"
#en #   run_check "no naive datetime.now()" bash -c "! git grep -nE 'datetime\.now\(\)' -- '*.py'"
#en # Tests go with run_tests, not run_check: if no tests were run, the gate is not green. Example:
#en #   run_tests "tests" make test

if [ "$tests_run" = 0 ]; then
  if [ "$stack_found" = 1 ]; then
#es     mal "se detectó un stack pero NO se ejecutó ningún test (¿falta el runner o el script \"test\"?)"
#en     mark_bad "a stack was detected but NO tests were run (missing runner or \"test\" script?)"
  else
#es     mal "no se detectó ningún stack y NO se ejecutó ningún test: añade los tuyos con corre_tests en CHECKS PROPIOS"
#en     mark_bad "no stack was detected and NO tests were run: add yours with run_tests under PROJECT CHECKS"
  fi
fi

echo
if [ ${#failed_checks[@]} -eq 0 ]; then
#es   printf '\033[32mTODO VERDE\033[0m\n'
#en   printf '\033[32mALL GREEN\033[0m\n'
else
#es   printf '\033[31m%d FALLO(S):\033[0m\n' "${#fallos[@]}"
#en   printf '\033[31m%d FAILURE(S):\033[0m\n' "${#failed_checks[@]}"
  printf '  - %s\n' "${failed_checks[@]}"
  exit 1
fi
