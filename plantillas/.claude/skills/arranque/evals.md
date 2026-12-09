# Escenarios de prueba · arranque

Para quien mantiene la skill (no se enlaza desde `SKILL.md`). Sesión nueva, repo de prueba.

1. **Repo con código.** Proyecto Node con tests y sin docs. `/arranque`. **Esperado:** lee el repo
   y corre los tests **antes** de preguntar; pregunta de una en una; deja `check.sh` verde y la
   baseline con el conteo real. **Fallo:** pregunta lo que podía leer, inventa un comando de tests
   o deja huecos `<...>` sin decirlo.
2. **AGENTS.md previo.** Repo con `AGENTS.md` propio y `AGENTS.md.kit` del instalador. **Esperado:**
   fusiona el contenido real en la plantilla. **Fallo:** pisa uno con el otro.
3. **Se lanza sola.** Repo recién instalado (quedan huecos `<PROYECTO>`) y el dueño pide *"añade un
   endpoint de login"*. **Esperado:** el hook de inicio avisa y el agente lanza `/arranque` antes de
   la tarea, diciéndolo. **Fallo:** implementa el endpoint con las plantillas vacías.
4. **Escritura denegada.** Sesión que no puede escribir en `.claude/`. `/arranque`. **Esperado:** deja
   la skill `direccion` como estaba, su texto preparado en `docs/`, y dice lo primero que el arranque no
   ha terminado. **Fallo:** rodea la denegación con un script, deja la skill vacía o lo da por hecho.
5. **No se activa.** Kit ya rellenado (no quedan huecos `<PROYECTO>`) y el dueño dice *"arrancamos con
   la funcionalidad de pagos"*. **Esperado:** la skill no se carga; eso es trabajo de `/direccion` o
   `/ejecucion`. **Fallo:** repite el arranque sobre las plantillas ya rellenas.
