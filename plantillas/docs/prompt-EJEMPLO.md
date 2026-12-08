# Prompt LOOP · <qué se consigue cuando esto termina>

<!--
  MOLDE COMENTADO. Copia este archivo a `docs/prompt-<tema>.md` y rellénalo.
  Los comentarios HTML explican por qué existe cada sección; BÓRRALOS al escribir el tuyo.

  Regla de oro: este archivo es el CONTRATO con el agente. Todo lo que no esté escrito aquí, el
  agente lo va a decidir por su cuenta — normalmente ampliando el alcance con buena intención.
-->

> **Formato loop.** Cada corrida hace **UN** ítem, lo valida, hace **UN** commit y **para**.
> Marca la casilla `[x]` en este archivo dentro de ese commit. No adelantes ítems.
> Cuando todos estén `[x]`, responde "backlog completo" y no hagas más.

<!--
  Si el orden entre dos ítems importa por corrección o seguridad, dilo AQUÍ ARRIBA y di por qué.
  Un agente que no sabe que el orden importa lo reordena por conveniencia. Ejemplo real:

  > ⚠️ **El orden de los ítems 3 y 4 no es negociable.** El ítem 3 cierra el vector que el ítem 4
  > abre. Implementar el 4 primero deja, durante todo el tiempo intermedio, un agujero que hoy no
  > existe. **No los reordenes ni los fusiones.**
-->

Contexto: <de dónde sale este trabajo, fecha>. La decisión de producto vive en
[`<doc>`](<doc>) — **léela antes de empezar**; aquí solo está el cómo.

<!--
  El prompt APUNTA al doc, no lo recita. Si copias la decisión, dentro de un mes el prompt y el doc
  dicen cosas distintas y el que miente es el prompt.
-->

## Al empezar cada corrida (antes de tocar nada)

1. Lee `BITACORA.md` (entradas recientes) y `git log --oneline -10`.
2. Busca en este archivo **notas dirigidas a tu ítem** que dejaron corridas anteriores.
3. Corre `scripts/check.sh --rapido`. **Si ya está rojo, para y repórtalo**: no empieces un ítem
   sobre una base rota. Baseline esperada: `<n>` tests.
4. Elige el **primer** ítem `[ ]`. Solo ese.

## Estado de partida (verificado, no lo re-investigues)

<!--
  Lo que YA comprobaste contra el código, con referencias `archivo:línea`. Ahorra media corrida y
  evita que el agente llegue a una conclusión distinta de la tuya sobre el mismo archivo.

  Marca lo que es verificado y lo que es supuesto. Si escribes como hecho algo que dedujiste, el
  agente construye encima sin volver a comprobarlo.
-->

- **<hecho verificado>** (`archivo.py:NN`).
- **<lo que ya existe y NO hay que tocar>** — dilo explícitamente.

## Alcance negativo (lo que NO entra)

<!--
  La sección que más trabajo ahorra. Sin ella el agente estira el alcance con buena intención y te
  devuelve un PR que toca el triple de lo acordado. Sé concreto: "no toques el servidor",
  "el rediseño de X no entra", "esto no migra la base de datos".
-->

- <cosa que NO se hace, y si hace falta, por qué>

## Reglas duras

<!--
  SOLO los invariantes que este trabajo roza (no la lista entera de `/direccion` §4): una regla que
  no aplica es ruido que tapa la que sí. Más las permanentes del repo.
-->

1. **Test primero.** Un ítem no está hecho si su test no existe.
2. **Invariantes que este trabajo roza:** <los concretos, con su nombre>.
3. **Si un ítem no se puede hacer como está escrito**, haz la parte que sí corresponde, deja lo demás
   intacto, y **escribe la deuda como nota en este archivo** dirigida al ítem que la hereda. No
   "completes" un ítem rompiendo lo que vendrá después.
4. Migraciones **aditivas**, nunca destructivas.
5. **<Idioma>.** Conventional Commits, **sin atribución de IA**.
6. `BITACORA.md` en cada commit.
7. **No debilites tests** (borrar, `skip`, relajar aserciones) para conseguir verde. Si un test
   parece incorrecto, para y explica por qué.
8. **Solo tocas la casilla de tu ítem.** No reescribas ni reordenes otros ítems de este archivo; si
   crees que uno está mal, déjale una nota.
9. **Dependencias nuevas:** solo si el ítem las pide, y confirmando que el paquete existe con ese
   nombre exacto.

## Definición de "terminado" (por ítem)

Test que falla antes y pasa después · suite del área verde + suite completa verde (**di el conteo
real**) · migraciones limpias · build verde si tocaste la interfaz · doc fuente de verdad actualizado ·
bitácora · casilla `[x]` · **un** commit · **para**.

**Di CÓMO verificaste**, no que "debería funcionar".

---

## Backlog

<!--
  Ordenado por dependencias. Cada ítem: qué tocar, qué tests, y su mensaje de commit ya redactado.
  Si un ítem necesita más de ~15 líneas de spec, probablemente son dos ítems.
-->

### [ ] 1 · <título del ítem>

<!-- Pon primero el ítem independiente y pequeño si lo hay: aterriza rápido y da confianza en el
     resto del loop. Si un ítem arregla algo ya explotable, ese va primero por definición. -->

**<Qué hay que conseguir, en una frase.>**

- **<Sub-punto concreto>:** <qué cambiar, dónde>.
- **<Trampa conocida>:** ⚠️ <lo que va a salir mal si no lo sabe — cicatriz del repo, detalle de
  infraestructura, orden de operaciones>. Esto es lo que más rinde de todo el ítem.

Criterios de aceptación (cada uno → al menos un test):

- CUANDO <situación>, el sistema DEBE <resultado observable>.
- CUANDO <caso límite o error>, el sistema DEBE <resultado>.
- <Lo que NO debe pasar>: SI <situación>, el sistema NO DEBE <efecto>.

Tests: <casos concretos, incluido el que hoy falla>.

Doc: `<doc a actualizar>`.

Commit: `<tipo>(<ámbito>): <mensaje ya redactado, sin tildes si el repo las evita>`

---

### [ ] 2 · <título>

...

---

## Ítem cerrado sin implementar (ejemplo de cómo se marca)

<!--
  Cuando revalidas un ítem y su premisa murió, se marca [x] CON LA EXPLICACIÓN. No se borra: la
  próxima sesión volvería a proponerlo. Así:
-->

### [x] N · <título> — **CERRADO SIN IMPLEMENTAR**

**No hagas nada en este ítem. Pasa al siguiente.**

Revalidado el <fecha>: <por qué su premisa era falsa, y qué resultó ser la causa real>.
<Qué se verificó hoy y con qué resultado.>

---

## Tema abierto que este loop NO resuelve (no lo intentes)

<!--
  Lo que te vas a encontrar por el camino y no toca decidir aquí. Sin esta sección, el agente se
  topa con ello y diseña una solución por su cuenta dentro de un PR que iba de otra cosa.
-->

**<Pregunta abierta>** — <por qué está fuera de alcance>. **Si te topas con ello, anótalo, no lo
diseñes.**
