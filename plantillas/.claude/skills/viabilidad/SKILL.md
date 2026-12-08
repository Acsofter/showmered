---
name: viabilidad
description: "Somete un proyecto (nuevo o ya empezado) a un consejo de 5 asesores independientes, con revisión cruzada anónima y veredicto final: SEGUIR, PIVOTAR, USAR LO QUE YA EXISTE o PARAR. Antes del debate investiga qué existe hoy que haga lo mismo, con fuentes. Deja el veredicto en docs/00-VIABILIDAD.md con criterios de parada. Se usa al arrancar un proyecto, cuando el dueño pregunta '¿vale la pena?', '¿ya existe algo así?', '¿sigo o lo dejo?', o ante un pivote grande."
argument-hint: "[idea o proyecto a evaluar, si no es el de este repo]"
---

# Viabilidad · ¿vale la pena construir esto?

Un solo agente que opina sobre tu idea tiende a darte la razón. Este consejo existe para lo
contrario: que la idea pase por cinco miradas que chocan entre sí, **sobre evidencia** y no sobre
imaginación, y salga con una decisión que se pueda sostener o tumbar con datos.

Lo que se evalúa: «$ARGUMENTS» (vacío = el proyecto de este repo).

**Es caro** (unas 11 llamadas a subagentes). Vale para decisiones de semanas o meses de trabajo, no
para elegir una librería.

---

## 1. El objetivo del dueño (una sola pregunta, y no se salta)

El mismo proyecto es "pararlo" como negocio y "seguir" como aprendizaje. Sin esto el veredicto no
significa nada. Pregunta con `AskUserQuestion`, opciones:

- **Negocio** — tiene que tener usuarios que paguen o un retorno.
- **Herramienta propia / del equipo** — tiene que ahorrar más de lo que cuesta mantenerlo.
- **Aprendizaje o portafolio** — el valor está en hacerlo, no en que nadie lo use.
- **Open source / comunidad** — tiene que atraer uso y contribuciones.

Más, si no está claro: **para quién**, y **cuánto tiempo** está dispuesto a poner (horas/semana).

En un proyecto **existente y parado**, pregunta también **por qué se paró** y si el dueño lo usa él
mismo. Sin eso el consejo especula sobre la señal más importante que hay (en la primera prueba real,
las cinco revisiones cruzadas señalaron que faltaba).

## 2. Expediente de evidencia (antes de que nadie opine)

Es lo que más mejora el resultado: los asesores debaten sobre hechos. Reúne, y **cita la fuente de
cada cosa**:

**a. Qué es hoy el proyecto.**
- Nuevo: la idea en 3 frases, de boca del dueño.
- Existente: `README`, `docs/01-VISION-Y-PRODUCTO.md` si existe, `BITACORA.md`, número de commits y
  fechas del primero y el último, y qué funciona hoy de verdad (córrelo si se puede). Si el repo es
  grande, delega el mapeo en el subagente `explorador`.

**b. Qué existe hoy que haga lo mismo.** La pregunta que más se esquiva. Investiga en la web (o
delega en un subagente con búsqueda): productos, proyectos open source, funciones de herramientas
grandes que ya lo cubren, y la alternativa "no hacer nada" (hoja de cálculo, proceso manual). Para
cada una: qué hace, precio o licencia, señales de vida (último release, usuarios, estrellas) y **en
qué se queda corta para este dueño**. Mínimo 3, o di explícitamente que buscaste y no hay.

Sin acceso a la web, dilo en el expediente y marca esta sección **no verificada**: un "no existe
nada parecido" sin búsqueda es la alucinación más cara de todo el proceso.

**c. Coste estimado** de llegar a algo útil; en un proyecto existente, de **terminarlo** (no lo ya
gastado).

