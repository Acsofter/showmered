#!/usr/bin/env bash
#es # Utilidades compartidas por los hooks. Sin dependencias obligatorias: usa jq o python si existen,
#es # y si no, un sed suficiente para el campo que necesitamos.
#en # Helpers shared by the hooks. No hard dependencies: uses jq or python if present, and otherwise a
#en # sed that is good enough for the field we need.

#es # Lee el JSON del hook desde stdin una sola vez.
#en # Reads the hook's JSON from stdin, once.
HOOK_INPUT="$(cat)"

#es # campo_json <ruta.jq> <clave-plana>  → imprime el valor de un campo string.
#en # json_field <path.jq> <flat-key>  → prints the value of a string field.
json_field() {
  local json_path="$1" flat_key="$2"
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$HOOK_INPUT" | jq -r "$json_path // empty" 2>/dev/null && return
  fi
  local py
  py="$(command -v python3 || command -v python || true)"
  if [ -n "$py" ]; then
    printf '%s' "$HOOK_INPUT" | "$py" -c "
import json,sys
d=json.load(sys.stdin)
for k in '''$json_path'''.strip('.').split('.'):
    d=d.get(k,{}) if isinstance(d,dict) else {}
print(d if isinstance(d,str) else '')
" 2>/dev/null && return
  fi
#es   # Último recurso: primer valor string de la clave (no maneja comillas escapadas complejas).
#en   # Last resort: first string value for the key (does not handle complex escaped quotes).
  printf '%s' "$HOOK_INPUT" | sed -n "s/.*\"$flat_key\"[[:space:]]*:[[:space:]]*\"\(\([^\"\\\\]\|\\\\.\)*\)\".*/\1/p" | head -1
}
