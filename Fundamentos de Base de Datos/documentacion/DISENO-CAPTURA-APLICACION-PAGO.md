# Captura y aplicación de pagos en ventas

Propuesta para la decisión D02 del [modelo integrado](APROBACION-MODELO-DATOS.md). Complementa [CU-01](CASO-PEDIDO-PARCIAL.md), [CU-08](AMSI-CASOS-OPERATIVOS.md) y el [historial de estados](DISENO-ESTADOS-VENTAS-PEDIDOS.md). Los pagos y la pasarela son simulados.

## Granos y cardinalidades

| ID | Qué registra | Cardinalidad propuesta |
|---|---|---|
| A38 | Una operación digital dirigida al pedido, con tipo, resultado, medio, importe de la operación y referencia de origen. | Un pedido puede tener 0..N operaciones. Una captura aprobada puede respaldar 0..1 aplicaciones A25. Rechazos y otras operaciones no respaldan una aplicación. |
| A25 | Un acto que aplica un importe a una venta. Para POS se registran medio e importe neto. Para digital se identifica la captura aprobada, de la cual se obtienen medio e importe. | Una venta puede tener 0..N aplicaciones durante su preparación. Al confirmarse, sus aplicaciones válidas deben cubrir el total. Cada aplicación digital usa una sola captura por su importe completo. |
| A48 | Una restitución vinculada al pago original y su devolución o cancelación. | Una aplicación A25 puede tener 0..N restituciones. El total confirmado y el pendiente que todavía pueda materializarse no superan el importe reembolsable. |

Se propone que una captura digital corresponda a una venta y se aplique íntegramente una sola vez. Una venta puede reunir varias capturas. Repartir una captura entre ventas, aplicarla parcialmente o combinar monedas requiere ampliar este alcance. En POS, el medio e importe se registran directamente en A25 y el efectivo se registra neto de cambio.

## Claves, tipos y datos derivados

| Tabla | Referencias y unicidades |
|---|---|
| A38 | PK BIGINT `id_transaccion_pago`. FK obligatoria a A33 y a A26. Candidata `(origen, referencia_operacion)`, con referencias textuales normalizadas que identifican una operación del medio simulado. Importe DECIMAL(19,2) / NUMERIC(19,2). Para una captura el importe es positivo. |
| A25 | PK BIGINT `id_pago_venta` y referencia interna global UNIQUE. En digital exige `id_captura` a A38, UNIQUE cuando tenga valor. La venta efectiva se obtiene de A38 → A33 → A23. En POS se exigen FK a A23, FK a A26 e importe positivo DECIMAL(19,2) / NUMERIC(19,2). En digital, los campos de venta, medio e importe directos quedan nulos. |

Los datos efectivos de una aplicación digital se reconstruyen desde A38. La fecha de aplicación corresponde al acto de A25 y puede diferir de la fecha de captura. Tipo y resultado en A38 deben permitir distinguir una captura aprobada de otros registros. La referencia identifica la operación del medio, que puede producir notificaciones repetidas. Una notificación repetida se reconoce por esa referencia y debe cotejarse con el contenido ya registrado. La eventual evolución temporal de operaciones ambiguas se revisará con el flujo de conciliación.

**Dependencias.** En A38, el par origen–referencia determina los atributos de la operación. Ambos componentes pueden repetirse por separado según la política del medio. En A25, la PK y la referencia interna son candidatas simples. La captura es candidata en el subconjunto digital. La ruta digital deriva medio e importe desde A38 y la venta desde el pedido, bajo la propuesta de una venta por pedido. La aplicación exige que exista la cabecera A23, aunque aún esté en preparación. Su vínculo a A33 debe quedar protegido mientras existan aplicaciones. La relación derivada se valida al confirmar. Si se aprueba más de una venta por pedido, se debe revisar cómo identificar la venta efectiva.

## Confirmación de la venta

