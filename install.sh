#!/usr/bin/env bash
# Installs the kit into a project, in one language. NEVER overwrites an existing file: if there is one
# with the same name, the kit's version is left next to it as `<file>.kit` for /kickoff to merge.
#
# Usage:  bash install.sh [--lang en|es] /path/to/project
# English by default; --lang es installs the Spanish version.
#
# Prose lives in templates/ (en) and plantillas/ (es). Scripts have a single source in shared/, where
# lines starting with `#en ` or `#es ` belong to one language; shared/names.tsv has the name pairs.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
KIT_LANG="${KIT_LANG:-en}"
TARGET=""

# say <es> <en>: message in the chosen language.
say() { if [ "$KIT_LANG" = es ]; then printf '%s\n' "$1"; else printf '%s\n' "$2"; fi; }
usage() { say "Uso: bash install.sh [--lang en|es] /ruta/al/proyecto" \
              "Usage: bash install.sh [--lang en|es] /path/to/project"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --lang|--idioma) KIT_LANG="${2:-}"; [ $# -ge 2 ] && shift ;;
    --lang=*|--idioma=*) KIT_LANG="${1#*=}" ;;
    -h|--help) usage; exit 0 ;;
    -*) usage >&2; exit 1 ;;
    *) [ -z "$TARGET" ] || { usage >&2; exit 1; }; TARGET="$1" ;;
  esac
  shift
done
case "$KIT_LANG" in
  es) PROSE="plantillas"; BACKUP="antes-del-kit" ;;
  en) PROSE="templates";  BACKUP="before-kit" ;;
  *)  echo "--lang: es | en" >&2; exit 1 ;;
esac
[ -n "$TARGET" ] || { usage >&2; exit 1; }
mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"

# One language per project: mixing them would leave two sets of skills and hooks running at once.
if [ "$KIT_LANG" = en ] && [ -e "$TARGET/.claude/hooks/_comun.sh" ] && [ -e "$TARGET/.claude/hooks/guardia-bash.sh" ]; then
  echo "This project already has the kit in Spanish. Nothing was changed." >&2
  echo "To update it, add --lang es. To switch language, uninstall it first (see README.md)." >&2
  exit 1
fi
if [ "$KIT_LANG" = es ] && [ -e "$TARGET/.claude/hooks/_common.sh" ] && [ -e "$TARGET/.claude/hooks/bash-guard.sh" ]; then
  echo "Este proyecto ya tiene el kit en inglés. No se ha cambiado nada." >&2
  echo "Para actualizarlo, quita --lang es. Para cambiar de idioma, desinstálalo antes (ver README.md)." >&2
  exit 1
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
STAGE="$WORK/stage"
mkdir -p "$STAGE"

# ── 1. Build the kit in the chosen language (always LF, even if the kit was cloned with CRLF) ──
names() { tr -d '\r' < "$ROOT/shared/names.tsv"; }
if [ "$KIT_LANG" = es ]; then
  names | while IFS=$'\t' read -r kind es en _; do
    [ "$kind" = word ] && printf '/^#e[sn] /!s|%s|%s|g\n' "$en" "$es" || true
  done > "$WORK/render.sed"
fi
OTHER=es; [ "$KIT_LANG" = es ] && OTHER=en
printf '/^#%s /d\ns/^#%s //\n' "$OTHER" "$KIT_LANG" >> "$WORK/render.sed"
# make_parent <file>: creates its folder if needed (no extra processes: they are slow on Windows).
make_parent() { [ -d "${1%/*}" ] || mkdir -p "${1%/*}"; }
render() { tr -d '\r' < "$ROOT/shared/$1" | sed -f "$WORK/render.sed"; }

(cd "$ROOT/$PROSE" && find . -type f -print0) | while IFS= read -r -d '' rel; do
  make_parent "$STAGE/$rel"
  tr -d '\r' < "$ROOT/$PROSE/$rel" > "$STAGE/$rel"
done
names | while IFS=$'\t' read -r kind es en source; do
  [ "$kind" = file ] && [ -n "$source" ] || continue
  if [ "$KIT_LANG" = es ]; then rel="$es"; else rel="$en"; fi
  make_parent "$STAGE/$rel"
  render "$source" > "$STAGE/$rel"
done

# ── 2. Copy it without overwriting anything ──
# A Python that really works (on Windows, `python` can be the Store shortcut that does nothing).
PY=""
for c in python3 python py; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import json' >/dev/null 2>&1; then PY="$c"; break; fi
done

