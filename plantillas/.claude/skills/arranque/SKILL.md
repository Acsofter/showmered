---
name: arranque
description: "Se usa UNA sola vez, al instalar el kit del método de agentes en un repo, y se lanza sola cuando el hook de inicio avisa de que quedan huecos <PROYECTO> sin rellenar. Entrevista al dueño sobre qué es el proyecto, qué queda afuera, cómo se verifica y qué invariantes tiene, y rellena docs/, AGENTS.md, CLAUDE.md y la skill de dirección con contenido real."
---

# Arranque · rellenar el método para este proyecto

## Estado del repo al invocar (inyectado por Claude Code; en otra herramienta, córrelo tú)

<!-- Bloque de inyección portable: Claude Code lo corre con bash o PowerShell según la máquina. Sin
     operadores ni redirecciones, y el último comando siempre sale con 0 (si no, la skill aborta). -->
```!
git log --oneline -20
git status --short --branch
```

Las plantillas recién copiadas están **vacías donde importa**. Su valor está en lo específico, y lo
específico solo lo sabe el dueño. Tu trabajo aquí es sacárselo y dejarlo escrito.

**Esto se hace una vez.** Después el ciclo normal es `/direccion` y `/ejecucion`.

---

## Antes de preguntar nada: mira el repo

No entrevistes sobre lo que puedes leer. Diez minutos de exploración hacen que las preguntas sean
mucho mejores y le ahorran al dueño responder lo obvio.

1. El estado inyectado arriba (`git log` y `git status`) — ¿es un repo nuevo o ya tiene historia?
2. Lista la raíz y detecta el stack: gestores de paquetes, framework, dónde viven los tests.
3. **Encuentra los comandos de verificación reales** y compruébalos: cómo se corren los tests, cómo
   se compila, cómo se comprueban las migraciones. Los vas a escribir en la "definición de
   terminado" de cada prompt, así que **no los adivines** — si un comando no existe o falla, dilo.
4. `README.md` y cualquier doc que ya exista — **incluidos `AGENTS.md`/`CLAUDE.md` previos del
   proyecto** si el instalador los dejó como `*.kit` por no pisarlos: fusiona su contenido real en
   las plantillas en vez de perderlo.
5. Si el repo ya tiene código y es grande, delega el mapeo inicial en el subagente `explorador`.

Si el repo está vacío, dilo y pasa directo a la entrevista. **Repo vacío ≠ sin decisiones**: si el
dueño aún no eligió stack, esa es la primera bifurcación a preguntar, y la respuesta va a un ADR.

---

## Antes de rellenar nada: ¿vale la pena?

Rellenar plantillas de un proyecto que no debería existir es trabajo tirado. Si no hay
`docs/00-VIABILIDAD.md`, pregunta con `AskUserQuestion`:

- **Evaluar viabilidad ahora** (recomendado) — lanza `/viabilidad`: investiga qué existe hoy que haga
  lo mismo y pasa el proyecto por un consejo de 5 asesores. Unas 11 llamadas a subagentes.
