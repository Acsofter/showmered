#!/usr/bin/env bash
# Every check of the kit: parity between languages, links, installs, hooks and check.sh.
# Works on disposable temporary folders only.
# Usage: bash tests/run.sh [parity] [install] [hooks] [check]   (no section = all of them)

set -uo pipefail
SECTIONS="${*:-parity install hooks check}"
KIT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export TMPDIR="$TMP"
unset KIT_LANG METODO_CIERRE_KB METHOD_HANDOFF_KB METODO_CIERRE_TOKENS METHOD_HANDOFF_TOKENS METODO_MAX_LINEAS METHOD_MAX_LINES CLAUDE_PROJECT_DIR

PY=""
for c in python3 python; do "$c" -c 'import json' >/dev/null 2>&1 && { PY="$c"; break; }; done
[ -n "$PY" ] || { echo "Python 3 is needed to run the tests" >&2; exit 1; }
WINDOWS=0; command -v cygpath >/dev/null 2>&1 && WINDOWS=1

passed=0; failed=0
good() { passed=$((passed + 1)); }
bad()  { failed=$((failed + 1)); printf '  ✗ %s\n' "$1"; }
# expect <description> <expected code> <command...>: output is kept in $OUT.
expect() {
  local what="$1" want="$2" got=0; shift 2
  OUT="$("$@" 2>&1)" || got=$?
  if [ "$got" = "$want" ]; then good; else bad "$what (exit $got, expected $want): $(printf '%s' "$OUT" | tail -3)"; fi
}
says()  { case "$OUT" in *"$2"*) good ;; *) bad "$1: output does not mention '$2'" ;; esac; }
quiet() { case "$OUT" in *"$2"*) bad "$1: output mentions '$2'" ;; *) good ;; esac; }
is()    { local what="$1"; shift; if "$@"; then good; else bad "$what"; fi; }
# Contents of a folder, to prove that nothing changed.
snap()  { (cd "$1" && find . -type f -not -path './.git/*' -exec cksum {} + | sort); }
gitc()  { git -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false -c core.autocrlf=false "$@"; }
json()  { "$PY" -c 'import json,sys; print(json.dumps({"tool_input": {"command": sys.argv[1]}}))' "$1"; }

# No carriage returns and no language tags left (in Python: the Git Bash tools hide the \r).
clean_text() {
  "$PY" - "$1" <<'PYEOF'
import pathlib, re, sys
files = [p for p in pathlib.Path(sys.argv[1]).rglob("*") if p.is_file()]
sys.exit(not files or any(re.search(rb"\r|^#e[sn] ", p.read_bytes(), re.M) for p in files))
PYEOF
}

# install_with <sh|cmd> <es|en> <folder>
install_with() {
  # English is the default: no flag, to test exactly that.
  local flags=(); [ "$2" = es ] && flags=(--lang es)
  if [ "$1" = sh ]; then bash "$KIT/install.sh" ${flags[@]+"${flags[@]}"} "$3"
  else cmd.exe //d //c call "$(cygpath -w "$KIT/install.cmd")" ${flags[@]+"${flags[@]}"} "$(cygpath -w "$3")"; fi
}

names_es() {
  JOURNAL=BITACORA.md KICKOFF=/arranque DIRECTION=/direccion HANDOFF=/cierre PLACEHOLDER='<PROYECTO>'
  START=inicio-sesion GUARD=guardia-bash COMMIT=bitacora-en-commit STOP=cierre-sugerido
  KB=METODO_CIERRE_KB TOKENS=METODO_CIERRE_TOKENS MAX=METODO_MAX_LINEAS QUICK=--rapido GREEN="TODO VERDE" NOTESTS="NO se ejecut"
  VIAB=docs/00-VIABILIDAD.md OVERDUE="Criterios de parada vencidos" IMPROVE=docs/MEJORAS-KIT.md
  BACKUP=antes-del-kit BLOCKED=BLOQUEADO OTHER=en DIRSKILL=direccion
  OWN="CHECKS PROPIOS" RUNCHECK=corre RUNTESTS=corre_tests
}
names_en() {
  JOURNAL=JOURNAL.md KICKOFF=/kickoff DIRECTION=/direction HANDOFF=/handoff PLACEHOLDER='<PROJECT>'
  START=session-start GUARD=bash-guard COMMIT=journal-on-commit STOP=suggest-handoff
  KB=METHOD_HANDOFF_KB TOKENS=METHOD_HANDOFF_TOKENS MAX=METHOD_MAX_LINES QUICK=--quick GREEN="ALL GREEN" NOTESTS="NO tests were run"
  VIAB=docs/00-VIABILITY.md OVERDUE="Overdue stop criteria" IMPROVE=docs/KIT-IMPROVEMENTS.md
  BACKUP=before-kit BLOCKED=BLOCKED OTHER=es DIRSKILL=direction
  OWN="PROJECT CHECKS" RUNCHECK=run_check RUNTESTS=run_tests
}

