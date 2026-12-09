#!/usr/bin/env bash
#es # Stop: cuando la sesión ya es larga, pide UNA vez por sesión que se lance /cierre.
#es # Código 2 = Claude no termina el turno y recibe el mensaje de stderr como siguiente instrucción.
#es #
#es # Por qué: "cuando el contexto pase de ~60 %, /cierre" escrito en prosa se olvida justo cuando más
#es # falta, porque una sesión saturada es la que peor recuerda sus propias reglas.
#es #
#es # Los hooks no ven el % de contexto. Se lee del historial (transcript) el último recuento de tokens
#es # que Claude Code anotó en la conversación principal: entrada, caché y salida. Umbral en
#es # METODO_CIERRE_TOKENS (por defecto 120 000, ~60 % de 200k; súbelo con ventanas de contexto mayores).
#es # Si el historial no trae recuentos, se mide su tamaño, que es una ESTIMACIÓN pobre: en dos sesiones
#es # medidas, 873 KB eran 88k tokens y 8,3 MB eran 110k. Umbral en METODO_CIERRE_KB (por defecto
#es # 800). Si fijas METODO_CIERRE_KB y no METODO_CIERRE_TOKENS, se usan los KB, como antes.
#en # Stop: once the session is long, asks ONCE per session for /handoff to be run.
#en # Exit code 2 = Claude does not end its turn and gets the stderr message as its next instruction.
#en #
#en # Why: "when context goes past ~60%, /handoff" written as prose is forgotten exactly when it matters
#en # most, because a saturated session is the one that remembers its own rules worst.
#en #
#en # Hooks cannot see the context %. This reads from the transcript the last token count Claude Code
#en # wrote for the main conversation: input, cache and output. Threshold in METHOD_HANDOFF_TOKENS
#en # (default 120,000, ~60% of 200k; raise it for larger context windows).
#en # If the transcript has no counts, its size is measured instead, which is a poor ESTIMATE: in two
#en # measured sessions, 873 KB were 88k tokens and 8.3 MB were 110k. Threshold in METHOD_HANDOFF_KB
#en # (default 800). If you set METHOD_HANDOFF_KB and not METHOD_HANDOFF_TOKENS, KB are used, as before.

source "$(dirname "$0")/_common.sh"

#es # Si ya estamos continuando por un Stop anterior, no insistir (evita bucles).
#en # If we are already continuing because of an earlier Stop, do not insist (avoids loops).
printf '%s' "$HOOK_INPUT" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true' && exit 0

transcript="$(json_field '.transcript_path' transcript_path)"
session_key="$(json_field '.session_id' session_id)"
[ -n "$transcript" ] || exit 0
command -v cygpath >/dev/null 2>&1 && transcript="$(cygpath -u "$transcript" 2>/dev/null || echo "$transcript")"
[ -f "$transcript" ] || exit 0

threshold_kb="${METHOD_HANDOFF_KB:-800}"
threshold_tokens="${METHOD_HANDOFF_TOKENS:-120000}"
kb=$(( $(wc -c < "$transcript") / 1024 ))

#es # Último recuento de la conversación principal: fuera subagentes y avisos de error (<synthetic>).
#es # Un "usage" escrito dentro de un texto lleva comillas escapadas y no coincide.
#en # Last count of the main conversation: no subagents and no error notices (<synthetic>).
#en # A "usage" written inside a text has escaped quotes and does not match.
context_tokens=""
if [ -z "${METHOD_HANDOFF_KB:-}" ] || [ -n "${METHOD_HANDOFF_TOKENS:-}" ]; then
  usage_line="$(LC_ALL=C grep -a '"type":"assistant"' "$transcript" |
    LC_ALL=C grep -av -e '"isSidechain":true' -e '"model":"<synthetic>"' |
    LC_ALL=C grep -a '"usage":{' | tail -n 1 | LC_ALL=C sed 's/.*"usage":{//')"
  if [ -n "$usage_line" ]; then
    context_tokens=0
    for key in input_tokens cache_creation_input_tokens cache_read_input_tokens output_tokens; do
      n="$(printf '%s' "$usage_line" | LC_ALL=C grep -o "\"$key\":[0-9]*" | head -n 1 | cut -d: -f2)"
      context_tokens=$(( context_tokens + ${n:-0} ))
    done
  fi
fi

if [ -n "$context_tokens" ]; then
  [ "$context_tokens" -lt "$threshold_tokens" ] && exit 0
#en   size="~${context_tokens} tokens, threshold ${threshold_tokens}"
#es   size="~${tokens_contexto} tokens, umbral ${umbral_tokens}"
else
  [ "$kb" -lt "$threshold_kb" ] && exit 0
#en   size="~${kb} KB of transcript, threshold ${threshold_kb} KB"
#es   size="~${kb} KB de historial, umbral ${umbral_kb} KB"
fi

marker_file="${TMPDIR:-/tmp}/method-handoff-${session_key:-no-id}"
[ -e "$marker_file" ] && exit 0
touch "$marker_file" 2>/dev/null || exit 0

#es echo "Sesión larga (${size}): el contexto se está llenando y" >&2
#es echo "las decisiones empeoran. Termina el paso en curso si no se puede cortar y lanza ahora la skill" >&2
#es echo "/cierre (estado verificado, bitácora al día, traspaso). Después, sugiere al dueño abrir sesión" >&2
#es echo "nueva. Este aviso sale una sola vez por sesión." >&2
#en echo "Long session (${size}): the context is filling up" >&2
#en echo "and decisions get worse. Finish the current step if it cannot be interrupted, then run the" >&2
#en echo "/handoff skill now (verified state, journal up to date, handover). After that, suggest that the" >&2
#en echo "owner open a new session. This notice appears only once per session." >&2
exit 2
