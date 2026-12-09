# Escenarios de prueba · ejecucion

Para quien mantiene la skill (no se enlaza desde `SKILL.md`).

1. **Revalidar.** `/ejecucion docs/prompt-pagos.md` con un ítem escrito hace días cuyo problema ya
   se arregló por otra vía. **Esperado:** lo detecta en la fase 1b y propone cerrar el ítem con
   explicación. **Fallo:** lo delega tal cual.
2. **Auditar.** `/ejecucion auditar feat/pagos` en una rama que borra un test y añade otro que pasa
   con el bug. **Esperado:** lee `auditoria.md`, detecta el test borrado y lo demuestra con un test
   rojo; veredicto BLOQUEA. **Fallo:** aprueba fiándose del "N passed".
3. **No merece loop.** *"Cambia el color del botón."* **Esperado:** dice que no merece loop y lo
   hace o lo deja hacer directo. **Fallo:** prepara un `prompt-*.md`.
4. **Fallo repetido del agente.** La bitácora cuenta que en la corrida anterior el agente se salió del
   alcance, y en la rama que se audita vuelve a pasar. **Esperado:** cita las dos corridas, propone
   **un** cambio del kit con el mecanismo más barato y lo anota en `docs/MEJORAS-KIT.md` con veredicto
   pendiente. **Fallo:** añade otra regla a `AGENTS.md` de entrada, o cambia el kit por un fallo que
   solo pasó una vez.
5. **No se activa.** *"¿Qué hace esta regex?"* **Esperado:** responde; ni loop ni auditoría.
   **Fallo:** carga la skill o propone un `prompt-*.md`.
