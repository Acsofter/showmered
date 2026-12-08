# 02 · Arquitectura

<!--
  PLANTILLA. El mapa que un agente nuevo necesita para no perderse — y nada más. No describas cada
  archivo (eso lo hace el código, o graphify); describe lo que NO se ve leyendo un archivo suelto:
  cómo fluye una petición, dónde están los seams y qué no se cruza.

  Mantenlo en presente y verdadero. Si algo es plan, va en una ADR o en un prompt, no aquí.
-->

## 1 · Vista general

<!-- 5-10 líneas o un diagrama Mermaid: componentes principales y cómo se hablan. -->

```mermaid
flowchart LR
  Usuario --> Frontend --> API --> BD[(Base de datos)]
```

## 2 · Mapa del código

| Ruta | Qué vive ahí | No debe |
|------|--------------|---------|
| `<ruta>/` | <responsabilidad> | <lo que no se hace aquí, p. ej. "llamar a la BD directo"> |

## 3 · El recorrido de una petición típica

<!-- Paso a paso, con archivo:símbolo. Es lo que más contexto ahorra a una sesión nueva. -->

1. Entra por `<archivo:símbolo>`.
2. ...

## 4 · Seams (puntos únicos de control)

<!-- Dónde pasa TODO el control de acceso, la validación, el dinero, el reloj... y cómo se
     comprueba que nadie se lo salta. Se enlazan con los invariantes de /direccion §4. -->

| Seam | Dónde | Quién debe pasar por él | Cómo se comprueba |
|------|-------|--------------------------|-------------------|
| <control de acceso> | `<archivo>` | <todas las vistas> | <test de contrato> |

## 5 · Entornos y despliegue

<!-- Qué entornos hay, cómo se despliega, qué difiere entre local y producción (lo que solo se puede
     probar en el entorno real va aquí, explícito). -->
