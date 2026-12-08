---
name: <nombre-en-minusculas-con-guiones>
description: "<Qué hace, en tercera persona y con verbos concretos>. Se usa cuando <situación>, o cuando el dueño dice '<frase literal que usaría>'."
# Opcionales de Claude Code (borra los que no apliquen):
# disable-model-invocation: true      # tiene efectos: solo la lanza el dueño
# argument-hint: "[<argumento>]"      # y usa $ARGUMENTS en el cuerpo
---

<!-- Molde de /destilar. Cuerpo < 500 líneas. Sin estado del proyecto. Borra este comentario. -->

# <Título> · <qué consigue>

<1-2 frases: para qué existe y qué falla si se hace sin ella.>

## Antes de empezar

<!-- Opcional: estado vivo del repo. Corre en bash o PowerShell según la máquina: sin operadores ni
     redirecciones, y el último comando debe salir con 0 o la skill aborta. Quita el bloque si sobra. -->
```!
git status --short --branch
```

## Pasos

1. <Paso, con el comando exacto si es frágil.> **Verifica:** <qué debe salir>.
2. <Paso.> Solo sigue si <condición>; si no, vuelve al 1.
3. ...

## Reglas que vienen de correcciones

<!-- Cada una salió de una corrección del dueño. Formato: X, no Y, porque Z. -->
- <X>, no <Y>, porque <Z>.

## Ejemplo

**Entrada:** <real, recortado>
**Salida:** <real, recortado>

## Lo que NO hace

- <alcance negativo: qué parece parte de esto y no lo es>.