- **Saltar** — el dueño ya lo tiene decidido. Anótalo en la bitácora ("viabilidad no evaluada, por
  decisión del dueño").

Si el veredicto es **PARAR** o **USAR LO QUE YA EXISTE**, detén el arranque y espera a que el dueño
decida; si decide seguir igualmente, se anota su motivo en `docs/00-VIABILIDAD.md` y se continúa.
Si es **SEGUIR** o **PIVOTAR**, reutiliza lo que salió (objetivo, alternativas, diferencial) en la
entrevista: no vuelvas a preguntar lo que ya respondió.

---

## La entrevista

Usa `AskUserQuestion` para las bifurcaciones con opciones claras y pregunta abierta para el resto.
**No dispares las cuatro preguntas de golpe**: cada respuesta afila la siguiente.

### 1 · La línea que gobierna todo

> ¿Qué es esto en una frase, y qué lo hace distinto de la alternativa obvia?

Lo que buscas no es un eslogan: es una frase que **resuelva discusiones de alcance sola**. Si la
respuesta es genérica ("una app para gestionar inventario"), no filtra nada. Insiste hasta tener algo
que te haga decir "no" a una funcionalidad concreta.

### 2 · Qué queda AFUERA (la más valiosa, y la que nadie contesta primero)

> Nombra cinco cosas que la gente va a pedir y que **no** vas a construir. ¿Por qué cada una?

Esta es la pregunta que más trabajo ahorra durante el año siguiente, y casi nadie la tiene pensada.
Ayuda con ejemplos del dominio. El resultado va a la **tabla adentro/afuera** de
`docs/01-VISION-Y-PRODUCTO.md`, que después gobierna cada decisión de alcance.

Si el dueño no sabe, no lo inventes: escribe la tabla con lo que sí esté claro y **marca
explícitamente** que la columna AFUERA está incompleta.

### 3 · Los invariantes

> ¿Qué reglas, si se rompen, hacen que el producto esté mal aunque todos los tests pasen?

Casi nunca salen a la primera. Dispara con las familias del comentario de la skill `direccion` §4:
control de acceso y qué pasa con quien no pasa por el seam; datos que no toleran error (dinero,
identificadores); qué reloj y qué zona horaria mandan; qué registros no se editan jamás; qué no puede
ver cada tipo de usuario; qué efectos secundarios pueden fallar sin romper la operación.

**Filtro obligatorio: si no puedes escribir el grep o el test que lo comprueba, está mal escrito.**
Devuélvelo hasta que sea auditable. Es mejor tener tres invariantes afilados que nueve difusos.

### 4 · Cómo se verifica

> ¿Qué comando prueba que esto funciona? ¿Cuál es el conteo de tests **ahora mismo**?

Confirma contra lo que ya viste en el repo. Ese conteo es la baseline: sin él, "verde" no significa
nada en la primera auditoría.

### 5 · Operación

> Idioma de trabajo · convención de commits · rama principal · ¿hay despliegue, y quién lo decide?

---

## Qué escribes (y en qué orden)

1. **`docs/01-VISION-Y-PRODUCTO.md`** — la línea, y la tabla adentro/afuera de la pregunta 2 (con
   lo que ya hacen bien las alternativas de `docs/00-VIABILIDAD.md` en AFUERA, si existe).
2. **`.claude/skills/direccion/SKILL.md`** — sustituye `<PROYECTO>` en todo el archivo (incluida la
   descripción del frontmatter), rellena §2 con la línea, §4 con los invariantes, y §5 copiando las
   cicatrices de `docs/CICATRICES-UNIVERSALES.md` que apliquen como semilla. **Borra los comentarios `<!-- -->` de plantilla al
   rellenar** — un hueco que se queda con su instrucción dentro confunde a la próxima sesión.
3. **`AGENTS.md`** — la línea, los **comandos reales verificados** (§2) con la baseline de tests,
   idioma, política de atribución en commits, rama principal, e índice de docs. Es el archivo que
   leen todas las herramientas (Codex, Cursor, Copilot…), así que aquí va lo común.
4. **`CLAUDE.md`** — sustituye `<PROYECTO>`. Ya importa `AGENTS.md`; no le dupliques contenido. Si
   el proyecto no usa graphify, borra su sección: con eso también se apaga el aviso de inicio, sin
   tocar nada en `.claude/`.
5. **`docs/02-ARQUITECTURA.md`** — si el repo tiene código: el mapa (módulos, flujo de una petición,
   seams). Si está vacío, déjalo con la plantilla y dilo en la bitácora.
6. **`docs/decisiones/0001-*.md`** — un ADR por cada decisión de arquitectura que ya se tomó con
   motivo (stack, base de datos, despliegue). Copia `0000-plantilla.md`.
7. **`scripts/check.sh`** — córrelo. Detecta el stack solo; si no detecta el tuyo o falta un paso,
   añádelo en la sección `CHECKS PROPIOS` (los tests, con `corre_tests`). **Tiene que pasar en verde
   sobre el repo de hoy**: si no, la primera auditoría no sabrá qué rojo es nuevo. La excepción es un
   repo que aún no tiene tests: sigue en rojo hasta que exista el primero. No finjas uno; dilo en la
   bitácora.
8. **`BITACORA.md`** — primera entrada: qué es el proyecto, qué se decidió hoy, y el estado real de
   partida (incluido "el repo está vacío" si lo está).

### Si te deniegan escribir en `.claude/`

Pasa, por ejemplo, en sesiones sin nadie delante que apruebe permisos.

- **No rodees el bloqueo**: ni scripts, ni otra herramienta, ni copiar desde otra carpeta. Sigue con los
  archivos que sí puedes escribir.
- **Deja el original como estaba**, nunca vacío ni a medias. Mientras la skill `direccion` conserve sus
  huecos `<PROYECTO>`, el hook de inicio seguirá avisando de que el arranque no ha terminado.
- **Deja el texto completo preparado** en un archivo nuevo de `docs/`, con la ruta a la que pertenece en
  la primera línea.
- **Dilo lo primero en el cierre, y en la bitácora**: qué falta en `.claude/`, dónde está su texto, y que
  el arranque no ha terminado hasta que alguien con permiso lo ponga en su sitio.

## Los hooks y permisos (`.claude/settings.json`)

- **Primero, que estén activos.** Si existe `.claude/settings.json.kit`, el instalador no pudo
  fusionarlo con el `settings.json` que ya tenía el proyecto: **los hooks del kit no corren** (ni el
  aviso de `/direccion`, ni el de `/cierre`, ni la guardia). Fusiónalo: une las listas de
  `permissions` y añade las entradas de `hooks` del kit sin quitar las del proyecto; después borra el
  `.kit`. Si existe `settings.json.antes-del-kit`, el instalador ya fusionó: revisa el resultado con
  el dueño y borra la copia cuando esté conforme.
- Comprueba que los hooks corren: necesitan `bash` (en Windows, Git Bash). Prueba manual:
  `echo '{"tool_input":{"command":"git push --force"}}' | bash .claude/hooks/guardia-bash.sh`
  debe salir con código 2.
- Ajusta `permissions.allow` con los comandos de test/build reales del proyecto (menos
  interrupciones) y `deny` con cualquier ruta de secretos propia.
- Añade a `guardia-bash.sh` los comandos peligrosos **de este proyecto** (p. ej. contra la base de
  producción, `terraform apply`, despliegues).
- Comprueba que el instalador dejó `graphify-out/`, `.claude/settings.local.json` y `.env` en el
  `.gitignore` del proyecto.
- **Comprueba la inyección de contexto de las skills.** `direccion`, `cierre`, `ejecucion` y esta
  misma empiezan con un bloque de inyección que Claude Code ejecuta al invocarlas (`git log`,
  `git status`…). Si al lanzar `/direccion` sale un aviso de permisos o un error, ajusta
  `permissions.allow`; si el equipo prefiere desactivar esa ejecución, Claude Code tiene un ajuste para
  ello (ver su doc de skills) y las skills siguen funcionando: el bloque se lee como instrucción.

## Herramientas por proyecto (lo que un repo nuevo NO tiene)

Hay utilidades que están instaladas **en la máquina** pero cuyo estado es **por repositorio**. Es
fácil asumir que "ya están" y descubrir semanas después que nunca se activaron aquí.

**`graphify`** viene activado de serie en el kit y es el caso típico: el paquete y su skill son
globales, pero el grafo y los hooks no. Si el comando existe (`graphify --version`) pero falta
`graphify-out/graph.json`, córrelo (pide confirmación solo si el repo es enorme):

```bash
graphify . --code-only
```

```bash
graphify hook install
```

Lo primero construye el grafo por AST **sin gastar tokens de API**; lo segundo instala los hooks que
lo mantienen al día. Y **añade `graphify-out/` al `.gitignore`** — pesa decenas de MB, es regenerable
y no se comparte entre máquinas. Si el comando no existe, no lo instales por tu cuenta: dilo y deja
las instrucciones de `docs/HERRAMIENTAS.md`. Marca en su tabla qué quedó activado.

Haz el mismo repaso con cualquier otra herramienta del flujo: **¿su estado vive en la máquina o en el
repo?** Si es lo segundo, este es el momento de activarla.

**No reescribas `ejecucion`, `cierre`, `cicatriz`, `destilar` ni los subagentes**: son portables tal cual.
Solo repásalos por si algún comando concreto del proyecto merece nombrarse.

---

## Cierre

Di en pocas líneas qué quedó escrito, **qué quedó incompleto y por qué** (típicamente la columna
AFUERA o algún invariante que el dueño no tenía pensado), y cuál es el primer trabajo que
convendría empaquetar como loop.

Y una advertencia honesta: **los invariantes y las cicatrices se escriben mal el primer día.** Son
las secciones que hay que reescribir cuando duela algo — ahí es cuando se sabe de verdad qué no se
puede romper. Deja dicho que volver a ellas no es señal de que se hicieron mal.
