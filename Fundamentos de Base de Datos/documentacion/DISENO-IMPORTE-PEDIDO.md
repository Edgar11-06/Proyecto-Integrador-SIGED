# Importe acordado del pedido digital

Propuesta para cerrar el primer punto de D01–D02 en la [revisión del modelo](APROBACION-MODELO-DATOS.md). El alcance usa importes simulados en MXN.

## Fuente y cálculo

A34 conserva la cantidad pedida, el precio unitario acordado, el descuento monetario de la línea y el impuesto simulado de la línea. El precio y el descuento usan escala cuatro. El impuesto usa escala dos. El descuento es no negativo y como máximo igual a cantidad por precio. Se calcula la base neta del renglón con decimales exactos. Se redondea esa base a centavos, con la mitad hacia arriba, y se agrega el impuesto del renglón. El total del pedido es la suma de los totales de sus líneas. El borrador admite descuentos por línea. Fletes, descuentos de cabecera y conversión de moneda quedan para revisión de alcance.

Antes de solicitar la primera captura, se deben fijar las condiciones de todas las partidas. Si el cliente cambia el contenido o las condiciones después de ese punto, se propone cerrar el pedido original y registrar otro, con la conciliación de cobros y la liberación de reservas que correspondan. Esta regla preserva el valor que debe cubrir el pago y evita que un cambio posterior del catálogo altere el importe acordado.

En digital, A24 identifica la partida A34 y conserva la cantidad reconocida. La propuesta de venta íntegra exige que esa cantidad coincida con lo acordado al confirmar. Precio, descuento e impuesto se obtienen de A34. Para POS, A24 registra esos importes directamente. Las devoluciones y los reembolsos conservan su propio acto.

## Confirmación y revisión

- A25 aplica capturas aprobadas en la misma moneda. Se confirma la venta digital cuando la suma aplicada coincide exactamente con el total congelado. Si falta importe, sigue pendiente. Una captura que excede el total queda en conciliación.
- Los importes calculados no se duplican en A33. El identificador o el par pedido–número de línea determina las condiciones acordadas de A34. El SKU no fija las condiciones de una línea histórica. A24 digital obtiene los importes de su partida de origen. La revisión hasta FNBC queda sujeta a confirmar el grano y la política comercial.
- En un ejemplo ficticio, dos unidades a 7.5025 MXN con descuento de 0.0100 MXN dan una base exacta de 14.9950 MXN y una base redondeada de 15.00 MXN. Con impuesto simulado de 1.20 MXN, la línea suma 16.20 MXN. Dos capturas válidas de 10.00 y 6.20 MXN cubren el importe. La primera deja la venta pendiente y la segunda permite confirmarla si cumple los demás controles.

## Reembolso parcial por unidades

Se propone usar **el importe original de la línea vendida, después del descuento**, más su impuesto simulado. El precio vigente del catálogo queda fuera del cálculo. Para distribuir los centavos, se calcula por separado la base neta y el impuesto. Si una línea tiene `q` unidades y un componente de `M` centavos, el importe acumulado para `k` unidades es `redondear(M × k / q)` al centavo más próximo, con la mitad hacia arriba. Para un acto nuevo se resta el acumulado anterior del acumulado que incluye las nuevas unidades. La suma de todos los actos para la línea completa coincide con el importe original.

| Acto | Cantidad y control |
|---|---|
| Devolución aceptada A47 | Usa las unidades aceptadas y previamente entregadas. Validar el acumulado de unidades según CU-03. |
| Cancelación terminal A35 | Usa todo el remanente sin despachar en el alcance de CU-01. El remanente se obtiene de lo pedido menos lo entregado cuando ya se entregó todo lo despachado. |
| Restitución A48 | Aplica el importe autorizado a uno o más pagos A25, con una fila por acto y pago. Lo confirmado y lo pendiente que aún pueda materializarse debe caber tanto en el derecho del acto de origen como en el saldo reembolsable de cada pago. |

### Cómo reconstruir lo autorizado

Se propone numerar posiciones **de cálculo** del 1 a `q` en cada línea. Son posiciones para distribuir el importe y pueden usarse aunque las unidades físicas sean fungibles. Una devolución aceptada toma las siguientes posiciones del tramo entregado, empezando desde 1. Una cancelación terminal toma el extremo restante de la línea, desde la cantidad entregada al cierre más uno hasta `q`. Así una devolución posterior al cierre puede reclamar parte de lo entregado sin recalcular los centavos asignados a la cancelación.

