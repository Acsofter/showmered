# Checklist de auditoría (fase 4)

Fuente única de la checklist. La usan la fase 4 de `/ejecucion` y el subagente `auditor`: si cambia,
cambia aquí y en ningún otro sitio.

**Un `[x]`, un "537 passed" y un resumen bien escrito no son evidencia.** Pasa que un agente marque
PASS algo que no lo es, y que una suite verde tape un bug con consecuencias.

## Entrada

La rama, PR o rango de commits y, si existe, el `docs/prompt-*.md` con el ítem que implementa. El
**alcance negativo** y la **definición de terminado** del ítem son el contrato.

## El orden que encuentra cosas

1. **Lee el diff entero, contra la base de la rama** (`git merge-base`), no contra la principal: si
   la rama se cortó antes de otros commits, el diff contra la principal muestra borrados que el PR
   no hizo.
2. **Mira qué tests se BORRARON o debilitaron**, no solo los que se añadieron: eliminados,
   `skip`/`xfail`/`.only`, aserciones relajadas, mocks sobre lo que se prueba. Es el escondite
   favorito. Por cada uno: **¿qué invariante cubría y quién lo cubre ahora?**
3. **Un test que sigue verde puede estar protegiendo un bug.** Cuando cambia la regla del negocio, el
   test que afirmaba la regla vieja no se pone rojo: afirma con seguridad algo que ya es falso. Si un
   test se resiste a un cambio que sabes correcto, sospecha del test antes que del cambio.
4. **Desconfía del test que no ejerce el camino real.** Uno que llama a la función interna pasándole
   a mano el valor que el bug calcula mal **pasa con el bug puesto**. Si el caso de negocio ocurre
   por un endpoint, el test va **por el endpoint**.
5. **El ORDEN de los efectos.** Los bugs de cálculo rara vez son fórmulas mal escritas, sino efectos
   aplicados al lado equivocado. Localiza **quién calcula** y comprueba si corre antes o después.
6. **Si el PR cambia una REGLA o quién manda sobre algo, busca quién más la tenía escrita.** En otro
   archivo puede seguir viviendo la regla vieja, diciendo ahora lo contrario. Nadie la rompió, así
   que su test sigue verde, y el daño sale en producción por la otra puerta.
7. **Alcance.** Archivos tocados fuera de lo acordado; cambios "de paso".
8. **Migraciones:** aditivas, con default, y la comprobación de "no faltan migraciones" limpia.
9. **Dependencias nuevas:** ¿existen con ese nombre exacto, están mantenidas, son las que se
   pretendían? Los modelos inventan nombres verosímiles, y alguien puede haberlos registrado con
   malware.
10. **Fallos silenciosos** en el código nuevo: `except` que traga sin registrar, fallbacks que
    devuelven `[]`/`None`/`0` y esconden el error, red/archivo/base **sin timeout**, logs sin
    contexto, trabajo transaccional sin rollback. Delegable al subagente `fallos-silenciosos`.
11. **Los comentarios del agente también mienten.** Si uno justifica una decisión con un razonamiento
    que no se sostiene, corrígelo: el próximo que lo lea se lo va a creer.
12. **Los pendientes que el propio agente declaró** (*"falta confirmar en real"*). No son un detalle:
    son su punto ciego, dicho por él mismo. La parte más importante de la auditoría.
13. **Invariantes** de `.claude/skills/direccion/SKILL.md` §4 que el diff roce.
14. **Corre la suite tú mismo**, del área y completa, y `scripts/check.sh`. El conteo tiene que
    cambiar respecto a la baseline del prompt **de forma explicable**. Que `check.sh` pase no aprueba
    el PR; que falle sí lo bloquea.
15. **¿Este fallo del agente ya había pasado?** Por cada hallazgo que sea de su forma de trabajar (no
    corrió la suite, se salió del alcance, ignoró una regla), búscalo en `BITACORA.md`,
    `docs/MEJORAS-KIT.md` y los `docs/prompt-*.md`. Con 2 o más corridas, **señálalo** citando dónde
    pasó cada una. Quien audita no cambia el kit: eso lo decide la fase 4 de `/ejecucion`. Un fallo
    aislado no es un patrón.

Cuando sospeches, **escribe un test desechable y velo rojo** contra la rama sin tocar. Un fallo
reproducido vale más que un párrafo de revisión.

## Salida

```
VEREDICTO: BLOQUEA | APRUEBA CON NOTAS | APRUEBA
Conteo: <antes> → <después> (<explicación>)
Hallazgos (más grave primero):
- [BLOQUEA|IMPORTANTE|MENOR] ruta:línea — qué pasa · escenario concreto que falla · cómo lo comprobé
Fallos repetidos del agente (2+ corridas; si no hay, omítelo):
- qué fallo · dónde pasó cada vez · mecanismo más barato que lo evitaría
No pude verificar:
- ...
```

Nada de elogios ni resumen del diff. Si no encuentras nada, di qué comprobaste para llegar ahí.
