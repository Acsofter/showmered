#!/usr/bin/env bash
#es # Stop: cuando la sesión ya es larga, pide UNA vez por sesión que se lance /cierre.
#es # Código 2 = Claude no termina el turno y recibe el mensaje de stderr como siguiente instrucción.
#es #
#es # Por qué: "cuando el contexto pase de ~60 %, /cierre" escrito en prosa se olvida justo cuando más
#es # falta, porque una sesión saturada es la que peor recuerda sus propias reglas.
#es #
#es # Es una ESTIMACIÓN: los hooks no ven el % de contexto, así que se mide el tamaño del historial
#es # (transcript). Los KB no equivalen a una cantidad fija de tokens: en una sesión medida, 873 KB eran
#es # unos 88k tokens, así que puede saltar pronto. Ajusta con METODO_CIERRE_KB (por defecto, 800 KB).
#en # Stop: once the session is long, asks ONCE per session for /handoff to be run.
#en # Exit code 2 = Claude does not end its turn and gets the stderr message as its next instruction.
#en #
#en # Why: "when context goes past ~60%, /handoff" written as prose is forgotten exactly when it matters
#en # most, because a saturated session is the one that remembers its own rules worst.
#en #
#en # It is an ESTIMATE: hooks cannot see the context %, so this measures the size of the transcript.
#en # KB do not map to a fixed number of tokens: in one measured session, 873 KB were about 88k tokens, so
#en # it may fire early. Set the threshold with METHOD_HANDOFF_KB (default 800 KB).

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
kb=$(( $(wc -c < "$transcript") / 1024 ))
[ "$kb" -lt "$threshold_kb" ] && exit 0

marker_file="${TMPDIR:-/tmp}/method-handoff-${session_key:-no-id}"
[ -e "$marker_file" ] && exit 0
touch "$marker_file" 2>/dev/null || exit 0

#es echo "Sesión larga (~${kb} KB de historial, umbral ${umbral_kb} KB): el contexto se está llenando y" >&2
#es echo "las decisiones empeoran. Termina el paso en curso si no se puede cortar y lanza ahora la skill" >&2
#es echo "/cierre (estado verificado, bitácora al día, traspaso). Después, sugiere al dueño abrir sesión" >&2
#es echo "nueva. Este aviso sale una sola vez por sesión." >&2
#en echo "Long session (~${kb} KB of transcript, threshold ${threshold_kb} KB): the context is filling up" >&2
#en echo "and decisions get worse. Finish the current step if it cannot be interrupted, then run the" >&2
#en echo "/handoff skill now (verified state, journal up to date, handover). After that, suggest that the" >&2
#en echo "owner open a new session. This notice appears only once per session." >&2
exit 2