test_install() { # <sh|cmd> <lang>
  local via="$1" lang="$2" tag="$2/$1" base="$TMP/$1 $2" before   # with a space in the path, on purpose
  # Empty project
  expect "$tag: empty project" 0 install_with "$via" "$lang" "$base/empty"
  says "$tag: next step" "$KICKOFF"
  is "$tag: journal" test -f "$base/empty/$JOURNAL"
  is "$tag: kit improvements template" test -f "$base/empty/$IMPROVE"
  is "$tag: no .kit in an empty project" test -z "$(find "$base/empty" -name '*.kit')"
  is "$tag: no CRLF or language tags left" clean_text "$base/empty"
  is "$tag: hook is executable" test -x "$base/empty/.claude/hooks/$GUARD.sh"
  is "$tag: settings.json points to real hooks" "$PY" - "$base/empty" <<'PYEOF'
import json, pathlib, re, sys
base = pathlib.Path(sys.argv[1])
s = json.loads((base / ".claude/settings.json").read_text(encoding="utf-8"))
hooks = [re.search(r"\.claude/hooks/[\w-]+\.sh", h["command"])[0] for ev in s["hooks"].values() for e in ev for h in e["hooks"]]
sys.exit(not (len(hooks) == 4 and all((base / h).is_file() for h in hooks)))
PYEOF
  # Reinstall: nothing changes
  before="$(snap "$base/empty")"
  expect "$tag: reinstall" 0 install_with "$via" "$lang" "$base/empty"
  is "$tag: reinstall changes nothing" test "$before" = "$(snap "$base/empty")"
  # The other language is refused and touches nothing
  expect "$tag: the other language is refused" 1 install_with "$via" "$OTHER" "$base/empty"
  is "$tag: refusing changes nothing" test "$before" = "$(snap "$base/empty")"

  # Project with its own files
  local p="$base/existing"
  mkdir -p "$p/.claude"
  printf 'my rules\n' > "$p/AGENTS.md"; printf 'node_modules/' > "$p/.gitignore"
  printf '{"model":"x","permissions":{"allow":["Bash(mine:*)"]},"hooks":{"Stop":[{"hooks":[{"type":"command","command":"mine.sh"}]}]}}\n' > "$p/.claude/settings.json"
  cp "$p/.claude/settings.json" "$TMP/original.json"
  expect "$tag: existing project" 0 install_with "$via" "$lang" "$p"
  is "$tag: AGENTS.md is not overwritten" test "$(cat "$p/AGENTS.md")" = "my rules"
  is "$tag: the kit's version is left as .kit" grep -q "$PLACEHOLDER" "$p/AGENTS.md.kit"
  is "$tag: .gitignore keeps its line" grep -qx 'node_modules/' "$p/.gitignore"
  is "$tag: .gitignore gets the fragment" grep -qx 'graphify-out/' "$p/.gitignore"
  is "$tag: settings backup" cmp -s "$TMP/original.json" "$p/.claude/settings.json.$BACKUP"
  is "$tag: settings merged" "$PY" - "$p/.claude/settings.json" <<'PYEOF'
import json, sys
s = json.load(open(sys.argv[1], encoding="utf-8"))
stop = [h["command"] for e in s["hooks"]["Stop"] for h in e["hooks"]]
sys.exit(not (s["model"] == "x" and "Bash(mine:*)" in s["permissions"]["allow"] and s["permissions"]["deny"]
              and "mine.sh" in stop and len(stop) == 2 and s["hooks"]["PreToolUse"]))
PYEOF
  printf 'my entry\n' >> "$p/$JOURNAL"
  before="$(snap "$p")"
  expect "$tag: reinstall on an edited project" 0 install_with "$via" "$lang" "$p"
  is "$tag: the edited file gets a .kit" test -f "$p/$JOURNAL.kit"
  rm -f "$p/$JOURNAL.kit"
  is "$tag: reinstall keeps the project's content" test "$before" = "$(snap "$p")"
}

