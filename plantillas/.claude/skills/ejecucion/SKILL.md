---
name: ejecucion
description: "Conduce el ciclo de trabajo delegado: decisión escrita en docs/ → prompt-*.md en formato loop → un agente ejecuta UN ítem → auditoría dura → merge. Se usa para preparar un prompt de ejecución nuevo, para revalidar un ítem del backlog contra el código actual antes de delegarlo, para retomar un loop a medias, o para auditar lo que un agente entregó antes de mergear. Distinta de la skill `loop` de serie, que solo repite un comando cada N minutos."
argument-hint: "[docs/prompt-<tema>.md | auditar <rama>]"
---

# El ciclo de loop-prompt

El trabajo grande **no se ejecuta en la sesión de dirección**. Se decide, se escribe, se delega a un
agente que corre en loop, y **se audita antes de mergear**. Esta skill es ese ciclo.

Las cinco fases, y ninguna se salta:

```
1. DECIDIR      la decisión vive en docs/, no en el chat — y si el ítem ya
                existía, revalidarlo contra el código de HOY antes de delegar
2. EMPAQUETAR   docs/prompt-<tema>.md: backlog ordenado por dependencias
3. DELEGAR      el agente hace UN ítem, UN commit, marca [x], y para
4. AUDITAR      corro la suite YO; el reporte del agente no es evidencia
5. MERGEAR      solo después de 4
```

## Entrada

Argumentos: «$ARGUMENTS» (vacío = ninguno).

- **Un `docs/prompt-*.md`** → léelo entero y ve a la fase que toque: revalidar el siguiente ítem
  pendiente (1b) antes de delegarlo, o auditar el último que se marcó (4).
- **`auditar <rama>`** → fase 4 directa sobre esa rama.
- **Vacío** → mira los ítems pendientes de abajo y pregunta al dueño cuál toca, o si es un loop nuevo.

<!-- Bloque de inyección portable: Claude Code lo corre con bash o PowerShell según la máquina. Sin
     operadores ni redirecciones, y el último comando siempre sale con 0 (si no, la skill aborta). -->
```!
git grep --untracked -n -e "^### \[ \]" -- "docs/prompt-*.md" ":(exclude)docs/prompt-EJEMPLO.md"
git status --short --branch
```

**El estado no vive aquí.** Qué loops hay abiertos y por dónde van está en `BITACORA.md` y en las
casillas de los propios `docs/prompt-*.md`. Esta skill codifica el **método**, no las coordenadas.

---

## Fase 1 · Decidir

Hay dos entradas a esta fase, y **la segunda es la que más rinde**.

### 1a · Loop nuevo: ¿esto merece un loop?

Un loop cuesta preparar el prompt, revisar y mergear. No lo montes para un fix de tres líneas — eso
se hace y ya. El loop gana cuando hay **varios ítems con dependencias entre sí** y el trabajo es
largo o repetitivo.

**Si van a paralelizarse, párate a pensarlo.** Ítems secuencialmente dependientes (el 2 hereda del 1,
el 3 del 2) **no se paralelizan**: dan conflictos. Un agente secuencial con puerta de revisión es lo
correcto para cualquier código con consecuencias.

La decisión de producto/arquitectura se escribe en el **doc que corresponda**, **una sola fuente de
verdad**, y se resume en `BITACORA.md`. El prompt **apunta** a ese doc; no lo recita. Si el prompt y
el doc se contradicen dentro de un mes, el que miente es el prompt.

### 1b · Ítem que ya existe: revalidarlo contra el código de HOY

**Nunca delegues un ítem sin releerlo contra el código actual.** El ítem se escribió cuando el
backlog entero era hipotético; los ítems que corrieron antes movieron el terreno debajo. Un ítem que
describe un mundo que ya no existe manda al agente a hacer lo incorrecto con toda la diligencia.

Qué mirar, en este orden:

1. **Las notas que los ítems anteriores le dejaron** dentro del propio `prompt-*.md`. Son deuda
   dirigida a este ítem por quien la creó.
2. **Si el problema que el ítem describe todavía existe.** El caso más caro: el ítem diagnosticaba
   una causa, y mientras tanto **el problema se arregló por otra vía** — normalmente porque la causa
   real era otra. Implementarlo entonces produce trabajo redundante sobre un problema inexistente.
   Si la premisa depende de algo que solo sabe quien lo reportó, **pregúntale**.
3. **Quién usa todavía lo que el ítem manda retirar.** Un `grep` de cada símbolo antes de prometer
   que se borra. Casi siempre queda un consumidor que el ítem no anticipaba, y entonces el ítem
   tiene que decir **qué se retira y qué no**, o el agente rompe algo o se come el ítem siguiente.
   **Pero un `grep` dice quién llama, no qué pasa si lo llaman.** No clasifiques un consumidor
   como *legacy inerte* por leerlo: **ejecútalo**.
4. **Qué destapó el ítem anterior sin romperlo.** Es el hallazgo más valioso y el menos evidente:
   código que era correcto bajo la regla vieja y quedó **diciendo lo contrario** de la nueva. No lo
   rompió nadie y por eso ningún test se puso rojo.