**d. Si el objetivo es negocio:** economía unitaria aproximada (coste por usuario —hosting, APIs de
pago, IA— frente a un precio realista en el mercado objetivo), **cómo se cobraría** allí (pasarela,
moneda), y **cómo llegarían los primeros 10 usuarios** (¿el dueño tiene red?). Lo que no se sepa, se
marca **no verificado**: es justo lo que el veredicto debe mandar a averiguar.

El expediente es corto (≤ 1 página) y neutral: sin tu opinión.

## 3. El consejo

Los prompts exactos de las tres rondas están en [`consejo.md`](consejo.md). Léelo entero antes de
lanzar nada.

1. **Cinco asesores en paralelo**, subagentes **en frío**: reciben solo el expediente y el objetivo,
   no esta conversación (si no, heredan tu sesgo). Escéptico, Primeros principios, Cartógrafo de
   alternativas, Ejecutor, Expansionista.
2. **Revisión cruzada anónima**, cinco revisores en paralelo, con las respuestas barajadas como A–E.
   Pásalas **literales**, no resumidas: resumir es editorializar, y los revisores juzgan tu resumen
   en vez de al asesor.
3. **Presidente**: sintetiza y decide. Puede ir contra la mayoría si el argumento lo sostiene.

Un modelo medio basta para asesores y revisores; el presidente, el principal.

## 4. Reglas que hacen honesto el veredicto

- **Lo ya gastado no cuenta.** En un proyecto existente la pregunta es *"sabiendo lo que sé hoy,
  ¿lo empezaría?"* y *"¿cuesta menos terminarlo que adoptar la alternativa?"*.
- **"Ya existe" no basta para parar.** Lo es si la alternativa cubre el objetivo del paso 1 sin la
  carencia concreta del dueño. Si la carencia es real y pequeña, a veces la respuesta es contribuir
  a la alternativa o construir solo esa pieza.
- **Nada de "depende".** Uno de cuatro: **SEGUIR**, **PIVOTAR** (con el reencuadre concreto),
  **USAR LO QUE YA EXISTE** (cuál y para qué), **PARAR** (y cómo: archivar, dejarlo como portafolio,
  abrir el código). Con confianza alta, media o baja.
- **La prueba más barata primero.** Si el veredicto depende de algo no verificado, el primer paso es
  el experimento más barato que lo resuelve (probar la pieza clave con 20 casos reales, hablar con 10
  usuarios) **antes** de desplegar o construir más.
- **Qué evidencia cambiaría el veredicto.** Si no se puede decir, el veredicto es una opinión.
- **Criterios de parada**, si sale SEGUIR o PIVOTAR: 2-3 señales observables con fecha (*"si el
  <fecha> no hay 5 personas usándolo cada semana, se para"*). Es lo que evita el proyecto zombi.

## 5. Escríbelo donde vive

1. **`docs/00-VIABILIDAD.md`** con el molde [`plantilla-veredicto.md`](plantilla-veredicto.md). Si
   ya existe, la evaluación nueva va **arriba** y la anterior se conserva debajo: cómo cambió el
   veredicto también es información.
2. **`BITACORA.md`**: el veredicto en una línea, por qué, y qué se descartó.
3. Si sale SEGUIR o PIVOTAR, alimenta `docs/01-VISION-Y-PRODUCTO.md`: el diferencial frente a las
   alternativas, y la columna **AFUERA** (lo que otros ya hacen bien no se construye).
4. En el chat, el veredicto completo en markdown (estructura del molde, sin el expediente).

**El veredicto lo toma el dueño.** El consejo recomienda; si el dueño decide otra cosa, se escribe en
el mismo doc con su motivo, y se sigue.

## 6. Cuándo se vuelve a correr

- Al llegar la fecha de un criterio de parada (`/direccion` los revisa al abrir sesión).
- Ante un pivote grande, o cuando aparece una alternativa nueva que cambia el mapa.
- No más de una vez por trimestre sin uno de esos motivos: re-evaluar cada semana es otra forma de
  no avanzar.
