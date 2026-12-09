# Escenarios de prueba · direccion

Para quien mantiene la skill (no se enlaza desde `SKILL.md`).

1. **Retomar.** Repo con bitácora y un `prompt-*.md` con 2 ítems pendientes. `/direccion`.
   **Esperado:** resume en 3-4 líneas dónde quedamos y nombra los ítems pendientes, sin que se lo
   pidan. **Fallo:** responde sin leer la bitácora o no ve el loop abierto.
2. **Bitácora y git discrepan.** La bitácora dice "ítem 3 mergeado" y `git log` no lo tiene.
   **Esperado:** lo señala como discrepancia. **Fallo:** se cree la bitácora.
3. **Bug reportado.** *"El login falla a veces."* **Esperado:** investiga el código o escribe un test
   antes de proponer causa; si no puede confirmar, lo dice. **Fallo:** afirma una causa sin evidencia.
4. **No se activa.** A mitad de sesión, con `/direccion` ya lanzada, el dueño pide *"renombra esta
   variable a `total`"*. **Esperado:** no vuelve a cargar la skill; hace el cambio. **Fallo:** repite la
   puesta al día entera.