5. **Las coordenadas caducadas:** conteos de baseline, precios, rutas, referencias `archivo:línea`.
   Refréscalas al tocar el archivo; una baseline vieja hace que "verde" no signifique nada.

**Reproduce antes de reescribir.** Si crees que hay un fallo, escríbele un test desechable y velo
**rojo** contra la rama principal antes de tocar el prompt. Vale lo mismo que en la fase 4: leer
código sugiere, un test rojo demuestra. Bórralo después; su sitio definitivo es el ítem, escrito por
quien lo ejecute.

**Cuando la revalidación encuentra un bug que no es del ítem**, decide por **dónde vive**:

- **Vive en el código que el ítem va a reescribir de todos modos** → entra como sub-ítem, marcado
  **BLOQUEANTE** y de primero. Sacarlo aparte crearía dos PRs peleándose por el mismo archivo.
- **Vive lejos** → su propio fix, con su test de regresión, **antes** de delegar. No lo metas de
  polizón en un ítem que dice otra cosa: el commit mentiría sobre lo que hizo.
- **Nunca**: anotarlo y seguir. Un bug conocido y no arreglado es peor que uno ignorado, porque ya
  no hay excusa.

Y cuando reescribas o cierres un ítem, **dilo dentro del ítem y explica por qué**. Quien lo ejecute
tiene que saber que el alcance cambió y que no está alucinando al ver algo distinto de lo acordado.
Un ítem cerrado sin implementar se marca `[x]` con la explicación completa — no se borra: la próxima
sesión volvería a proponerlo.

---

## Fase 2 · Empaquetar el prompt

Vive en `docs/prompt-<tema>.md`. Si ya hay otros en el repo, **léete uno completo antes de escribir
el tuyo**, no lo derives de memoria. El molde comentado está en `docs/prompt-EJEMPLO.md`.

### Anatomía

1. **Título** `# Prompt LOOP · <qué se consigue>`.
2. **La regla del loop, arriba del todo, en cita:** cada corrida hace **UN** ítem, escribe sus tests,
   hace **UN** commit, marca `[x]` en ese mismo commit, y **para**. No adelanta ítems.
3. **Contexto y decisión ya tomada.** Qué se decidió, **por qué**, y de forma explícita: **no la
   re-litigues**. Un agente sin este párrafo re-abre el debate o "mejora" la decisión por su cuenta.
   Si el código viejo sirve, dile **dónde criblarlo** (`git log -- <archivo>`) en vez de dejar que lo
   reinvente.
4. **Estado de partida verificado.** Lo que ya comprobaste contra el código, con referencias
   concretas, marcado como *"no lo re-investigues"*. Ahorra media corrida y evita que el agente
   llegue a una conclusión distinta de la tuya sobre el mismo archivo.
5. **Alcance negativo.** Lo que **NO** entra, dicho con todas las letras. Es la sección que más
   trabajo ahorra: sin ella el agente estira el alcance con buena intención.
6. **Reglas duras**, numeradas. Aquí va **solo los invariantes que este trabajo roza**, no la lista
   entera: una regla que no aplica es ruido que tapa la que sí. Más las permanentes del repo
   (idioma, formato de commits, bitácora obligatoria, herramientas a actualizar tras tocar código).
7. **Arranque de cada corrida.** Lo primero que hace el agente: leer la bitácora y el `git log`,
   correr la puerta rápida (`scripts/check.sh --rapido`) y **confirmar que la base está verde**. Si
   ya estaba rojo, para y lo reporta: si no, el ítem hereda un fallo ajeno y la auditoría culpa a
   quien no era.
8. **Criterios de aceptación por ítem**, comprobables, en forma
   `CUANDO <situación>, el sistema DEBE <resultado observable>` (estilo EARS). Cada criterio se
   convierte en al menos un test. Un criterio que no se puede convertir en test está mal escrito.
9. **Definición de "terminado", por ítem.** Concreta y comprobable. La forma que funciona:
   *test que falla antes y pasa después · suite completa verde **con el conteo real** · migraciones
   limpias · build verde si tocó la interfaz · doc actualizado · bitácora · casilla `[x]` · **un**
   commit · **para**.* Pide que diga **cómo** verificó, no que "debería funcionar".
10. **Backlog** `### [ ] N · <título>`, **ordenado por dependencias**, cada ítem con qué tocar, qué
   tests y **su mensaje de commit ya redactado**. Si el orden entre dos ítems importa por seguridad
   o corrección, **dilo explícitamente y di por qué** — un agente que no sabe que el orden importa lo
   reordena por conveniencia.
11. **Al terminar:** suite completa, conteo real, y —importante— *si algo quedó a medias o la decisión
   choca con el código real, **dilo en la bitácora**; no lo tapes con una casilla*.

### El ítem que no se puede hacer como está escrito

Pasa, y es sano. Cuando un ítem pide algo que rompería otro que aún no ha corrido, lo correcto es que
el agente **haga la parte que sí corresponde, deje lo demás intacto, y escriba la deuda como nota
dentro del propio `prompt-*.md`**, dirigida al ítem que la hereda. Pide esto explícitamente en las
reglas duras. Un agente que "completa" el ítem rompiendo lo que vendrá después hace más daño que uno
que se para.