# merge_settings <kit> <project>: adds the kit's permissions and hooks to the project's without removing
# anything. Keeps a copy of the original. Returns 0 = merged, 3 = nothing to add, other = could not.
merge_settings() {
  [ -n "$PY" ] || return 1
  local rc=0
  "$PY" - "$1" "$2" "$WORK/merged.json" <<'PYEOF' 2>/dev/null || rc=$?
import copy, json, sys
kit_p, proj_p, out_p = sys.argv[1:4]
kit = json.load(open(kit_p, encoding="utf-8-sig"))
proj = json.load(open(proj_p, encoding="utf-8-sig"))
before = copy.deepcopy(proj)
for k, v in kit.items():
    proj.setdefault(k, v)
perm = proj.setdefault("permissions", {})
for name, rules in kit.get("permissions", {}).items():
    current = perm.setdefault(name, [])
    current += [r for r in rules if r not in current]
hooks = proj.setdefault("hooks", {})
def commands(entries):
    return {h.get("command") for e in entries for h in e.get("hooks", [])}
for event, entries in kit.get("hooks", {}).items():
    current = hooks.setdefault(event, [])
    have = commands(current)
    current += [e for e in entries if not commands([e]) <= have]
    # Older kits only watched Bash: widen the kit's own entries (any other matcher is the project's choice).
    for e in entries:
        for c in current:
            if commands([c]) == commands([e]) and c.get("matcher") == "Bash":
                c["matcher"] = e["matcher"]
if proj == before:
    sys.exit(3)
with open(out_p, "w", encoding="utf-8", newline="\n") as f:
    json.dump(proj, f, indent=2, ensure_ascii=False)
    f.write("\n")
PYEOF
  [ "$rc" = 0 ] || return "$rc"
  # If there is a copy from an earlier install, that one is the original: keep it.
  [ -e "$2.$BACKUP" ] || cp "$2" "$2.$BACKUP" || return 1
  cat "$WORK/merged.json" > "$2"
}

copied=0; conflicts=(); merged=""; settings_failed=0
while IFS= read -r -d '' rel; do
  rel="${rel#./}"; src="$STAGE/$rel"; dst="$TARGET/$rel"
  make_parent "$dst"
  if [ ! -e "$dst" ]; then
    cp "$src" "$dst"; copied=$((copied + 1))
    case "$rel" in *.sh) chmod +x "$dst" ;; esac
  elif cmp -s "$src" <(tr -d '\r' < "$dst"); then :
  elif [ "$rel" = .claude/settings.json ]; then
    rc=0; merge_settings "$src" "$dst" || rc=$?
    case "$rc" in
      0) merged=1 ;;
      3) ;;
      *) cp "$src" "$dst.kit"; settings_failed=1 ;;
    esac
  else cp "$src" "$dst.kit"; conflicts+=("$rel"); fi
done < <(cd "$STAGE" && find . -type f -print0)

# .gitignore / .gitattributes: adds the fragment's rules that are not there yet, one by one. A project that
# already had one of them (graphify-out/, or its own `eol=lf` rule) still gets the rest, and an update of the
# kit adds the new ones. The whole fragment, comments included, only goes in when none of its rules was there.
# append_fragment <file> <fragment>
append_fragment() {
  local file="$TARGET/$1" line rules=0 missing=()
  render "$2" > "$WORK/fragment"
  while IFS= read -r line; do
    case "$line" in ''|'#'*) continue ;; esac
    rules=$((rules + 1))
    [ -f "$file" ] && tr -d '\r' < "$file" | grep -qxF -- "$line" || missing+=("$line")
  done < "$WORK/fragment"
  [ ${#missing[@]} -gt 0 ] || return 0
  {
    if [ -s "$file" ]; then echo; fi
    if [ ${#missing[@]} = "$rules" ]; then cat "$WORK/fragment"
    else
      say "# Añadido por el kit del método" "# Added by the method kit"
      printf '%s\n' "${missing[@]}"
    fi
  } >> "$file"
  say "· $1 actualizado" "· $1 updated"
}
append_fragment .gitignore gitignore.fragment
append_fragment .gitattributes gitattributes.fragment

# ── 3. Report ──
say "· $copied archivo(s) copiados en $TARGET" "· $copied file(s) copied to $TARGET"
if [ -n "$merged" ]; then
  say "· Fusionado .claude/settings.json: permisos y hooks del kit añadidos, nada tuyo quitado (original en .claude/settings.json.$BACKUP)" \
      "· Merged .claude/settings.json: kit permissions and hooks added, nothing of yours removed (original in .claude/settings.json.$BACKUP)"
fi
if [ "$settings_failed" = 1 ]; then
  say "· ⚠️  NO se pudo fusionar .claude/settings.json (sin Python o JSON inválido): los hooks del kit NO están activos hasta que fusiones .claude/settings.json.kit a mano (o lo haga /arranque)." \
      "· ⚠️  Could NOT merge .claude/settings.json (no Python, or invalid JSON): the kit's hooks are NOT active until you merge .claude/settings.json.kit by hand (or /kickoff does)."
fi
if [ ${#conflicts[@]} -gt 0 ]; then
  say "· Ya existían (la versión del kit quedó como *.kit, /arranque los fusiona):" \
      "· Already there (the kit's version was left as *.kit, /kickoff merges them):"
  printf '    %s\n' "${conflicts[@]}"
fi
command -v graphify >/dev/null 2>&1 || say "· graphify no está en el PATH: ver docs/HERRAMIENTAS.md" "· graphify is not on the PATH: see docs/TOOLS.md"
echo
say "Siguiente: abre Claude Code en el proyecto y ejecuta /arranque" "Next: open Claude Code in the project and run /kickoff"