test_installer_edges() { # <lang>
  local p="$TMP/edge $1"
  mkdir -p "$p/.claude"; printf '{broken' > "$p/.claude/settings.json"
  expect "$1: invalid settings.json" 0 install_with sh "$1" "$p"
  is "$1: invalid settings.json is kept" test "$(cat "$p/.claude/settings.json")" = "{broken"
  is "$1: and the kit's is left as .kit" test -f "$p/.claude/settings.json.kit"
  expect "$1: no folder" 1 bash "$KIT/install.sh" --lang "$1"
  expect "unknown language" 1 bash "$KIT/install.sh" --lang fr "$TMP/fr"
  is "unknown language creates nothing" test ! -e "$TMP/fr"
  expect "$1: --lang" 0 bash "$KIT/install.sh" "$TMP/flag $1" --lang "$1"
  is "$1: --lang picks the language" test -f "$TMP/flag $1/$JOURNAL"

  # The git fragments go in line by line: a project that already had one of their lines still gets the rest
  local g="$TMP/gitfiles $1" before
  mkdir -p "$g"; printf '*.py text eol=lf\n' > "$g/.gitattributes"; printf 'graphify-out/\n' > "$g/.gitignore"
  expect "$1: project with its own git files" 0 install_with sh "$1" "$g"
  is "$1: hooks keep LF though the project had an eol rule" grep -qxF '.claude/hooks/* text eol=lf' "$g/.gitattributes"
  is "$1: .env ignored though graphify-out/ already was" grep -qxF '.env' "$g/.gitignore"
  is "$1: the .env template is still versioned" grep -qxF '!.env.example' "$g/.gitignore"
  is "$1: no line is added twice" test "$(grep -cxF 'graphify-out/' "$g/.gitignore")" = 1
  is "$1: the project's lines are kept" grep -qxF '*.py text eol=lf' "$g/.gitattributes"
  before="$(snap "$g")"
  expect "$1: reinstall with its own git files" 0 install_with sh "$1" "$g"
  is "$1: reinstall adds no git lines" test "$before" = "$(snap "$g")"

  # install.cmd: --help is not a folder, and neither is an unknown option
  if [ "$WINDOWS" = 1 ]; then
    local here="$TMP/cwd $1"; mkdir -p "$here"
    in_cwd() { (cd "$here" && cmd.exe //d //c call "$(cygpath -w "$KIT/install.cmd")" "$@"); }
    expect "$1: install.cmd --help" 0 in_cwd --help; says "$1: install.cmd --help" "install.cmd"
    expect "$1: install.cmd unknown option" 1 in_cwd --bogus
    is "$1: install.cmd options install nothing" test -z "$(ls -A "$here")"
  fi
}

# Updating a project installed when the hooks only watched Bash.
test_update() { # <lang>
  local p="$TMP/update $1" f
  install_with sh "$1" "$p" >/dev/null; f="$p/.claude/settings.json"
  is "$1 update: both shells watched" test "$(grep -c '"Bash|PowerShell"' "$f")" = 2
  sed 's/"Bash|PowerShell"/"Bash"/' "$f" > "$TMP/f" && cat "$TMP/f" > "$f"
  expect "$1 update" 0 install_with sh "$1" "$p"
  is "$1 update: matcher widened" test "$(grep -c '"Bash|PowerShell"' "$f")" = 2
  is "$1 update: no duplicated hooks" test "$(grep -c '"command": "bash' "$f")" = 4
}

test_hooks() { # <lang>
  local p="$TMP/hooks $1" h c
  install_with sh "$1" "$p" >/dev/null; h="$p/.claude/hooks"
  export CLAUDE_PROJECT_DIR="$p"
  run_hook() { printf '%s' "$2" | bash "$h/$1.sh"; }

  # Guard. These commands are only DATA passed to the hook; none of them is run.
  for c in 'git push --force' 'git push origin main -f' 'git commit --no-verify -m x' 'git reset --hard HEAD~1' \
           'git clean -fd' 'git restore .' 'rm -rf /' 'rm -fr ~' 'rm -rf *' 'cat .env' 'cat "config/.env"' \
           'head server.pem' 'cat secrets/db.txt'            'git push --force-with-lease origin main' 'git push --force-with-lease origin HEAD:master'            'git push --force-with-lease --force origin feat' 'Remove-Item -Recurse -Force C:/' 'Remove-Item C:/* -Recurse'            'Remove-Item -Path "$HOME" -Recurse -Force' 'cd x; ri -r -fo *' 'rd $env:USERPROFILE -Recurse'            'get-content .env' 'gc .env' 'Select-String KEY .env'; do
    expect "$1 guard blocks: $c" 2 run_hook "$GUARD" "$(json "$c")"; says "$1 guard message: $c" "$BLOCKED"
  done
  for c in 'git status' 'git push origin main' 'git commit -m "fix: x"' 'rm -rf node_modules' 'cat .env.example' \
           'cat README.md' 'git restore src/a.py' 'git push --force-with-lease origin feat/main-menu'            'git push --force-with-lease=feat origin feat' 'Remove-Item -Recurse -Force node_modules' 'Remove-Item C:/tmp/x -Recurse'            'Remove-Item *.log' 'Get-Content README.md'; do
    expect "$1 guard allows: $c" 0 run_hook "$GUARD" "$(json "$c")"
  done
  expect "$1 guard: no command" 0 run_hook "$GUARD" '{}'
  # The same dangers, written another way: flags in another order, git's global options, a forced
  # refspec, other readers of .env, paths with a trailing slash or quotes.
  for c in 'git push origin +main' 'git push origin +feat' 'git -C . reset --hard' 'git reset -q --hard HEAD' \
           'git clean -df' 'git clean -xdf' 'git clean --force' 'git checkout .' 'git checkout -- .' \
           'git restore -- .' 'git commit -n -m x' 'git commit -anm x' 'git -c core.hooksPath=/dev/null commit -m x' \
           'rm -rf ~/' 'rm -rf ../' 'rm -rf ../other' 'rm -rf "$HOME"' 'rm --recursive --force /' 'rm -rf -- /' \
           'rm -rf .' 'sudo rm -rf /*' 'rm -r ~' 'grep KEY .env' 'base64 .env' 'awk 1 .env' 'rg TOKEN .env' \
           'ls && cat .env'; do
    expect "$1 guard blocks: $c" 2 run_hook "$GUARD" "$(json "$c")"; says "$1 guard message: $c" "$BLOCKED"
  done
  for c in 'git push; rm -f x' 'concat .env' 'git restore --staged .' 'git commit -m "fix the -n flag"' \
           'git clean -n' 'git checkout feat' 'git checkout -b x' 'rm -rf ./build' 'rm -rf dist/' \
           'git push -n origin feat' 'git log -n 5' 'grep -r KEY src' 'git -C sub status' 'rm -f .env.example'; do
    expect "$1 guard allows: $c" 0 run_hook "$GUARD" "$(json "$c")"
  done

  # Session start, kit not filled in
  expect "$1 start" 0 run_hook "$START" '{}'
  says "$1 start asks for kickoff" "$KICKOFF"; quiet "$1 start, not filled in" "$DIRECTION"
  says "$1 start shows the journal" "$JOURNAL"
  # Filled in, with an open loop and an overdue stop criterion. In AGENTS.md and CLAUDE.md only the title
  # is a real placeholder: if their text named it anywhere else, the notice would never go away.
  for c in AGENTS.md CLAUDE.md; do
    sed "1s/$PLACEHOLDER/Demo/" "$p/$c" > "$TMP/f" && cat "$TMP/f" > "$p/$c"
  done
  expect "$1 start, direction not filled in" 0 run_hook "$START" '{}'
  says "$1 start, direction not filled in" "$KICKOFF"
  c=".claude/skills/$DIRSKILL/SKILL.md"
  sed "s/$PLACEHOLDER/Demo/g" "$p/$c" > "$TMP/f" && cat "$TMP/f" > "$p/$c"
  printf '### [x] 1 · a\n### [ ] 2 · second item\n' > "$p/docs/prompt-demo.md"
  printf '### [ ] 1 · spaced item\n' > "$p/docs/prompt-two words.md"
  printf -- '- [ ] old signal 2020-01-01\n- [ ] future signal 2999-01-01\n' > "$p/$VIAB"
  expect "$1 start, filled in" 0 run_hook "$START" '{}'
  says "$1 start asks for direction" "$DIRECTION"; quiet "$1 start, filled in" "$KICKOFF"
  says "$1 start: open loop" "second item"; quiet "$1 start: the example prompt is not a loop" "prompt-E"
  says "$1 start: loop file with a space in its name" "spaced item"
  says "$1 start: overdue" "$OVERDUE"; says "$1 start: overdue item" "old signal"
  quiet "$1 start: future item" "future signal"
  # The graphify notice follows its section in CLAUDE.md
  says "$1 start: graphify in use" "> graphify"
  sed '/^## graphify/,$d' "$p/CLAUDE.md" > "$TMP/f" && cat "$TMP/f" > "$p/CLAUDE.md"
  expect "$1 start, without graphify" 0 run_hook "$START" '{}'; quiet "$1 start, without graphify" "> graphify"

  # Files filled in with Windows line endings are still committed with LF
  for c in AGENTS.md CLAUDE.md "$JOURNAL" ".claude/skills/$DIRSKILL/SKILL.md"; do
    sed 's/$/\r/' "$p/$c" > "$TMP/f" && cat "$TMP/f" > "$p/$c"
  done
  # Journal after commit
  (cd "$p" && git init -q && gitc add -A && gitc commit -qm base) 2>/dev/null
  for c in AGENTS.md CLAUDE.md "$JOURNAL" ".claude/skills/$DIRSKILL/SKILL.md"; do
    OUT="$(cd "$p" && git ls-files --eol -- "$c")"; says "$1 CRLF on disk: $c" "w/crlf"; says "$1 LF in git: $c" "i/lf"
    tr -d '\r' < "$p/$c" > "$TMP/f" && cat "$TMP/f" > "$p/$c"
  done
  commit() { (cd "$p" && printf x >> "$1" && gitc add -A && gitc commit -qm x) 2>/dev/null; }
  commit app.py
  expect "$1 commit: code without journal" 2 run_hook "$COMMIT" "$(json 'git commit -m x')"; says "$1 commit message" "$JOURNAL"
  expect "$1 commit: another command" 0 run_hook "$COMMIT" "$(json 'git status')"
  commit docs/note.md
  expect "$1 commit: docs only" 0 run_hook "$COMMIT" "$(json 'git commit -m x')"
  printf y >> "$p/app.py"; commit "$JOURNAL"
  expect "$1 commit: code with journal" 0 run_hook "$COMMIT" "$(json 'git commit -m x')"
  # The first commit of a repo has no parent, and it counts too
  local r="$TMP/root $1"; mkdir -p "$r"
  (cd "$r" && git init -q && printf x > app.py && gitc add -A && gitc commit -qm first) 2>/dev/null
  first_commit() { CLAUDE_PROJECT_DIR="$r" run_hook "$COMMIT" "$(json 'git commit -m first')"; }
  expect "$1 commit: the first commit of a repo" 2 first_commit

  (cd "$p" && git checkout -q -B main)
  expect "$1 guard: lease while on main" 2 run_hook "$GUARD" "$(json 'git push --force-with-lease')"
  (cd "$p" && git checkout -q -b feat)
  expect "$1 guard: lease while on a branch" 0 run_hook "$GUARD" "$(json 'git push --force-with-lease')"

  # Long session
  head -c 20480 /dev/zero | tr '\0' 'a' > "$TMP/transcript"
  stop_json() { printf '{"session_id":"%s","transcript_path":"%s","stop_hook_active":%s}' "$1" "$TMP/transcript" "$2"; }
  expect "$1 stop: short session" 0 run_hook "$STOP" "$(stop_json "$1-a" false)"
  export "$KB=10"
  expect "$1 stop: already continuing" 0 run_hook "$STOP" "$(stop_json "$1-b" true)"
  expect "$1 stop: long session" 2 run_hook "$STOP" "$(stop_json "$1-b" false)"; says "$1 stop message" "$HANDOFF"
  expect "$1 stop: only once per session" 0 run_hook "$STOP" "$(stop_json "$1-b" false)"
  unset "$KB"

  # Long session, with the real token count Claude Code writes in the transcript
  usage() { # usage <cache-read tokens> <isSidechain> <model>
    printf '{"isSidechain":%s,"message":{"model":"%s","type":"message","content":[{"type":"text","text":"a \\"usage\\":{\\"input_tokens\\":999999}"}],"usage":{"input_tokens":2,"cache_creation_input_tokens":300,"cache_read_input_tokens":%s,"output_tokens":700,"iterations":[{"input_tokens":2,"cache_read_input_tokens":%s}]}},"type":"assistant"}
' "$2" "$3" "$1" "$1"
  }
  { head -c 921600 /dev/zero | tr ' ' 'a'; echo; usage 50000 false claude-x; } > "$TMP/transcript"
  expect "$1 stop: big transcript, few tokens" 0 run_hook "$STOP" "$(stop_json "$1-c" false)"
  export "$KB=10"
  expect "$1 stop: an explicit KB threshold still counts" 2 run_hook "$STOP" "$(stop_json "$1-d" false)"
  unset "$KB"
  export "$TOKENS=51001"
  expect "$1 stop: tokens just over the threshold" 2 run_hook "$STOP" "$(stop_json "$1-e" false)"
  export "$TOKENS=51003"
  expect "$1 stop: tokens just under the threshold" 0 run_hook "$STOP" "$(stop_json "$1-f" false)"
  unset "$TOKENS"
  usage 130000 false claude-x > "$TMP/transcript"
  expect "$1 stop: small transcript, many tokens" 2 run_hook "$STOP" "$(stop_json "$1-g" false)"; says "$1 stop tokens message" "131002"
  usage 50000 false claude-x >> "$TMP/transcript"
  expect "$1 stop: the last count wins (compacted session)" 0 run_hook "$STOP" "$(stop_json "$1-h" false)"
  usage 130000 true claude-x >> "$TMP/transcript"
  printf '{"type":"user","toolUseResult":{"usage":{"input_tokens":990000}}}
' >> "$TMP/transcript"
  expect "$1 stop: subagent tokens do not count" 0 run_hook "$STOP" "$(stop_json "$1-i" false)"
  { usage 130000 false claude-x; usage 0 false '<synthetic>'; } > "$TMP/transcript"
  expect "$1 stop: error notices do not reset the count" 2 run_hook "$STOP" "$(stop_json "$1-j" false)"
  head -c 921600 /dev/zero | tr ' ' 'a' > "$TMP/transcript"
  expect "$1 stop: without token counts, falls back to KB" 2 run_hook "$STOP" "$(stop_json "$1-k" false)"
  unset CLAUDE_PROJECT_DIR

  # Injection blocks: they parse and the last command exits 0, in bash and in Windows PowerShell 5.1
  local f block n=0
  while IFS= read -r -d '' f; do
    block="$(awk '/^```!$/{on=1; next} /^```/{on=0} on' "$f")"
    [ -n "$block" ] || continue
    n=$((n + 1))
    in_bash() { (cd "$p" && bash -c "$block"); }
    expect "$1 injection in bash: ${f#"$p"/}" 0 in_bash
    says "$1 injection shows the state: ${f#"$p"/}" "## "
    if [ "$WINDOWS" = 1 ]; then
      printf '%s\nexit $LASTEXITCODE\n' "$block" > "$TMP/block.ps1"
      in_ps() { (cd "$p" && powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$TMP/block.ps1")" </dev/null); }
      expect "$1 injection in PowerShell: ${f#"$p"/}" 0 in_ps
      says "$1 injection shows the state (PowerShell): ${f#"$p"/}" "## "
      case "$block" in *"git grep"*) says "$1 injection lists open items (PowerShell): ${f#"$p"/}" "second item" ;; esac
    fi
  done < <(find "$p/.claude/skills" -name '*.md' -print0)
  is "$1: 5 injection blocks found ($n)" test "$n" = 5
}

test_check() { # <lang>
  local p="$TMP/check $1" s fm='---\nname: mine\ndescription: does x\n---\n'
  install_with sh "$1" "$p" >/dev/null; s="$p/.claude/skills"
  chk() { bash "$p/scripts/check.sh" "$QUICK"; }
  # Without tests it is not green: not with an unknown stack, not with a known one
  expect "$1 check: unknown stack, no tests" 1 chk; says "$1 unknown stack" "$NOTESTS"; quiet "$1 unknown stack" "$GREEN"
  if command -v npm >/dev/null 2>&1; then
    printf '{"name":"x"}\n' > "$p/package.json"
    expect "$1 check: stack without tests" 1 chk; says "$1 no tests" "$NOTESTS"
    rm "$p/package.json"
  fi
  # Python project with only a setup.py. The fake interpreter only fails at pytest, and only if told to.
  mkdir -p "$p/.venv/bin"
  printf '#!/bin/sh\ncase "$*" in *pytest\\ -q*) exit "${FAKE_PYTEST:-0}" ;; esac\nexit 0\n' > "$p/.venv/bin/python"
  chmod +x "$p/.venv/bin/python"
  printf 'print("a helper, not a package")\n' > "$p/scripts/setup.py"
  expect "$1 check: a helper called setup.py is not a stack" 1 chk; quiet "$1 helper setup.py" "Python ("
  rm "$p/scripts/setup.py"
  printf 'from setuptools import setup\n\nsetup()\n' > "$p/setup.py"
  expect "$1 check: setup.py, tests pass" 0 chk; says "$1 setup.py" "Python (.)"; says "$1 setup.py" "$GREEN"
  export FAKE_PYTEST=1; expect "$1 check: setup.py, tests fail" 1 chk; says "$1 setup.py" "pytest"; unset FAKE_PYTEST
  rm -r "$p/setup.py" "$p/.venv"
  # The interpreter that has pytest wins: an active venv (on Windows it only has `python`), else the
  # system `python` before a `python3` without pytest
  printf 'from setuptools import setup

setup()
' > "$p/setup.py"
  mkdir -p "$TMP/sysbin" "$TMP/venv/bin"
  printf '#!/bin/sh
case "$*" in *"import pytest"*) exit 1 ;; esac
exit 0
' > "$TMP/sysbin/python3"
  printf '#!/bin/sh
case "$*" in *pytest\ -q*) exit "${FAKE_PYTEST:-0}" ;; esac
exit 0
' > "$TMP/venv/bin/python"
  chmod +x "$TMP/sysbin/python3" "$TMP/venv/bin/python"
  in_venv() { PATH="$TMP/sysbin:$PATH" VIRTUAL_ENV="$TMP/venv" chk; }
  expect "$1 check: active venv before python3 without pytest" 0 in_venv; says "$1 active venv" "$GREEN"
  export FAKE_PYTEST=1; expect "$1 check: active venv, tests fail" 1 in_venv; unset FAKE_PYTEST
  cp "$TMP/venv/bin/python" "$TMP/sysbin/python"
  on_path() { PATH="$TMP/sysbin:$PATH" chk; }
  expect "$1 check: python with pytest before python3 without it" 0 on_path; says "$1 python on PATH" "$GREEN"
  rm -r "$p/setup.py" "$TMP/sysbin" "$TMP/venv"
  # Project's own commands: a plain check is not a test, a test is
  own() { awk -v mark="─ $OWN ─" -v line="$1" '{ print } index($0, mark) { print line }' "$p/scripts/check.sh" > "$TMP/f" && cat "$TMP/f" > "$p/scripts/check.sh"; }
  cp "$p/scripts/check.sh" "$TMP/check.orig"
  own "$RUNCHECK 'own check' true"
  expect "$1 check: own check, no tests" 1 chk; says "$1 own check runs" "own check"; says "$1 own check" "$NOTESTS"
  own "$RUNTESTS 'own tests' true"
  expect "$1 check: own tests" 0 chk; says "$1 own tests run" "own tests"; says "$1 own tests" "$GREEN"
  # Repo hygiene, in a git repo. model.fit() is not a focused test; it.only() is. A public key is not a secret.
  (cd "$p" && git init -q)
  hyg() { printf '%s\n' "$2" > "$p/$1" && (cd "$p" && git add -- "$1"); }
  unhyg() { (cd "$p" && git rm -qf -- "$1"); }
  hyg train.py 'model.fit(x); y = np.polyfit(a, b, 1)'; expect "$1 check: .fit( in Python is not a focused test" 0 chk; unhyg train.py
  hyg a.test.js 'it.only("x", () => {})'; expect "$1 check: it.only is a focused test" 1 chk; unhyg a.test.js
  hyg b.spec.ts 'fit("x", () => {})'; expect "$1 check: fit( is a focused test" 1 chk; unhyg b.spec.ts
  hyg id_rsa.pub 'ssh-rsa AAAA'; expect "$1 check: a public key is not a secret" 0 chk; unhyg id_rsa.pub
  hyg id_ed25519 'PRIVATE'; expect "$1 check: a private key is" 1 chk; unhyg id_ed25519
  rm -rf "$p/.git"
  # An option it does not know is an error, not a full run
  expect "$1 check: unknown option" 2 bash "$p/scripts/check.sh" --bogus; says "$1 unknown option" "$QUICK"
  # Line cap
  export "$MAX=50"; expect "$1 check: over the cap (env)" 1 chk; says "$1 cap" "AGENTS.md + CLAUDE.md"; unset "$MAX"
  cp "$p/CLAUDE.md" "$TMP/claude"; head -c 100 /dev/zero | tr '\0' '\n' >> "$p/CLAUDE.md"
  expect "$1 check: over the default cap" 1 chk
  export "$MAX=1000"; expect "$1 check: raised cap" 0 chk; unset "$MAX"
  cp "$TMP/claude" "$p/CLAUDE.md"
  # With a CLAUDE.md present, Claude Code only reads AGENTS.md through its @AGENTS.md import
  grep -v '^@AGENTS.md' "$TMP/claude" > "$p/CLAUDE.md"
  expect "$1 check: CLAUDE.md without @AGENTS.md" 1 chk; says "$1 no import" "@AGENTS.md"
  cp "$TMP/claude" "$p/CLAUDE.md"
  # The journal has its new entries on top (the session-start hook only shows the first two)
  cp "$p/$JOURNAL" "$TMP/journal"
  printf '# J\n\n## 2025-02-01 — new\n\n## 2024-01-01 — old\n' > "$p/$JOURNAL"; expect "$1 check: journal in order" 0 chk
  printf '# J\n\n## 2024-01-01 — old\n\n## 2025-02-01 — new\n' > "$p/$JOURNAL"
  expect "$1 check: journal out of order" 1 chk; says "$1 journal out of order" "  - $JOURNAL"
  cp "$TMP/journal" "$p/$JOURNAL"
  # Every stop criterion has a review date (session-start only warns about dated ones)
  printf -- '- [ ] signal 2030-01-01\n' > "$p/$VIAB"; expect "$1 check: dated stop criterion" 0 chk
  printf -- '- [ ] signal with no date\n' >> "$p/$VIAB"
  expect "$1 check: stop criterion without a date" 1 chk; says "$1 undated stop criterion" "signal with no date"
  rm "$p/$VIAB"
  # description
  mkdir -p "$s/mine/scripts"
  skill() { printf -- "$1" > "$s/mine/SKILL.md"; }
  skill '---\nname: mine\n---\ndescription: not in the frontmatter\n'
  expect "$1 check: no description" 1 chk; says "$1 description" "mine"
  skill '---\nname: mine\ndescription: ""\n---\n';               expect "$1 check: empty description" 1 chk
  skill 'description: x\n';                                      expect "$1 check: no frontmatter" 1 chk
  skill "$fm";                                                   expect "$1 check: plain description" 0 chk
  skill '---\r\nname: mine\r\ndescription: "does x"\r\n---\r\n'; expect "$1 check: CRLF description" 0 chk
  skill '---\nname: mine\ndescription: >-\n  does x\n---\n';     expect "$1 check: block description" 0 chk
  # Scripts a skill mentions
  skill "$fm"'Run `scripts/deploy.sh`.\n'
  expect "$1 check: missing script" 1 chk; says "$1 missing script" "scripts/deploy.sh"
  : > "$s/mine/scripts/deploy.sh";                            expect "$1 check: script in the skill" 0 chk
  rm "$s/mine/scripts/deploy.sh"; : > "$p/scripts/deploy.sh"; expect "$1 check: script in the repo root" 0 chk
  skill "$fm"'Run "${CLAUDE_SKILL_DIR}/scripts/gone.py"\n';   expect "$1 check: missing, via CLAUDE_SKILL_DIR" 1 chk
  skill "$fm"'Run .claude/hooks/gone.sh.\n';                  expect "$1 check: missing hook" 1 chk
  skill "$fm"'E.g. `scripts/x.sh`, `scripts/<name>.sh`, scripts/example.py, `scripts/*.sh`, https://a.b/scripts/c9.sh, lib/scripts/zz.js, scripts/data.json\n'
  expect "$1 check: example paths are fine" 0 chk

  # Other stacks, with fake tools that always pass: a stack whose tests do not exist is not green,
  # even when its test command says ok. Without the project's own tests from here on.
  cp "$TMP/check.orig" "$p/scripts/check.sh"
  local b="$TMP/bin $1"; mkdir -p "$b"
  for c in dotnet go cargo; do printf '#!/bin/sh\nexit 0\n' > "$b/$c"; done
  chmod +x "$b"/*
  tools() { PATH="$b:$PATH" chk; }
  # .NET: a project without a solution, a .slnx solution, and a test project
  mkdir -p "$p/api"; printf '<Project Sdk="Microsoft.NET.Sdk" />\n' > "$p/api/Api.csproj"
  expect "$1 check: .NET project, no tests" 1 tools; says "$1 .NET project found" ".NET (api)"; says "$1 .NET, no tests" "$NOTESTS"
  mkdir -p "$p/api.tests"
  printf '<Project Sdk="Microsoft.NET.Sdk"><ItemGroup><PackageReference Include="Microsoft.NET.Test.Sdk" /></ItemGroup></Project>\n' > "$p/api.tests/Api.Tests.csproj"
  expect "$1 check: .NET test project" 0 tools; says "$1 .NET tests" "$GREEN"
  rm -r "$p/api" "$p/api.tests"
  : > "$p/App.slnx"; expect "$1 check: .slnx solution" 1 tools; says "$1 .slnx found" ".NET (.)"; rm "$p/App.slnx"
  # Go and Rust
  mkdir -p "$p/svc"; printf 'module x\n' > "$p/svc/go.mod"
  expect "$1 check: Go without _test.go" 1 tools; says "$1 Go found" "Go (svc)"; says "$1 Go, no tests" "$NOTESTS"
  : > "$p/svc/x_test.go"; expect "$1 check: Go with tests" 0 tools; rm -r "$p/svc"
  mkdir -p "$p/core/src"; printf '[package]\nname = "x"\n' > "$p/core/Cargo.toml"; printf 'pub fn a() {}\n' > "$p/core/src/lib.rs"
  expect "$1 check: Rust without #[test]" 1 tools; says "$1 Rust found" "Rust (core)"; says "$1 Rust, no tests" "$NOTESTS"
  printf '#[test]\nfn t() {}\n' >> "$p/core/src/lib.rs"; expect "$1 check: Rust with tests" 0 tools; rm -r "$p/core"
  # pytest exit code 5 = it collected no tests: that is "no tests", not a failure
  mkdir -p "$p/.venv/bin"; printf 'from setuptools import setup\n' > "$p/setup.py"
  printf '#!/bin/sh\ncase "$*" in *pytest\\ -q*) exit "${FAKE_PYTEST:-0}" ;; esac\nexit 0\n' > "$p/.venv/bin/python"
  chmod +x "$p/.venv/bin/python"
  export FAKE_PYTEST=5; expect "$1 check: pytest collects nothing" 1 chk; says "$1 pytest, no tests" "$NOTESTS"
  quiet "$1 pytest collecting nothing is not a failed run" "  - pytest"; unset FAKE_PYTEST
  rm -r "$p/.venv" "$p/setup.py"
  # Node: the tests run with CI=true, so that jest or vitest do not stay in watch mode
  if command -v node >/dev/null 2>&1; then
    printf '#!/bin/sh\n[ "$1 $2" = "run test" ] && { [ "$CI" = true ]; exit; }\nexit 0\n' > "$b/npm"; chmod +x "$b/npm"
    printf '{"name":"x","scripts":{"test":"jest"}}\n' > "$p/package.json"
    no_ci() { (unset CI; tools); }
    expect "$1 check: Node tests run with CI=true" 0 no_ci
    rm "$p/package.json"
  fi
}

for s in $SECTIONS; do
  case " parity install hooks check " in *" $s "*) ;; *) echo "Unknown section: $s (parity, install, hooks, check)" >&2; exit 1 ;; esac
done
want() { case " $SECTIONS " in *" $1 "*) return 0 ;; esac; return 1; }

if want parity; then
  echo "▸ parity and links"
  bash "$KIT/install.sh" --lang es "$TMP/parity-es" >/dev/null; bash "$KIT/install.sh" "$TMP/parity-en" >/dev/null
  if PYTHONUTF8=1 "$PY" "$KIT/tests/parity.py" "$TMP/parity-es" "$TMP/parity-en"; then good; else failed=$((failed + 1)); fi
fi
for lang in es en; do
  "names_$lang"
  if want install; then
    echo "▸ $lang: installers"; test_install sh "$lang"
    if [ "$WINDOWS" = 1 ]; then test_install cmd "$lang"; fi
    test_installer_edges "$lang"; test_update "$lang"
  fi
  if want hooks; then echo "▸ $lang: hooks and injection blocks"; test_hooks "$lang"; fi
  if want check; then echo "▸ $lang: check.sh"; test_check "$lang"; fi
done

echo
echo "$passed passed, $failed failed"
[ "$failed" = 0 ]
