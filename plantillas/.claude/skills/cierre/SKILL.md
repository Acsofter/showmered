---
name: cierre
description: "Cierra una sesión dejando el repo listo para que la siguiente arranque en frío sin perder nada: estado real verificado, bitácora al día, trabajo sin commitear resuelto y un traspaso de 5 líneas. Se usa antes de terminar la jornada, al cambiar de tema, o cuando el contexto pasa de ~60 % (mejor que compactar a ciegas). Se lanza sola cuando el hook cierre-sugerido avisa de sesión larga, o cuando el dueño dice 'cierra', 'lo dejamos aquí' o 'mañana seguimos'."
---

## 0. Si te lanzaste sola (no la pidió el dueño)

Puede lanzarla un hook o tu propio criterio. En ese caso, **nada irreversible**:

- **No descartes nada.** Lo experimental o dudoso va a una rama `wip/<tema>`, nunca a la basura.
- **No hagas push, no borres ramas ni worktrees.** Eso lo decide el dueño.
- **Commits solo de lo terminado y verificado.** Si dudas de algo, pregúntalo en el traspaso.
- Si estabas a mitad de un paso que no se puede cortar, termínalo primero.

# Cierre · traspaso a la próxima sesión

La próxima sesión no tiene tu memoria. Solo tiene el repo. Todo lo que no quede escrito aquí, se
pierde — y lo que más se pierde son **las hipótesis descartadas**, que es lo que evita repetir
trabajo.

## 1. Estado real (comprobado, no recordado)

Claude Code inyecta esto al invocar la skill (en otra herramienta, corre tú los comandos):

<!-- Bloque de inyección portable: Claude Code lo corre con bash o PowerShell según la máquina. Sin
     operadores ni redirecciones, y el último comando siempre sale con 0 (si no, la skill aborta). -->
```!
git grep --untracked -n -e "^### \[ \]" -- "docs/prompt-*.md" ":(exclude)docs/prompt-EJEMPLO.md"
git grep --untracked -n -e "^ *- \[ \]" -- "docs/superpowers/plans/*.md"
git log --oneline -10
git worktree list
git status --short --branch
```

- ¿Hay cambios sin commitear? ¿Ramas o worktrees abiertos que nadie va a retomar?
- Si tocaste código en esta sesión: corre la suite del área. Anota el **conteo real**.

## 2. Resuelve lo que queda colgando

Para cada cambio sin commitear, una de tres, explícitamente:

- **Terminado y verificado** → commit.
- **A medias pero coherente** → commit en una rama `wip/<tema>` con el mensaje diciendo qué falta.
- **Experimento descartado** → se descarta, **pero** el motivo va a la bitácora. (Si te lanzaste
  sola, no: va a `wip/` y el dueño decide.)

Nunca dejes trabajo suelto en la rama principal sin decirlo.

## 3. Bitácora

Una entrada que responda, en este orden:

1. **Qué quedó hecho** (con commits).
2. **Qué se descubrió que era falso** o se descartó, y por qué. *Lo más valioso.*
3. **Qué quedó a medias** y en qué estado exacto (rama, archivo, test que falla a propósito).
4. **Siguiente paso concreto** — tan concreto que una sesión nueva pueda empezar sin preguntar.

Si cambió algo que convierte en mentira un doc (`docs/`, `AGENTS.md`, la baseline de tests),
arréglalo ahora. Un doc desactualizado es peor que no tenerlo: miente con autoridad.

Si en la sesión mordió un bug, ¿se escribió la cicatriz? Si no, `/cicatriz` antes de seguir.

## 4. Traspaso

Termina con 5 líneas como máximo para el dueño: dónde quedamos, qué está verificado, qué no, y
cuál es el primer paso de la próxima sesión. Sin repetir lo que ya está en la bitácora.