1. Registrar cada operación A38 por su referencia de origen. Comprobar que el pedido existe y que un resultado aprobado corresponda a una captura válida.
2. Al preparar la venta del pedido, coordinar sus aplicaciones y la reserva. Cada captura se vincula como máximo una vez. Validar pedido, moneda y total. Si la suma queda por debajo de lo requerido, el pedido sigue pendiente de confirmación. Si una captura dejaría un excedente, se deriva a conciliación del cobro y no se aplica parcialmente en este alcance.
3. Cuando el conjunto de aplicaciones válidas cubra el total, confirmar A23 y el pedido en la misma operación. Guardar en A30 y A35 como origen del cambio la **captura cuya aplicación completó el total**. Las capturas anteriores se rastrean mediante A25. Un evento por cabecera identifica ese cambio.
4. Si hubo abandono, vencimiento o un cobro aprobado que no se puede aplicar, conservar la captura e iniciar conciliación. El [flujo de captura sin aplicar](#restitución-de-una-captura-sin-aplicar) permite tramitar la restitución desde A38. Cuando ya existe A25 para esa captura, la restitución identifica el pago aplicado y su origen en la venta o pedido.

| Escenario de aceptación | Resultado esperado |
|---|---|
| Una venta digital por 1,000 MXN recibe capturas válidas de 600 y 400. | Dos aplicaciones que obtienen la misma venta desde el pedido. Se confirma cuando la de 400 completa el total y queda referenciada en A30 y A35. |
| Se repite la confirmación de la captura de 400. | Una sola operación reconocida, una sola aplicación y una sola transición por cabecera. |
| Se intenta aplicar una captura de otro pedido. | Se rechaza la aplicación. |
| Una aplicación nueva superaría el total reconocido. | Se conserva el cobro para revisión y se mantiene el total aplicado previo. |
| Se intenta distribuir una captura entre dos ventas. | Se rechaza bajo el alcance inicial. |

## Restitución de una captura sin aplicar

Se propone una segunda ruta en **A48** para una captura digital aprobada de **A38** que quedó sin aplicación A25. Podría ocurrir si la captura se confirma después de que vence la reserva o si su importe excede lo requerido y no se admite una aplicación parcial. Se conserva el cobro simulado y se registra un acto de restitución por el importe completo, sujeto a la resolución de conciliación. Esta ruta permite identificar el origen aunque no haya una venta confirmada.

| Ruta A48 | Origen obligatorio | Importe y vínculos |
|---|---|---|
| Pago aplicado | FK a A25. Para el alcance inicial, una FK de procedencia a devolución A46 o cancelación terminal A35. | Importe positivo almacenado. El total confirmado y los pendientes que puedan materializarse respetan el saldo reembolsable. |
| Captura sin aplicar | FK a la captura aprobada A38. Se exige motivo de conciliación y una sola restitución por captura en esta ruta. | La cantidad monetaria se obtiene del importe íntegro de A38. A25 y las referencias a devolución o cancelación de la ruta aplicada quedan nulas. El pedido se obtiene de A38. |

Se propone PK BIGINT en ambos gestores y candidata general por referencia interna global de A48. La captura es candidata condicional para su restitución total. A48 conserva estado e instante del acto. La PK o la referencia interna identifican esos datos. En la ruta directa, la captura determina el importe y su pedido, y estos se obtienen de A38. Las restricciones por ruta exigen un origen y sus campos aplicables. La FK comprueba la existencia de la captura. La aplicación verifica su clase, resultado y elegibilidad.

### Cómo se confirma y se reconoce un reintento

1. Conciliar el resultado de A38. Confirmar que se trata de una captura aprobada cuyo importe no se aplicó ni se puede aplicar conforme a la resolución. Si el resultado del cobro es incierto, verificarlo antes de iniciar la restitución.
2. Coordinar la conciliación y la aplicación de pagos sobre el pedido y la captura, con el mismo orden en ambos flujos. Releer si existe A25 o A48 directo. El registro de una restitución directa pendiente reserva la captura para esta ruta. Después de ese registro no se permite crear A25 para la captura. Si ya existe A25, la restitución se tramita por ese pago.
3. Registrar A48 pendiente con referencia estable antes de solicitar la operación simulada. Si se pierde la respuesta, consultar por la referencia antes de intentar otra operación. Registrar una sola confirmación y conservar el resultado previo en reintentos.
4. Si el medio comunica un fallo definitivo, conservar el intento. Si procede reintentar, se mantiene el mismo A48 y se registra una nueva operación A38 con otra referencia externa, según la regla siguiente. La captura sigue reservada para su resolución.

| Escenario de revisión | Resultado esperado |
|---|---|
| La pasarela aprueba 400 MXN tras vencer la reserva. La captura queda sin A25 y conciliación autoriza devolverla. | A48 identifica A38. Se restituye íntegramente el cobro simulado y se conserva el estado legítimo del pedido. |
| Aplicar la captura compite con tramitar su restitución directa. | Solo se registra una ruta. La otra operación verifica el resultado al continuar. |
| Se recibe dos veces la confirmación de la restitución de 400 MXN. | Se conserva un solo acto confirmado y un solo efecto. |
| Se intenta restituir por ruta directa una captura que ya tiene A25. | Se rechaza esa ruta y se revisa la devolución o cancelación vinculada al pago. |
| Se intenta tramitar una restitución parcial de una captura sin aplicar. | Queda en revisión. El alcance propuesto solo admite restitución íntegra. |

## Historial de intentos externos

**A48 registra la restitución de negocio y A38 registra cada intento de ejecutarla en el medio simulado.** Se propone que A38 admita una ruta de operación de cobro ligada al pedido y otra ruta de intento de restitución ligada por FK a A48. Para el intento, el importe esperado se obtiene de A48 y su origen. Cuando A48 restituye una captura sin aplicar, el pedido y el medio se obtienen desde esa captura. El resultado del intento y sus instantes pertenecen a A38. Si el medio devuelve un importe distinto al esperado, se preserva la discrepancia para conciliación y no se confirma la restitución con ese resultado.

| Regla | Aplicación en el borrador |
|---|---|
| Un intento por referencia externa | A38 conserva UNIQUE por origen y referencia de operación. Repetir una notificación por esa referencia actualiza o recupera el mismo intento mediante una transición válida, según su resultado. Si ya terminó, el resultado definitivo se preserva. |
| Reintentar después de fallo | La restitución A48 admite 0..N intentos. Se registra uno nuevo con otra referencia únicamente cuando todos los anteriores que podrían materializarse tienen resultado definitivo y ninguno confirmó la restitución. Si hay un resultado incierto, se concilia antes del reintento. |
| Un único efecto | Coordinar por A48 la autorización de intentos y la confirmación. Se admite a lo sumo un intento en curso y uno exitoso como máximo. El éxito confirma A48 una sola vez. Un resultado incompatible queda en revisión. |
| Referencias según ruta | A38 conserva las referencias de pedido, medio e importe en la ruta de cobro. La ruta de restitución usa FK a A48 y deriva esos datos en el flujo de captura sin aplicar. Las referencias directas de la otra ruta quedan nulas. Se verifica que A48 exista antes de registrar el intento. |

La referencia A48 → A38 identifica la **captura original**. La FK A38 → A48 identifica una **operación posterior de restitución**. Se controla el tipo en ambas direcciones. El orden de registro es captura original, A48 y luego los intentos. El flujo documentado se limita a restituciones digitales de capturas sin aplicar. Si se incorpora esta ruta de intentos a un pago aplicado, se debe confirmar de qué operación se obtienen medio y pedido.

| Escenario de revisión | Resultado esperado |
|---|---|
| Se intenta registrar otra operación mientras falta confirmar el resultado anterior. | La restitución queda en conciliación y el nuevo intento no se inicia. |
| El primer intento falla de forma definitiva y el segundo se confirma. | Dos filas A38, una sola restitución A48 y un solo efecto monetario. |
| Una captura de un pedido se intenta aplicar a una venta de otro pedido. | La ruta digital recupera la venta del pedido de origen. La solicitud incompatible se rechaza. |

Revisión documental con cifras ficticias. El alcance propuesto supone una venta por pedido y que el medio permite distinguir de manera fiable un fallo definitivo de un resultado incierto. Falta validar estados, redondeo y alcance para restituciones de pagos aplicados. Se mantienen las 150 tablas.
