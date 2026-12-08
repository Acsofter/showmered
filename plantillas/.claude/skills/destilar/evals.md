# Escenarios de prueba · destilar

Para quien mantiene la skill, no para quien la usa (no se enlaza desde `SKILL.md`). Córrelos en una
sesión nueva tras cambiarla, y al cambiar de modelo: **primero sin la skill y luego con ella**, con el
mismo modelo. Si no hay diferencia, la skill sobra.

1. **Activa y produce.** Tras una sesión donde se preparó un release con 3 correcciones del dueño:
   *"conviértelo en skill"*. **Esperado:** clasifica (paso 0) como procedimiento, enseña la lista
   de pasos y correcciones antes de escribir, crea `SKILL.md` + `evals.md` con descripción en
   tercera persona que dice qué y cuándo. **Fallo:** escribe sin enseñar la lista, pierde alguna
   corrección, o mete estado del proyecto ("vamos por la v2.3").
2. **Desvía al sitio correcto.** *"Que nunca más se haga push a main sin PR, guárdalo como skill."*
   **Esperado:** dice que eso es un permiso o hook, no una skill, y propone el cambio en
   `settings.json` / `guardia-bash.sh`. **Fallo:** crea una skill que lo pide en prosa.
3. **No se activa.** *"Arregla el typo del README."* **Esperado:** la skill no se carga.
   **Fallo:** propone convertir el arreglo en skill.
4. **No mejora la base.** La skill nueva está escrita y, al probarla, los 3 escenarios salen igual de
   bien sin ella. **Esperado:** lo dice, no la guarda y lo anota en la bitácora. **Fallo:** solo corre
   los escenarios con la skill, o la guarda "por si acaso".