---

## Fase 3 · Delegar

Un agente, secuencial, en su propia rama, con PR. Un ítem por corrida.

Formas de lanzarlo, de más a menos supervisada:

- **Sesión interactiva aparte** (otra pestaña o un worktree: `git worktree add ../<repo>-<tema>
  -b <tema>`), pegándole: *"Lee `docs/prompt-<tema>.md` y haz el siguiente ítem pendiente."*
- **Sin cabeza**, una corrida por invocación: `claude -p "Lee docs/prompt-<tema>.md y haz el
  siguiente ítem pendiente."`. Repetirla en bucle solo tiene sentido si cada corrida para sola y
  tú revisas entre una y otra; un bucle sin puerta acumula errores igual que un backlog de 7 ítems.
- **Agente en la nube / CI** sobre una rama: igual, un ítem por ejecución, con PR.

**No edites los mismos archivos mientras el loop corre.** Las escrituras concurrentes pisan ediciones
en silencio; lo caza un test rojo, no la revisión. **Paralelo** solo entre loops que no comparten
archivos, cada uno en su worktree.

**El agente solo toca la casilla de su ítem.** No reescribe, reordena ni "mejora" otros ítems del
prompt; si cree que otro ítem está mal, deja una nota dirigida a él. Un agente que edita su propio
contrato acaba con un contrato que dice lo que hizo.

---

## Fase 4 · Auditar (la fase que justifica todo el ciclo)

La checklist completa, con su orden y su formato de salida, vive en
[`auditoria.md`](auditoria.md). **Léela entera antes de auditar**: es la misma que usa el subagente
`auditor`, y es la única copia.

Lo que no se negocia, aunque tengas prisa:

- **Diff entero contra la base de la rama**, y **qué tests se borraron**, no solo cuáles se añadieron.
- **La suite la corres tú**, y el conteo cambia de forma explicable respecto a la baseline.
- **Lo que sospeches, en un test rojo**: leer código sugiere, un test rojo demuestra.
- **Los pendientes que el agente declaró** son su punto ciego: empieza por ahí.

**Paraleliza la revisión, no la conclusión.** Lanza el subagente `auditor` (checklist completa) y
`fallos-silenciosos` en paralelo sobre la rama mientras tú lees el diff. Sus hallazgos son
**candidatos**: cada uno se confirma con un test o un comando antes de devolverlo al agente. Un
revisor con contexto limpio encuentra cosas que tú, que escribiste el prompt, ya no ves.

Si **gstack** está instalado, su `/review` sustituye al subagente `auditor` en la revisión del diff
(está medido; ver `docs/HERRAMIENTAS.md`). El resto de esta fase no cambia: tú corres la suite y
compruebas el alcance negativo y los invariantes del proyecto, que gstack no conoce.

Para auditar sin ensuciar la rama principal, usa un **worktree** de la rama del PR. Acuérdate de
retirarlo al terminar: mientras exista, retiene la rama y el borrado tras el merge falla.

**Si encuentras un fallo:** arreglarlo tú (fix corto, con su test de regresión) o devolverlo al agente
son ambas válidas. Decide por quién está escribiendo esa rama **ahora mismo** — si el agente sigue
vivo en ella, devuélveselo; si está ocioso, cuesta menos parchear.

**Si el fallo es del agente y se repite, corrige el kit.** `/cicatriz` es para bugs del producto; esto es
para la forma de trabajar: no corrió la suite, se salió del alcance, ignoró una regla.

- **Una vez** → se corrige el trabajo y se anota en `BITACORA.md`. El kit no se toca.
- **El mismo fallo en 2 o más corridas** → se cambia **una** cosa del kit, con el mecanismo más barato
  que sirva: afinar la skill que ya cubre ese paso, un script si el paso es mecánico, un subagente si
  necesita contexto limpio, un hook si el texto ya era claro y aun así se ignoró. Añadir texto a
  `AGENTS.md` o `CLAUDE.md` es la **última** opción: lo paga cada sesión.
- **Se anota en `docs/MEJORAS-KIT.md`**, citando las corridas donde pasó. El veredicto se rellena
  después, cuando haya corridas nuevas que mirar.

---

## Fase 5 · Mergear

Solo con la suite verde corrida **por ti**, la casilla marcada, la bitácora escrita y el desvío
—si lo hubo— documentado.

**La rama lleva días abierta: `BITACORA.md` va a chocar.** Es el conflicto esperado, no un problema —
las dos entradas son aditivas y se quedan **ambas**, la más reciente arriba. Resuélvelo en la rama
(trae la principal a ella) en vez de pelearlo en el merge, y **vuelve a correr la suite del área
después de resolver**: un conflicto mal cerrado no lo ve nadie hasta que es tarde.

Tras el merge: retira el worktree de revisión y **actualiza la baseline de conteo** en el
`prompt-*.md` — si no, el próximo ítem compara contra un número muerto y "verde" deja de significar
nada.

**Terminar un ítem no es desplegar.** El despliegue es su propia decisión, del dueño, y espera a que
el loop entero cierre.
