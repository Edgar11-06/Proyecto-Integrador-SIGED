# Estados e historiales de ventas y pedidos

Propuesta de Fundamentos de Base de Datos y AMSI para A23, A30, A33 y A35. Se apoya en [CU-01 de pedido parcial](CASO-PEDIDO-PARCIAL.md) y [CU-08 de venta en caja](AMSI-CASOS-OPERATIVOS.md).

## Fuente del estado vigente

Se propone que **A30 sea la fuente del estado de una venta y A35 la del estado de un pedido**. Cada historial contiene una transición por fila. El estado vigente se obtiene del evento con mayor número dentro del historial correspondiente. El instante registra cuándo se confirmó el cambio. El ordinal fija el orden, incluso cuando dos eventos tienen la misma marca de tiempo.

- **A23** conserva cabecera, folio y referencias por canal. El estado y el instante de la primera confirmación se obtienen de A30. La regla inicial admite una sola confirmación de venta.
- **A33** conserva cabecera, comprador y destino acordado. Su estado se obtiene de A35. El resultado de cada operación de pago sigue en A38. A35 describe el avance del pedido y se alimenta de los hechos válidos de pago, despacho, entrega o cancelación.
- El borrador inicial propone consultar los estados derivados. Si más adelante se necesita una copia para acelerar lecturas, se deberá medir la necesidad y demostrar que se actualiza en la misma transacción que su evento.

## Claves y atributos por historial

| ID | Atributos y claves propuestas | Cardinalidad |
|---|---|---|
| A30 | PK `id_evento_venta`; FK obligatoria a A23; `numero_evento` INTEGER positivo; `estado_destino` VARCHAR(24); `ocurrido_en` UTC; `referencia_acto` VARCHAR(64); FK opcional a C31 cuando interviene un usuario. Candidatas UNIQUE por venta y número, y por venta y referencia. | Toda venta registrada inicia con un evento. Cada evento corresponde a una venta. |
| A35 | PK `id_evento_pedido`; FK obligatoria a A33; `numero_evento` INTEGER positivo; `estado_destino` VARCHAR(24); `ocurrido_en` UTC; `referencia_acto` VARCHAR(64); FK opcional a C31 cuando interviene un usuario. Candidatas UNIQUE por pedido y número, y por pedido y referencia. | Todo pedido registrado inicia con un evento. Cada evento corresponde a un pedido. |

Los campos listados son obligatorios salvo el actor y carecen de valor por defecto. Los IDs son BIGINT y los instantes usan DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE. Cada referencia identifica una solicitud de transición dentro de su cabecera. Una referencia de pasarela, entrega u otro origen debe poder rastrearse al acto pertinente. Falta definir cómo representar esas procedencias por tipo y cómo identificar actos automáticos.

Cuando una venta digital reúne varios pagos, la captura de procedencia de la confirmación es aquella cuya aplicación completa el total. Las anteriores se obtienen por A25. Véase el [diseño de captura y aplicación](DISENO-CAPTURA-APLICACION-PAGO.md).

## Transiciones del alcance inicial

| Historial | Transiciones propuestas |
|---|---|
| A30 venta | Una venta se registra en preparación y puede confirmarse o abandonarse según sus pagos y canal. Tras confirmar, las devoluciones y restituciones conservan sus propios actos. Su tratamiento como cancelación comercial o estado adicional se revisará en la política de venta. |
| A35 pedido | Un pedido se registra pendiente de confirmación. Puede confirmarse con captura válida, entrar a preparación y despacho, llegar a entrega parcial y completarse. La cancelación total aplica al pedido sin entrega bajo los límites de CU-01. Si se canceló un remanente y se entregaron las unidades comprometidas restantes, se cierra con entrega y cancelación registradas. |