| Entidad | Evidencia propuesta |
|---|---|
| A47, detalle de devolución | Conserva cantidad aceptada y ordinal de inicio de la asignación dentro de A24 cuando se confirma una cantidad positiva. El fin se calcula como inicio más cantidad menos uno. Se exige que el rango quede dentro de las unidades entregadas y que los rangos de devoluciones no se solapen. Los valores de la línea y del rango confirmado quedan protegidos. |
| A46, devolución | El límite monetario se calcula sumando el importe de los rangos de sus detalles A47 confirmados. En el primer alcance, el conjunto de detalles queda cerrado antes de solicitar el primer reembolso A48. |
| A35, cancelación terminal | Identifica el acto. Al confirmarlo, cada A34 conserva la cantidad cancelada en el cierre. Esta cantidad fija el extremo cancelado de la línea y se preserva aunque después se corrija una entrega. La cancelación parcial terminal exige que todo lo despachado conste como entregado, y el pedido cerrado impide nuevos despachos. |
| A48, restitución | Conserva el importe solicitado y el pago A25 afectado. Varias filas pueden corresponder al mismo origen cuando hay varios pagos. El límite del acto de origen y el de cada pago se revalidan, contando importes confirmados y pendientes que aún pueden aplicarse. Una repetición con la misma referencia recupera el resultado anterior. |

