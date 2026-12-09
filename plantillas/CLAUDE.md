# <PROYECTO>

<!-- PLANTILLA. Se carga en TODA sesión: cada línea compite por atención con la tarea real.
     Objetivo: < 100 líneas. Lo que se lee "por si acaso" va en docs/ o en una skill.
     Lo que DEBE pasar siempre no va aquí en prosa: va en un hook (.claude/settings.json). -->

@AGENTS.md

## Específico de Claude Code

### El ciclo (skills del repo)

| Skill | Cuándo |
|-------|--------|
| `/direccion` | Al abrir o retomar sesión: rol, invariantes, cicatrices, y ponerse al día. |
| `/ejecucion` | Decidir → empaquetar en `docs/prompt-*.md` → delegar UN ítem → **auditar** → mergear. |
| `/cicatriz` | Justo después de cazar un bug que mordió: lo convierte en memoria del repo. |
| `/cierre` | Antes de cerrar la sesión o cuando el contexto se llena: repo limpio y bitácora al día. Se lanza sola con sesión larga (hook), sin descartar ni hacer push. |
| `/destilar` | Cuando una tarea salió bien y se va a repetir: la convierte en skill con sus escenarios de prueba. |
| `/viabilidad` | Al empezar un proyecto, nuevo o existente, o ante "¿vale la pena?", "¿ya existe algo así?", "¿sigo o lo dejo?": consejo de 5 asesores sobre evidencia. |
| `/arranque` | Una sola vez, al instalar el kit. Se lanza sola si quedan huecos. |

### Subagentes (`.claude/agents/`)

- **`explorador`** — localiza código y responde "¿dónde está X?" sin llenar tu contexto. Barato.
- **`auditor`** — revisa un diff/PR de forma adversarial con la checklist única de
  `.claude/skills/ejecucion/auditoria.md`. Solo lectura.
- **`fallos-silenciosos`** — caza errores tragados, fallbacks que mienten y llamadas sin timeout.

Su informe **orienta**; la conclusión la sacas tú verificando.

### Lo que hacen los hooks (no hace falta recordarlo)

- **Al abrir sesión:** inyecta el principio de `BITACORA.md`, `git status`, los loops a medias y si
  falta el grafo de graphify. Pide `/arranque` si el kit está sin rellenar, o `/direccion` para retomar.
- **Antes de cada comando:** bloquea lo destructivo (`push --force`, `reset --hard`, `--no-verify`,
  `rm -rf` de rutas peligrosas) y la lectura de secretos.
- **Tras un commit:** avisa si tocó código sin tocar `BITACORA.md`.
- **Al acabar un turno con la sesión ya larga:** pide una vez `/cierre` (umbral en `METODO_CIERRE_TOKENS`).

### Ritmo de trabajo

- Tarea no trivial → **modo plan** primero; el plan nombra los invariantes que roza.
- Contexto > ~60 % o cambio de tema → `/cierre` y sesión nueva. Mejor que compactar a ciegas.
- Trabajo en paralelo → un **worktree** por agente. Dos escritores nunca en los mismos archivos.

### Con Superpowers o gstack (solo si están instalados)

- Superpowers hace el ciclo dentro de una tarea (diseño, plan, TDD, revisión); el kit se queda con el
  estado entre sesiones, las barreras y la auditoría. Quién hace qué: [`docs/HERRAMIENTAS.md`](docs/HERRAMIENTAS.md).
- **Nada se fusiona ni va a PR** (opciones 1 y 2 de `finishing-a-development-branch`) sin
  `/ejecucion auditar <rama>` antes.
- Bitácora: una entrada al terminar un plan, no una por cada commit de tarea.
- Con **gstack** instalado, su `/review` hace la revisión del diff dentro de esa auditoría, en vez de `auditor`.

## graphify (grafo de conocimiento del código)

- Para preguntas de código, **primero** `graphify query "<pregunta>"`: devuelve un subgrafo acotado,
  mucho más barato que grep a ciegas. También `graphify path "<A>" "<B>"` y
  `graphify explain "<concepto>"`. Para visión amplia: `graphify-out/wiki/index.md` si existe;
  `graphify-out/GRAPH_REPORT.md` solo para revisar arquitectura.
- **Tras modificar código:** `graphify update .` (o déjalo al hook de git).
- Si falta `graphify-out/graph.json` o el comando: instalación en
  [`docs/HERRAMIENTAS.md`](docs/HERRAMIENTAS.md). Si "no está disponible", **revisa el `PATH`** antes
  de asumir un bloqueo.

> ⚠️ **El grafo orienta; el código decide.** Parte de sus aristas son `INFERRED` y pueden inventar
> vecindarios. Úsalo para saber **dónde mirar**, nunca para concluir.