El historial de pedido registra una transición cuando cambia la situación global. Para saber si está completo se consulta lo entregado desde B40–B50 y lo cancelado según la política de partidas del pedido. Un intento fallido de entrega o un rechazo de pago conserva su registro de origen, aunque no cambie el estado global. Las cantidades y los estados definitivos, incluidos los casos con mercancía en tránsito y cancelación, se revisarán en el catálogo de transiciones.

## Cómo se confirma un cambio

1. Coordinar la operación por venta o pedido. Si el acto confirma ambos, como la captura digital, acordar un orden común de adquisición de controles y confirmar los efectos asociados en una misma transacción.
2. Consultar si ya existe la referencia del acto bajo la misma cabecera. Una repetición con el mismo contenido recupera el resultado anterior antes de validar una transición nueva. Reutilizar la referencia con otros datos se rechaza.
3. Leer el último evento y comprobar que el cambio propuesto sea válido a partir de ese estado y de los hechos de origen. Un aviso atrasado que ya no corresponde se conserva en su flujo de origen y no hace retroceder el historial.
4. Aplicar los efectos de negocio y añadir el evento con el siguiente ordinal. Registrar la cabecera y el primer evento juntos. Una vez confirmada una transición, preservar su orden y contenido.

La comprobación de transiciones cruza filas y no se resuelve con un CHECK de dominio. Además de los duplicados en A30 o A35, se deben probar los efectos de negocio de una confirmación repetida, incluida la captura, los movimientos de inventario y el despacho.

## Dependencias funcionales y verificación

La PK del evento y las dos candidatas compuestas determinan sus atributos. El ordinal y la referencia pueden repetirse entre cabeceras. Cada cabecera registra varios eventos, de modo que se necesita el par completo. Los campos son individuales (1FN). Los atributos de la transición dependen de la candidata completa (2FN). El estado anterior se obtiene del evento precedente. El estado vigente se obtiene del último evento aplicable y no se duplica en la cabecera. Bajo el grano propuesto, los determinantes identificados son las candidatas (3FN y FNBC preliminares). Si se acuerda una referencia única para todo SIGED, revisar la minimalidad de la segunda candidata.

| Escenario | Resultado esperado |
|---|---|
| Se confirma dos veces una venta con la misma referencia y contenido. | Una sola venta confirmada y un solo evento de confirmación. |
| Dos transiciones usan la misma hora. | El ordinal permite identificar sin ambigüedad el último evento. |
| Se recibe un aviso atrasado después de completar el pedido. | Se conserva en su flujo de origen y el pedido sigue completado. |
| De tres unidades se entregan dos y queda una en tránsito. | El estado vigente es entrega parcial. |
| Luego se entrega la unidad restante. | El pedido se completa con una nueva transición. |

## Catálogo de transiciones para el borrador

Las operaciones generan un evento solo cuando cambian el estado de la cabecera. Los casos con varios paquetes conservan cada hecho de entrega en B40, aunque el pedido siga en el mismo estado. La confirmación ordena los cambios por cabecera.

