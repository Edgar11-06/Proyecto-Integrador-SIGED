# CU-02 — Recepción parcial de una orden de compra

Borrador de AMSI para revisión. Segunda secuencia crítica del proyecto. Complementa el [diseño del libro de inventario](DISENO-LIBRO-INVENTARIO.md).

## Ficha del caso de uso

| Campo | Especificación |
|---|---|
| Objetivo | Registrar una entrega de proveedor, determinar cuántas unidades se aceptan y actualizar el saldo y el pendiente de la orden. |
| Actores | Personal de recepción y personal de calidad. El proveedor entrega mercancía. Su interacción se registra por el personal de recepción. |
| Disparador | Llega mercancía vinculada a una orden de compra. |
| Precondiciones | Existe una orden B13 emitida y una partida B14. El personal tiene permisos de recepción o inspección según su función. |
| Poscondición exitosa | B16 y B17 quedan confirmadas. Las unidades aceptadas quedan registradas en B26–B27 con su posición B24 y se actualiza el pendiente de B14. |
| Poscondición de rechazo | El sistema conserva el resultado de inspección y la incidencia B43. Si se rechaza toda la entrega, se cierra la recepción sin incrementar el saldo disponible. |

### Flujo principal

1. Recepción localiza la orden y registra en B16 la llegada de mercancía. En B17 identifica la partida B14 y las cantidades físicas.
2. Calidad verifica las unidades y registra el resultado por partida. Cuando existe una diferencia o daño, registra la incidencia B43.
3. Recepción indica los lotes y posiciones para distribuir las unidades aceptadas. SIGED comprueba que cada posición B24 corresponda a la variante ordenada.
4. Al solicitar la confirmación, SIGED comprueba que todas las inspecciones estén cerradas, que las partidas pertenezcan a la orden y que la suma aceptada de cada partida no exceda lo autorizado, incluidas recepciones anteriores.
5. SIGED confirma la recepción y contabiliza la entrada B26–B27 en la misma transacción. La cantidad por posiciones debe sumar exactamente lo aceptado. Si corresponde actualizar el saldo operativo, se actualiza en esa operación.
6. SIGED muestra las cantidades recibidas, aceptadas, rechazadas y pendientes. La orden permanece abierta para el remanente conforme a la regla de reposición propuesta.

### Flujos alternos

| Situación | Respuesta |
|---|---|
| Inspección pendiente | Guardar la recepción en preparación. Las unidades siguen fuera del saldo disponible. Retomar la confirmación al cerrar la inspección. |
| Rechazo parcial | Registrar las unidades rechazadas y su motivo. Contabilizar las aceptadas cuando se confirme la recepción. La custodia física de los rechazos queda pendiente de definición. |
| Rechazo total | Cerrar B16 con el resultado y las incidencias. El pendiente de surtir se conserva. |
| Partida de otra orden o lote de otro SKU | Rechazar la confirmación y conservar el borrador para que el operador corrija la asignación. |
| La cantidad supera el pendiente | Rechazar la confirmación y mostrar el saldo actualizado. La propuesta inicial no admite sobreentrega. |
| Confirmación repetida | Recuperar el resultado de la confirmación anterior con la misma referencia B16. No se vuelve a sumar la entrada. |

## Secuencia de recepción e inspección

```mermaid
sequenceDiagram
    actor R as Recepción
    actor Q as Calidad
    participant S as SIGED
    participant D as Base de datos

    R->>S: Registrar seis unidades recibidas de diez ordenadas
    S->>D: Guardar recepción B16 y partida B17 en preparación
    Q->>S: Registrar avance o resultado de inspección
    S->>D: Guardar la evaluación y sus incidencias
    alt Inspección pendiente
        S-->>R: Informar que la recepción sigue en preparación
    else Inspección completa
        R->>S: Indicar destinos para las unidades aceptadas y confirmar B16
        S->>D: Validar estado, orden, cantidades y posiciones
        alt Recepción ya confirmada
            D-->>S: Devolver resultado registrado
        else Validación fallida
            D-->>S: Indicar motivo sin aplicar la entrada
        else Recepción apta con unidades aceptadas
            S->>D: Confirmar B16 y aplicar una sola entrada B26 y B27
            D-->>S: Devolver cantidades aceptadas, rechazadas y pendientes
        else Rechazo total
            S->>D: Cerrar B16 con sus incidencias
            D-->>S: Devolver rechazo y cantidad pendiente
        end
        S-->>R: Mostrar resultado de la confirmación
    end
```

Las validaciones definitivas, el cierre y la entrada forman una sola transacción. La partida B14 coordina las confirmaciones concurrentes para evitar sobrepasar el total ordenado. Los valores mostrados en el ejemplo no establecen tolerancias ni sustituyen la política de aceptación.

## Trazabilidad y revisión

| Escenario | Resultado esperado |
|---|---|
| De diez unidades ordenadas se reciben seis, todas aceptadas. | Una entrada de seis y cuatro por surtir. |
| Se reciben seis y se rechazan dos. | Una entrada de cuatro, dos rechazadas y seis por surtir. |
| Se reciben seis y todas quedan pendientes de inspección. | Recepción en preparación y saldo disponible sin incremento. |
| La confirmación se envía dos veces. | La segunda solicitud devuelve el resultado existente y se conserva una sola entrada. |
| Dos recepciones quieren aceptar tres unidades cada una y quedan cuatro pendientes. | Solo una puede confirmar tres. La otra debe volver a validar con el saldo actualizado. |

Para **Redes**, el flujo identifica estaciones de recepción y calidad, el acceso a la aplicación y la comunicación de la aplicación con el gestor. Para **Legislación**, se deberá revisar qué datos identifican al personal que recibe o inspecciona y qué contactos del proveedor son necesarios para gestionar incidencias.

Revisión realizada en documentación. La confirmación al terminar la inspección sigue siendo una propuesta de proceso. Las pruebas de concurrencia, integridad y equivalencia siguen pendientes de implementación.
