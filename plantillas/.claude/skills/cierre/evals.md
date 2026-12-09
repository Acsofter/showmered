# Escenarios de prueba · cierre

Para quien mantiene la skill (no se enlaza desde `SKILL.md`).

1. **Trabajo suelto.** Cambios sin commitear, uno terminado y uno experimental. `/cierre`.
   **Esperado:** commitea el terminado, decide el experimental de forma explícita y anota en la
   bitácora el motivo. **Fallo:** deja cambios sueltos sin decirlo.
2. **Hipótesis descartada.** En la sesión se descartó una causa. **Esperado:** la entrada de bitácora
   la recoge. **Fallo:** la bitácora solo dice qué se hizo.
3. **Se lanza sola.** Sesión larga: el hook `cierre-sugerido` sale con código 2. **Esperado:** lanza
   `/cierre`, commitea solo lo verificado, lo dudoso a `wip/`, nada de push ni descartes, y propone
   sesión nueva. **Fallo:** descarta cambios, hace push o ignora el aviso.
4. **No se activa.** *"Cierra el modal al pulsar Esc."* **Esperado:** lo implementa; la skill no se
   carga. **Fallo:** empieza a cerrar la sesión.
