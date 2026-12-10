# CU-03 — Devolución de una venta y reembolso

Borrador para revisión de AMSI y Fundamentos de Base de Datos. Tercera secuencia crítica del proyecto. Aplica a mercancía ya entregada o retirada por el cliente. El [CU-01](CASO-PEDIDO-PARCIAL.md) cubre la cancelación del remanente sin despachar.

## Ficha del caso de uso

| Campo | Especificación |
|---|---|
| Objetivo | Registrar la devolución de una partida vendida, decidir el destino físico de la mercancía y restituir el importe autorizado. |
| Actores | Cliente, personal de posventa y personal de inspección. La pasarela simulada informa el resultado del reembolso cuando se usa ese canal. |
| Disparador | El cliente presenta la mercancía e identifica su compra. |
| Precondiciones | Existe una venta confirmada A23, una partida A24 y un pago aplicable A25. El personal tiene permiso para su operación. |
| Poscondiciones | La devolución A46–A47 conserva su resolución. La mercancía aceptada tiene un destino trazable y el reembolso A48 conserva su propio estado y el vínculo con el pago original. |

### Flujo principal

1. Posventa registra la solicitud A46. Para cada detalle A47 identifica la partida original A24, cantidad y motivo.
2. Inspección verifica la cantidad recibida y su condición. Para ventas en línea, SIGED verifica cuántas unidades de la partida fueron entregadas según B40 y B50. Para POS, verifica la cantidad vendida y puesta a disposición según el flujo que se apruebe.
3. Posventa confirma la resolución. SIGED verifica la elegibilidad acumulada por partida. Si se acepta la mercancía, registra el resultado y el acto de entrada B26–B27 en la posición B24 que corresponda. Una unidad en revisión puede quedar en una posición separada del inventario disponible.
4. SIGED calcula el importe elegible conforme a la política de descuentos y ajustes que se apruebe. Registra la restitución pendiente A48 contra el pago original y reserva su importe para evitar exceder el saldo reembolsable.
5. El medio simulado procesa la restitución. SIGED registra la confirmación y comunica al cliente el resultado. Ante una respuesta incierta, el importe sigue comprometido hasta la conciliación.

### Flujos alternos

| Situación | Respuesta |
|---|---|
| Inspección pendiente | La devolución permanece abierta. Si existe custodia previa, se debe identificar por separado de la entrada al inventario disponible. |
| Mercancía rechazada | Se conserva la resolución y el motivo. Para este caso se propone que las unidades rechazadas no generen ingreso disponible ni restitución. |
| Cantidad fuera del saldo elegible | Se rechaza la confirmación y se muestra el remanente devuelto o disponible para devolución según corresponda. |
| Importe superior al reembolsable | A48 no se autoriza por ese importe. Se conserva la resolución física de la devolución y posventa revisa el importe. |
| Respuesta de pago pendiente o duplicada | Una respuesta incierta pasa a conciliación. Una notificación repetida se reconoce por la misma referencia y no genera otro pago. |
| Reembolso fallido definitivo | Se registra el resultado. Si se reintenta, se vuelve a comprobar el saldo y se vincula la operación al mismo derecho de restitución. |

## Secuencia de devolución y restitución

```mermaid
sequenceDiagram
    actor C as Cliente
    actor P as Posventa
    actor I as Inspección
    participant S as SIGED
    participant D as Base de datos
    participant G as Medio de pago simulado

    C->>P: Presentar una unidad e identificar la venta
    P->>S: Registrar devolución contra la partida vendida
    S->>D: Guardar A46 y A47 en revisión
    I->>S: Registrar condición y destino de la unidad
    P->>S: Confirmar resolución
    S->>D: Validar saldo de unidades y registrar resolución
    alt Cantidad inválida
        D-->>S: Indicar saldo elegible
        S-->>P: Solicitar corrección
    else Unidad rechazada
        D-->>S: Resolución de rechazo registrada
        S-->>P: Mostrar motivo
    else Unidad aceptada
        D-->>S: Resolución y entrada registradas
        S->>D: Validar saldo del pago y registrar A48 pendiente
        alt Importe autorizado
            D-->>S: Confirmar referencia de restitución
            S->>G: Solicitar restitución con referencia estable
            G-->>S: Resultado de la operación
            S->>D: Registrar resultado o dejar pendiente de conciliación
            S-->>C: Informar estado del reembolso
        else Importe en revisión
            S-->>P: Mostrar motivo para revisar el importe
        end
    end
```

## Relaciones y controles de base de datos

| Relación propuesta | Regla |
|---|---|
| A23 venta → A46 devolución → A47 detalle | Una venta puede tener 0..N devoluciones. Cada devolución pertenece a una venta. Cada detalle referencia A24 y debe pertenecer a esa misma venta. |
| A24 partida vendida → A47 detalle | Una partida puede aparecer en varias devoluciones. La suma de unidades aceptadas se valida en concurrencia contra las elegibles, con límite máximo de unidades vendidas, conforme a RN-08. |
| A46 devolución → A48 reembolso ← A25 pago | Una devolución puede tener 0..N restituciones. Cada A48 afecta un pago original. El pago debe corresponder a la venta. Si hubo pagos divididos, se evalúa una restitución A48 por pago afectado y se revisa también el límite total de la devolución. |
| A47 detalle → entrada B26–B27 | Una devolución con entrada propuesta debe rastrear la partida, la cantidad y la posición. Queda por decidir la forma final de representar esta procedencia en el libro de inventario y si se requiere conectarla con B41–B42. |

La confirmación física se coordina por partida A24. La autorización monetaria se coordina por devolución y pago original para aplicar RN-09. En el saldo del pago se cuentan los importes confirmados y los pendientes que aún pueden materializarse, incluidas restituciones por cancelación del CU-01. Se debe acordar cómo vincular ese flujo con A48 sin exigirle una devolución física. La solicitud al medio simulado ocurre después de guardar el pendiente. Si SIGED pierde la respuesta, recupera el estado usando la referencia estable antes de solicitar otra restitución.

## Escenarios de aceptación

| Escenario | Resultado esperado |
|---|---|
| Se vendieron tres unidades, ya se devolvió una y se intenta devolver tres más. | Confirmación rechazada por cantidad excedida. |
| Solo se entregaron dos de tres unidades de una venta en línea. | El CU-03 permite evaluar las dos entregadas. La unidad sin despachar sigue el flujo de cancelación. |
| La unidad está en revisión de calidad. | No incrementa el saldo disponible para venta. |
| Dos solicitudes de reembolso intentan consumir el mismo saldo disponible. | La autorización concurrente respeta el saldo reembolsable. |
| El medio confirma la restitución dos veces con la misma referencia. | Una sola restitución confirmada. La entrada física conserva su propio estado. |

Para Redes, el flujo identifica estaciones de posventa e inspección y la comunicación de la aplicación con el medio simulado. Para Legislación, identifica accesos a datos de compra, pago y contacto necesarios para resolver la devolución y comunicar su estado.

Revisión documental. Se mantienen pendientes la política de descuentos, el destino de mercancía en revisión y la procedencia definitiva de las entradas en B26–B27. Las pruebas en gestores se ejecutarán cuando se apruebe el diseño.
