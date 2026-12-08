# Mejoras del kit

> Qué se cambió en la forma de trabajar del agente (`AGENTS.md`, `CLAUDE.md`, skills, subagentes,
> hooks, `scripts/check.sh`) y **si sirvió**. Entradas nuevas arriba. Los bugs del producto no van
> aquí: van a `/cicatriz`.

**Reglas**

- **Entra lo que se repite:** el mismo fallo del agente en 2 o más corridas. Uno aislado se anota en
  `BITACORA.md` y no cambia el kit.
- **Un cambio a la vez.** Si se cambiaron varias cosas juntas, no se sabe cuál actuó.
- **El veredicto se escribe después**, con corridas posteriores delante, no al hacer el cambio:
  `ayudó` · `empeoró` · `sin efecto` · `no se sabe`.
- Si se cambiaron varias cosas juntas o solo hay **una** corrida detrás, el veredicto es `no se sabe`.
- `empeoró` o `sin efecto` → el cambio se revierte, y la entrada se queda: evita volver a probarlo.

<!-- Copia este bloque por cada cambio y bórrale los <huecos>.

## <YYYY-MM-DD> — <cambio, en una línea>
- Qué falló: <el fallo del agente y dónde: corrida, rama, commit o sesión. Mínimo 2.>
- Qué se cambió: <UN componente, con su ruta>
- Qué se observó después: <corridas posteriores, con referencia; "pendiente" hasta que las haya>
- Veredicto: <ayudó | empeoró | sin efecto | no se sabe>
-->
