---
name: cicatriz
description: "Convierte un bug que acaba de morder en memoria del repo: escribe la cicatriz (qué parecía · qué era · cómo se detecta) en la skill de dirección y, si se puede, la sube a test de contrato, hook o regla del check. Se usa justo después de cerrar un bug que costó tiempo, o cuando el dueño dice 'esto que no vuelva a pasar'."
argument-hint: "[qué bug mordió, en una frase]"
---

# Cicatriz · que el mismo bug no muerda dos veces

Las cicatrices son lo que más valor acumula en el repo, y la sección que **nunca** se escribe si se
deja para después. Se escriben **ahora**, con el detalle fresco.

Bug a cicatrizar: «$ARGUMENTS» (si está vacío, el último bug cerrado en esta sesión; si no hay
ninguno claro, pregunta cuál).

## 1. Reúne los hechos (no los recuerdes: compruébalos)

- **Qué parecía** — el síntoma y la primera hipótesis (que resultó falsa, casi siempre).
- **Qué era** — la causa real, con `archivo:línea` o el comando que la mostró.
- **Cómo se confirmó** — el test rojo, el log, la petición cruda.
- **Cómo se detecta la próxima vez** — la pregunta, el grep o la comprobación que la habría cazado
  en minutos.

Si algo de esto no está confirmado, dilo en la cicatriz. Una cicatriz falsa es peor que ninguna.

## 2. Sube la cicatriz por la escalera de garantías

De más débil a más fuerte. **Llega tan arriba como se pueda:**

| Nivel | Dónde | Garantía |
|-------|-------|----------|
| 1. Texto | `.claude/skills/direccion/SKILL.md` §5 | El agente *puede* leerla |
| 2. Regla en un prompt | "Trampa conocida ⚠️" en el ítem de `docs/prompt-*.md` que la roce | La lee quien toca esa zona |
| 3. Test de contrato | Suite de tests | Falla si se repite |
| 4. Puerta mecánica | `scripts/check.sh` o un hook en `.claude/hooks/` | Bloquea antes de llegar |

El nivel 1 siempre. Después pregunta: **¿se puede escribir un test o un grep que falle si vuelve?**
Si sí, escríbelo (o empaquétalo como ítem) y dilo en la cicatriz: *"Cubierta por `test_x`"*.

## 3. Escríbela

Formato en `direccion` §5 (máx. 4 líneas — si no cabe, aún no entiendes la causa):

```
- **<Título que nombra el patrón, no el incidente>.** Parecía <síntoma/hipótesis>; era <causa real>
  (`archivo:línea`). → *Cómo se detecta: <pregunta o comprobación>.* <Cubierta por: test/hook, si aplica>
```

Si el patrón **no es de este proyecto** sino de cualquiera, propón al dueño añadirlo también a
`CICATRICES-UNIVERSALES.md` del kit.

## 4. Cierra

Entrada en `BITACORA.md` (qué se creía, qué era, cómo se confirmó) y un commit
`docs(cicatriz): <patrón>` — o junto al fix si aún no se commiteó.