El importe autorizado se reconstruye con los rangos y las condiciones congeladas de la línea. No se propone guardar un segundo total en A46 o A35. En devoluciones, se coordina el ordinal por partida A24. En cancelaciones, la confirmación se coordina además con pedidos, despachos y entregas. Al autorizar A48 se coordinan el origen y los pagos. El orden común de adquisición de recursos queda pendiente de cotejo con las demás operaciones. El reembolso íntegro de una captura sin aplicar sigue la [ruta directa desde A38](DISENO-CAPTURA-APLICACION-PAGO.md#restitución-de-una-captura-sin-aplicar).

**Ejemplo.** Una línea de tres unidades tiene 1.00 MXN de base neta y 0.01 MXN de impuesto simulado. Tres devoluciones sucesivas de una unidad asignan 0.33, 0.35 y 0.33 MXN. En total restituyen 1.01 MXN, con el centavo del impuesto asignado al segundo acto. Si la suma es cero por redondeo para alguna unidad, se conserva el acto y solo se solicita A48 cuando haya un importe positivo.

Si se entregan dos unidades y se cancela la tercera, la cancelación autoriza 0.33 MXN (posición 3). Las devoluciones de las dos entregadas pueden autorizar después 0.33 y 0.35 MXN (posiciones 1 y 2). Si el primer reembolso se distribuye entre dos pagos, por ejemplo 0.20 y 0.13 MXN, las aplicaciones suman exactamente su límite de 0.33 MXN.

## Corrección de una entrega después del cierre

La propuesta inicial cubre **anular una confirmación de entrega registrada por error**. B40 registra otro evento que referencia el éxito original. El éxito histórico se conserva. Solo se permite una anulación confirmada por evento exitoso. Si después se acredita una entrega válida, B40 registra un nuevo éxito. La regla por paquete es un solo éxito **vigente**, es decir, un éxito sin anulación. La comprobación se coordina por paquete antes de confirmar. Una anulación no significa que la mercancía haya regresado físicamente. Un retorno requiere el movimiento y la evidencia de su propio flujo.

### Qué se conserva y qué se recalcula

| Dato | Regla propuesta |
|---|---|
| Cantidad cancelada de A34 | Campo INTEGER no negativo, nulo antes de cancelar. En una cancelación terminal se fija para todas las líneas, incluido cero si no hubo remanente en esa línea. Si el pedido completo se cancela antes de despachar, coincide con lo pedido. Pertenece a la línea y depende de su clave. El cierre A35 y sus cantidades se confirman juntos. |
| Base de la cancelación | Las posiciones canceladas se calculan desde el final de la línea usando la cantidad cancelada de A34. El vínculo con su evento A35 se recupera por el pedido y su única cancelación terminal. Una corrección de entrega deja esa base y los A48 previos como estaban. |
| Cantidad entregada vigente | Se calcula con las asignaciones B50 de los paquetes con entrega exitosa vigente en B40. Distinguirla de la cantidad que sirvió de evidencia al cerrar. |
| Devoluciones ya confirmadas | Sus rangos e importes autorizados se preservan. Si la cantidad entregada corregida deja rangos anteriores sin respaldo suficiente, se bloquean nuevas devoluciones y nuevas autorizaciones por devolución en las partidas afectadas hasta conciliar. El tratamiento de pagos pendientes o ya liquidados en ese caso requiere revisión financiera. |
| Estado del pedido | Conservar el cierre terminal de A35 y mostrar la discrepancia de entrega. La anulación por sí sola no habilita despachar de nuevo ni modifica el saldo de inventario. Cualquier reapertura o ajuste monetario requiere un flujo autorizado. |

Para iniciar otra devolución, el nuevo rango debe quedar tanto dentro de la cantidad entregada vigente como de la cantidad pedida menos la cancelada al cierre, cuando exista. Los tramos de devolución anteriores se conservan y la comprobación se coordina con las correcciones de entrega. Esta propuesta limita el diseño inicial a una sola cancelación terminal por pedido.

**Ejemplo.** Se piden tres unidades, se registran dos entregadas y se cancela una. La cancelación conserva la posición 3 y su importe de 0.33 MXN del ejemplo anterior. Si se anula después el éxito del paquete que contenía las otras dos, la entrega vigente baja a cero. La cancelación sigue siendo de una unidad y no se amplía a tres. Se revisa qué ocurrió con el paquete antes de habilitar devoluciones sobre las unidades afectadas.

### Quién autoriza la corrección

1. Un operador autorizado de reparto o posventa registra en C43 una solicitud con motivo y FK al éxito original B40. La solicitud identifica el acto exacto que se quiere anular. El paquete y el pedido se obtienen desde ese acto. Tras presentar la solicitud se preservan los datos revisados.
2. Un supervisor con permiso para corregir entregas en ese ámbito, distinto del solicitante, registra en C44 una decisión final. Para este subtipo se propone una sola decisión por solicitud. La aprobación sigue la [política de vigencia de autorizaciones](REVISION-NORMALIZACION-AUTORIZACIONES.md) como propuesta. Una aprobación no altera por sí sola la entrega.
3. Al ejecutar la corrección, verificar de nuevo que la decisión sea aprobatoria y vigente, que corresponda al éxito indicado y que ese éxito no esté anulado. El evento correctivo B40 conserva una FK obligatoria y única a C44. Se obtiene el éxito original por C44 → C43 → B40. No se guarda otro identificador del éxito en el evento correctivo. La unicidad de la aprobación evita ejecutarla dos veces. La operación también comprueba por éxito original que otra aprobación no lo haya anulado antes.
4. Coordinar la confirmación con las entregas, devoluciones y restituciones del pedido. Usar el mismo orden de control para el pedido, paquete, partidas y actos financieros afectados cuando corresponda. Si un reembolso ya pasó al punto a partir del que puede materializarse, se trata como enviado. Los efectos internos y el evento correctivo se registran conjuntamente. El orden global de adquisición y las transiciones del envío al medio quedan por especificar en el diseño técnico.

### Qué ocurre con devoluciones y reembolsos existentes

Se recalcula la cantidad entregada vigente por partida. Si una devolución confirmada tiene un rango que excede el respaldo restante, la discrepancia deja en revisión el acto de devolución afectado y sus restituciones. Se conserva la devolución física y cualquier registro de entrada existente. El alcance inicial no divide automáticamente un reembolso afectado. Se revisa el acto completo aunque la corrección afecte solo uno de sus detalles.

| Situación al confirmar la corrección | Tratamiento propuesto |
|---|---|
| No existe devolución ni restitución sobre las unidades afectadas. | La entrega corregida reduce la cantidad elegible. No modifica la cantidad cancelada al cierre. |
| Hay devolución confirmada y todavía no se envió su restitución. | Conservar la devolución y bloquear el envío o la creación de otra restitución para ese acto mientras se revisa. El medio simulado todavía no recibe una orden. |
| La restitución fue enviada y su resultado es incierto. | Consultar el resultado con la misma referencia. No iniciar otro intento mientras pueda materializarse. Mantener la revisión hasta determinar si el cobro fue restituido. |
| La restitución ya se confirmó. | Conservar el acto y su efecto monetario. Finanzas revisa la discrepancia y autoriza, si procede, un acto posterior trazable. El diseño inicial no carga dinero al cliente ni revierte el acto de manera automática. |
| Se acredita posteriormente la entrega válida. | Registrar un nuevo éxito B40. Revisar los rangos y los resultados financieros antes de levantar el bloqueo. Levantar una discrepancia no crea otro reembolso. |

Para este borrador, el bloqueo se evalúa desde las entregas vigentes y los rangos confirmados. A48 conserva su estado financiero real. La condición de revisión impide enviar o reintentar cuando corresponde y debe reevaluarse inmediatamente antes de autorizar la salida al medio. La confirmación del cierre A35 y el importe autorizado de cancelación permanecen históricos. Se propone presentar la discrepancia junto al estado del pedido.

### Casos de aceptación

| Escenario | Resultado esperado |
|---|---|
| El solicitante intenta aprobar su propia corrección. | Se rechaza por separación de funciones. |
| Dos decisiones aprobatorias intentan anular el mismo éxito. | Solo una genera el evento correctivo. La segunda conserva su decisión y detecta la anulación previa. |
| Un reembolso pendiente aún no se envió y la devolución pierde respaldo. | El envío queda bloqueado. El acto de devolución conserva su historial. |
| La corrección coincide con el envío de un reembolso al medio. | Si aún no puede materializarse, se bloquea. Si ya puede materializarse, se concilia con la referencia existente. |
| El reembolso ya se pagó antes de anular la entrega. | Se conserva el pago y se registra la discrepancia para Finanzas. La cantidad cancelada al cierre no cambia. |

El alcance propuesto aún requiere aprobar los permisos y la política de recuperación financiera. Los escenarios son criterios documentales. Los límites decimales, la coordinación y los efectos concurrentes se probarán en los gestores después de aprobar el modelo. El cálculo es parte de un ejercicio simulado.