| Historial | Estado o transición | Origen y condición |
|---|---|---|
| A30 | Inicio → `PREPARACION` | Registrar A23 y su primer evento en la misma transacción. |
| A30 | `PREPARACION` → `CONFIRMADA` | Para POS, comprobar sesión, partidas, pagos y salida de inventario. Para digital, una captura A38 aprobada, aplicable al mismo pedido, respalda la confirmación propuesta. |
| A30 | `PREPARACION` → `ABANDONADA` | Cancelación previa a confirmar. Un cobro previo pendiente de conciliación conserva su propio registro. |
| A35 | Inicio → `PENDIENTE` | Registrar A33 y su primer evento en la misma transacción. |
| A35 | `PENDIENTE` → `CONFIRMADO` | Captura A38 aprobada y reserva vigente conforme a CU-01. Un rechazo queda en A38 y el pedido sigue pendiente mientras proceda. |
| A35 | `CONFIRMADO` → `EN_PREPARACION` | Inicio autorizado de la preparación del pedido. |
| A35 | `EN_PREPARACION` → `DESPACHADO` | Primera confirmación de salida de un envío B33 del pedido. Puede quedar cantidad sin despachar. |
| A35 | `DESPACHADO` → `ENTREGA_PARCIAL` | Evento exitoso B40 de un paquete que deja al menos una unidad entregada y más unidades pendientes. |
| A35 | `DESPACHADO` o `ENTREGA_PARCIAL` → `COMPLETADO` | Entrega exitosa B40 que deja todas las unidades pedidas como entregadas. |
| A35 | `PENDIENTE`, `CONFIRMADO` o `EN_PREPARACION` → `CANCELADO` | Se cancela el pedido completo. Se exige que no tenga unidades despachadas. Se liberan las reservas y, si procede, se tramita la restitución. |
| A35 | `ENTREGA_PARCIAL` → `CERRADO_PARCIAL` | Se entregó todo lo despachado y el usuario autorizado cancela todo el remanente sin despachar. Se preservan la entrega y la liberación de la reserva. |

**Alcance provisional del cierre parcial.** Este borrador cubre cancelar todo el remanente cuando ya se confirmó la entrega de lo despachado. La cantidad cancelada por partida se calcula al cerrar y se conserva en A34. Se impiden nuevos despachos. La [corrección de una entrega](DISENO-IMPORTE-PEDIDO.md#corrección-de-una-entrega-después-del-cierre) preserva las cantidades de cancelación. Cancelar solo parte del remanente o mientras hay mercancía en tránsito requiere ampliar el diseño.

Si corresponde restituir un pago tras cancelar, A48 referencia el evento terminal A35 y la aplicación original A25. Una cancelación puede originar varias restituciones cuando hubo pagos divididos. Se verifica que la venta pertenezca al pedido, se respeta el saldo reembolsable de cada pago y se preserva el vínculo con la cancelación. El estado de la restitución se obtiene desde A48.

### Referencias de procedencia

- **A30:** se propone FK opcional a A38, obligatoria para confirmar digital y nula en las demás transiciones. Se valida que la captura pertenezca al pedido de A23. La confirmación POS se respalda con los pagos, el movimiento original y la referencia estable de la operación. Para este tramo se recupera la salida desde A23.
- **A35:** se proponen FK opcionales a A38 (captura), B33 (primer despacho) y B40 (entrega). Se exige exactamente la referencia correspondiente cuando la transición se origina en uno de esos hechos. Para entrega se obtiene el envío desde el paquete de B40. El origen debe pertenecer al mismo pedido y representar el acto válido que causó la transición. En preparación y cancelación iniciadas por un usuario se conserva actor y referencia de confirmación.
- **Unicidad y validación:** las FK comprueban existencia. La confirmación comprueba resultado aprobado o exitoso, pertenencia y estado previo. Conserva los cambios del negocio y su transición conjunta. Revisar la unicidad de los orígenes automáticos con las referencias de reintento de los tres flujos.

| Ejemplo de revisión | Resultado esperado |
|---|---|
| La captura aprobada referencia otro pedido. | Rechazar la confirmación de A23/A35. |
| El primer paquete entrega dos de tres unidades. | A35 registra `ENTREGA_PARCIAL`, con referencia al B40 exitoso. |
| La unidad restante aún está en tránsito y se intenta cancelar con la ruta de cierre parcial. | Rechazar esa transición en el alcance inicial. |
| Se entregaron dos y se cancela la única unidad que nunca salió. | Registrar `CERRADO_PARCIAL`, conservar dos entregadas y derivar una cancelada. |
| Se repite el mismo B40 exitoso. | Conservar un solo efecto de entrega y una sola transición cuando corresponda. |

Verificación documental. El catálogo, la procedencia y el alcance limitado de cancelación son propuestas para aprobar. Las pruebas en los gestores se ejecutarán después de aprobar el diseño.
