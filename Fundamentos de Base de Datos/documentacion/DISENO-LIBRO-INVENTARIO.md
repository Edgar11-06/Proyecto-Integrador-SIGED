# Propuesta de libro de inventario integrado

Diseño conceptual para revisión de Fundamentos de Base de Datos. Complementa el [despacho del CU-01](DISENO-DESPACHO-CU01.md) y reutiliza B24, B26 y B27. Las decisiones siguientes se proponen para el modelo integrado.

## B24 — Posición de saldo

Una fila identifica una combinación de ubicación B23, variante A12 y, cuando se controla por lote, lote B25. `id_posicion` es la PK. Las FK a ubicación y variante son obligatorias. La FK a lote es opcional y se exige cuando la variante está bajo control por lote. El lote elegido debe corresponder a la variante.

- Sin lote, solo existe una posición por par ubicación–variante.
- Con lote, solo existe una posición por par ubicación–lote, bajo la regla de que cada lote identifica una variante. Si B24 conserva el ID de variante también en estas filas, lote → variante sería una dependencia adicional en ese subconjunto.
- Para evitar esa duplicación, se propone guardar en B24 una referencia a variante para posiciones sin lote, o una referencia a lote para posiciones con lote. Todas las posiciones conservan la FK a ubicación. Un CHECK exige exactamente una de las dos referencias. La variante efectiva de una posición con lote se obtiene de B25.
- Las unicidades se aplican por separado a los dos subconjuntos. Se propone un índice único filtrado en SQL Server y uno parcial en PostgreSQL para cada caso. La implementación debe probar ambos comportamientos.

B26–B27 forman el registro de cambios confirmados. Si B24 mantiene un saldo operativo, se actualiza en la misma transacción y se concilia con el saldo reconstruido desde el libro. La disponibilidad incorpora las reservas vigentes de A37. El identificador de posición permanece estable mientras existan movimientos o reservas que lo referencian.

## B26 — Cabecera de movimiento

Una fila identifica un acto de contabilización. PK propuesta `id_movimiento`. Registra el instante y una sola FK de origen. La familia se obtiene de la FK aplicable. En transferencia se conserva la etapa y en ajuste se obtiene la clase desde su autorización. Una salida digital tiene FK a B33 y admite una sola cabecera original por envío. Una reversión se registra como otro acto con referencia verificable al movimiento que corrige.

Los demás orígenes pueden requerir más de una contabilización por operación. Una transferencia, por ejemplo, puede salir del origen antes de que se confirme su recepción. La clave que evita duplicar una solicitud de contabilización debe distinguir cada etapa o fracción legítima. Se establecerá por proceso.

## B27 — Detalle del movimiento

Una fila representa una cantidad positiva de inventario que entra o sale de una posición. PK propuesta `id_detalle_movimiento`. Se proponen tres rutas de procedencia para reutilizar la misma tabla.

| Ruta | Referencias almacenadas | Cabecera y posición efectivas |
|---|---|---|
| Despacho digital | FK `asignacion` a B50.id y FK `id_detalle_reserva` a A37. | La cabecera B26 se obtiene por B50 → B34 → B33, buscando la salida de despacho de ese envío. La posición se obtiene por A37 → B24. |
| Recepción de compra | FK `id_detalle_recepcion` a B17 y FK `id_posicion` a B24. | La cabecera B26 se obtiene por B17 → B16, buscando la entrada de esa recepción. La posición se recupera por la FK directa. |
| Otros movimientos | FK `id_movimiento` a B26 y FK `id_posicion` a B24. El origen operativo debe vincularse mediante FK a la entidad correspondiente, en cabecera o detalle según el proceso. | La cabecera y la posición se recuperan por las referencias directas. |

Un CHECK de fila admite exactamente un origen entre `asignacion`, `id_detalle_recepcion` e `id_movimiento`. Exige `id_detalle_reserva` solo para la ruta digital y `id_posicion` para las otras dos. En la ruta digital, una única fila de B27 por par asignación–detalle de reserva conserva el total consumido de esa reserva para ese paquete. Antes de confirmar, debe verificarse que A37 y B50 refieren la misma partida, que B26 corresponde al envío y que las cantidades coinciden con el contenido del paquete. La cabecera, los detalles y el efecto en la reserva se confirman en una misma transacción. Se protege el vínculo de origen y se conserva la cabecera mientras existan detalles digitales que dependen de ella.

### Por qué derivar la cabecera en la ruta digital

Una asignación B50 identifica un único paquete y ese paquete pertenece a un envío. Si el envío tiene una única cabecera de despacho, guardar esa cabecera en cada tramo digital permitiría asociar distintos movimientos al mismo paquete por error. Guardar la posición además del detalle de reserva produciría una duplicación análoga. Una vista puede presentar el libro con las mismas columnas de cabecera y posición para las tres rutas. La vista se diseñará tras aprobar el esquema.

La propuesta elimina esas dependencias del subconjunto digital. En B24, las claves de negocio por subconjunto identifican la posición. En B27 digital, el par asignación–detalle de reserva determina la cantidad del tramo, y ninguna parte por sí sola la determina. Para demostrar FNBC del libro completo todavía hay que cerrar las candidatas y dependencias de cada origen y revisar cómo se representan ambas rutas en los gestores.

## Pruebas de diseño y siguiente cruce

| Comprobación prevista | Resultado esperado |
|---|---|
| Crear dos posiciones sin lote con la misma ubicación y variante | Se rechaza la segunda. |
| Registrar dos lotes de una misma variante en una ubicación | Cada lote obtiene una posición distinta. La variante se recupera desde cada lote. |
| Registrar un detalle con ambos pares de referencias o con un par incompleto | Se rechaza por dominio. |
| Consultar los detalles directos y digitales en el mismo libro | Todos exponen una cabecera y una posición efectivas. El tramo digital llega a una sola cabecera mediante su envío. |
| Confirmar un detalle digital sin su cabecera de despacho o con reserva de otra partida | Se rechaza la confirmación completa. |
| Reconciliar saldo tras confirmar un despacho y después registrar un retorno | La salida y la entrada quedan como actos distintos y explican el saldo final. |

## Revisión cruzada — Recepción parcial de una orden de compra

Ejemplo: B14 ordena diez unidades y B16 registra una primera recepción de seis. Si se aceptan las seis en el mismo lote y ubicación, B17 identifica la partida de compra y B27 registra una entrada de seis en la posición B24, bajo la cabecera B26. Quedan cuatro unidades pendientes de recibir. Si se aceptan cuatro y se rechazan dos, la posición disponible recibe cuatro y la incidencia queda en B43. El tratamiento de las dos rechazadas, incluida una posible custodia separada, queda sujeto a la política de recepción.

| Regla de diseño | Criterio de aceptación |
|---|---|
| Cada B17 referencia una recepción B16 y una partida B14. Ambas corresponden a la misma orden. Una partida B14 admite 0..N recepciones parciales. | Una recepción de otra orden se rechaza aunque coincidan proveedor y variante. |
| La entrada de compra usa la ruta de recepción de B27. Se propone una sola cabecera de entrada por B16 si se acepta mercancía. La FK B27 → B17 identifica la partida aceptada y la FK B27 → B24 identifica su posición. | Repetir la confirmación de B16 devuelve el resultado existente. Si se usa más de una posición, la suma de sus entradas coincide con la cantidad aceptada. |
| La variante de cada posición coincide con B14, obtenida de B24 o B25 según el control por lote. | Asignar el lote de otro SKU se rechaza aunque exista la posición. |
| Propuesta inicial sin tolerancia de sobreentrega. La suma aceptada de una partida no supera lo autorizado en B14. La confirmación concurrente serializa la comprobación por partida. | Si quedan cuatro y dos recepciones intentan aceptar tres cada una, solo una puede confirmar esas tres. La otra vuelve a validar la cantidad disponible. |

### Propuesta de confirmación y claves

Contabilizar cada recepción B16 **una sola vez al confirmarla**, cuando todas sus partidas ya tienen resultado de inspección y las cantidades aceptadas cuentan con una posición de destino. Una orden puede tener varias recepciones B16. La recepción parcial se maneja a ese nivel. Si una inspección sigue abierta, B16 permanece sin confirmar. Si una recepción se rechaza por completo, se conserva el resultado y sus incidencias sin generar una entrada de saldo disponible. La propuesta presupone que se puede esperar al cierre de B16 para disponer del inventario. Si el almacén necesita disponer de partidas mientras la inspección de otras sigue abierta, se debe revisar este grano.

| ID | Grano y claves propuestas para el tramo |
|---|---|
| B16 | Una recepción física de una orden B13. PK `id_recepcion`, FK a B13. La orden puede tener 0..N recepciones. La confirmación congela el resultado de recepción, con correcciones posteriores trazables. |
| B17 | Una partida de la orden dentro de una recepción. PK `id_detalle_recepcion`, candidata `(id_recepcion, id_partida_orden)`, FKs a B16 y B14. Las cantidades aceptada y rechazada son no negativas y su suma es positiva al confirmar. La cantidad recibida se obtiene sumándolas en una recepción cerrada. Si una partida se distribuye entre varios lotes o ubicaciones, B27 conserva esa distribución. |
| B26 | Una contabilización. La FK a B16 es obligatoria para una entrada por compra y su unicidad se aplica a ese subconjunto. B16 puede tener 0..1 cabeceras de entrada original. Una reversión tiene origen propio. |
| B27 | Una cantidad de B17 aceptada en una posición B24. Candidata en la ruta de recepción `(id_detalle_recepcion, id_posicion)`. La cantidad es positiva. El movimiento B26 se recupera desde B16. |

**Por qué se deriva B26.** B17 determina B16 y una recepción confirmada tiene a lo sumo una cabecera de entrada original. Guardar la cabecera en cada B27 de compra repetiría esa dependencia. En el tramo propuesto, cada candidata de B17 determina su resultado completo, y en B27 la cantidad distribuida depende del par partida de recepción–posición. Se usan valores individuales y se obtiene la cantidad recibida a partir de las cantidades de cierre. Para justificar FNBC del libro entero todavía deben revisarse las dependencias de las demás rutas y los atributos definitivos.

### Operación de confirmación

1. Verificar que la recepción esté lista y que sus detalles pertenezcan a la orden. Identificar de manera estable la confirmación por B16.
2. Coordinar confirmaciones simultáneas por partida B14. Releer el acumulado aceptado y comprobar que el nuevo ingreso cabe en la cantidad autorizada.
3. Verificar para cada B17 que las posiciones sean del SKU correcto y que las cantidades por posición sumen lo aceptado.
4. Si hay unidades aceptadas, registrar B26 y B27, aplicar el saldo operativo y confirmar B16 en la misma transacción. Si todas se rechazan, cerrar B16 con sus incidencias sin aplicar saldo disponible. Repetir la solicitud devuelve el resultado confirmado.

Con diez unidades ordenadas, una recepción que acepta seis deja cuatro pendientes. Una segunda puede aceptar esas cuatro con su propia cabecera. Si la primera recibe seis pero rechaza dos, solo acepta cuatro y quedan seis por surtir bajo la regla de reposición propuesta. Una recepción de seis que solo distribuye cinco en posiciones se rechaza completa hasta corregir la distribución.

Los escenarios de este documento son comprobaciones documentales. Su ejecución queda pendiente de aprobación del diseño.

## Transferencias y resoluciones en tránsito

Propuesta para [CU-04](CASO-TRANSFERENCIA.md). El tránsito se calcula por tramo de salida. B26–B27 registran cambios en posiciones físicas. B44 registra pérdidas confirmadas en tránsito.

| Acto | Procedencia propuesta | Efecto |
|---|---|---|
| Despacho | B26 identifica la confirmación de B31. B27 referencia la cabecera, la partida B32 y la posición B24 de origen. | Descuenta el saldo físico de origen y abre la cantidad en tránsito. |
| Recepción | B27 referencia la cabecera B26, el tramo B27 de salida y la posición B24 de destino. | Incrementa el saldo de destino y consume tránsito. |
| Retorno al origen | B27 referencia una cabecera B26 de retorno, el tramo B27 de salida y una posición B24 del almacén de origen. | Incrementa el saldo de origen al confirmar el retorno y consume tránsito. |
| Pérdida confirmada | B44 referencia la salida B27 y conserva cantidad positiva, motivo, referencia de resolución y autorización verificable. | Consume tránsito. El saldo del almacén ya se descontó al despachar. El efecto contable se revisará con C22. |

El tránsito es la salida confirmada menos recepciones, retornos y pérdidas del mismo tramo. Una diferencia en investigación puede registrarse como incidencia B43 y deja las unidades en tránsito. Si aparece una unidad declarada perdida, su recuperación requerirá un registro de corrección que preserve el resultado original.

### Confirmación y claves

1. Usar `(id_transferencia, referencia_confirmacion)` como candidata condicional de B26 para los actos de transferencia. Repetir la referencia con los mismos datos devuelve la confirmación previa. Reutilizarla con otros datos se rechaza.
2. Consolidar el tramo de salida por cabecera, partida y posición. Consolidar la recepción o el retorno por cabecera, tramo de salida y posición. La partida se recupera del tramo de salida para las dos rutas de entrada.
3. Verificar que la cabecera y sus tramos pertenezcan a la misma transferencia, que la posición corresponda al almacén de la etapa y que coincidan variante y lote cuando aplique. La referencia a un tramo para recepción, retorno o pérdida requiere una salida confirmada.
4. Serializar la recepción, el retorno y la pérdida sobre el tramo de salida antes de verificar el remanente. La validación y los efectos confirmados se guardan en la misma transacción. B44 debe reconocer reintentos con una referencia de resolución única dentro del tramo.
5. Como regla propuesta, cerrar al llegar a tránsito cero si se despachó lo solicitado o se canceló el remanente. La autorización de reenvíos y reposiciones queda por acordar.

| Escenario de aceptación | Resultado esperado |
|---|---|
| Salen seis, llegan cuatro, regresa una y se confirma una pérdida. | Tránsito cero. Origen registra salida de seis y entrada de una. Destino registra entrada de cuatro. B44 explica la unidad restante. |
| Se reporta una diferencia antes de resolverla. | El saldo en tránsito se conserva. |
| Una recepción y una pérdida compiten por la última unidad. | Solo una consume el remanente. La otra vuelve a validar. |
| Se repite una confirmación de retorno o pérdida. | Se recupera el resultado original con un solo efecto. |
| Se intenta recibir contra una salida de otra transferencia o colocar el producto en la posición de otro lote. | Se rechaza la confirmación completa. |

La [ficha de B44](DISENO-MERMA-TRANSITO.md) desarrolla las propuestas para reconocer la pérdida y registrar una recuperación posterior. Quedan pendientes la validación contable y las pruebas en ambos gestores.

## Matriz consolidada de rutas de B24–B27

Esta matriz reúne el despacho digital, la recepción, la venta en caja y las tres etapas de transferencia. Complementa las fichas del [diccionario operativo](ER-DICCIONARIO-OPERATIVO.md). Cada tramo B27 representa una cantidad positiva. El signo del cambio se obtiene del tipo de contabilización. Se propone una sola cabecera B26 por confirmación, con los detalles registrados en la misma transacción.

| Ruta | Identidad propuesta de B26 | Referencias de B27 y candidata por ruta | Posición y efecto |
|---|---|---|---|
| Despacho digital | Un despacho original por envío B33. | B50 por `id` y A37 por detalle de reserva. Candidata por ambas referencias. La cabecera se obtiene de B50 → B34 → B33. | Se obtiene desde A37. Salida y consumo de la reserva. |
| Recepción de compra | Una entrada original por recepción B16 con unidades aceptadas. | B17 y B24. Candidata por partida recibida y posición. La cabecera se obtiene de B17 → B16. | Posición directa. Entrada de unidades aceptadas. |
| Venta POS | Una salida original por venta A23 confirmada. | A24 y B24. Candidata por partida vendida y posición. La cabecera se obtiene de A24 → A23. | Posición directa. Salida por venta física. |
| Despacho de transferencia | B31 y referencia estable de confirmación. El tipo registra que es salida. | B26, B32 y B24. Candidata por cabecera, partida y posición. | Posición de origen. Salida del almacén y apertura de tránsito. |
| Recepción de transferencia | B31 y referencia estable de confirmación. El tipo registra que es recepción. | B26, tramo de salida B27 y B24. Candidata por cabecera, tramo y posición. | Posición de destino. Entrada y consumo del tránsito. |
| Retorno de transferencia | B31 y referencia estable de confirmación. El tipo registra que es retorno. | B26, tramo de salida B27 y B24. Candidata por cabecera, tramo y posición. | Posición del almacén de origen. Entrada de retorno y consumo del tránsito. |

Para estas rutas, B27 admite exactamente el conjunto de referencias de la operación que corresponde. En compra, POS y despacho digital, el vínculo derivado debe producir una única cabecera publicada. La unicidad de B26 por origen ayuda a obtener ese resultado. La transacción de confirmación debe garantizar que exista la cabecera y protegerla mientras se deriven detalles. En transferencia, la cabecera debe corresponder a la misma B31 que la partida o el tramo de salida. Se debe validar que el tipo, la posición, la variante y el lote sean compatibles. Estas reglas cruzan filas y requieren controles adicionales a las FK o CHECK de fila.

### Saldo de posición

Para el primer borrador se propone calcular el saldo físico de B24 desde las entradas y salidas confirmadas de B26–B27. El saldo inicial requiere un movimiento de apertura de origen verificable, por especificar junto con ajustes. Las reservas vigentes reducen la disponibilidad, y al despachar se consumen junto con la salida. La mercancía en tránsito se calcula por tramo y queda fuera del saldo disponible de origen y destino.

Cuando una operación pueda consumir la misma posición que otra, ambas deben coordinarse sobre la posición antes de releer el saldo y las reservas. El conjunto de posiciones se procesa en orden estable. Si posteriormente se necesita un saldo operativo materializado, definir su actualización en la misma transacción y una comprobación contra el libro. La ficha de B24 conserva por ahora su identidad de ubicación y variante o lote.

### Matriz de devoluciones, ajustes y correcciones

Propuestas para el primer alcance. Cada tramo conserva una cantidad positiva. La conciliación monetaria asociada se rige por los casos de devoluciones y [cuentas por pagar](DISENO-CUENTAS-POR-PAGAR.md).

| Ruta | Identidad propuesta de B26 | Referencias o clave de B27 | Efecto y límite |
|---|---|---|---|
| Devolución de cliente | A46 y referencia estable de confirmación. Puede haber varios ingresos confirmados por devolución. | Cabecera B26, detalle aceptado A47 y posición B24. Un total por esa combinación dentro del acto. | Entrada a posición de venta o revisión según inspección. El acumulado por A47 respeta lo aceptado. |
| Devolución a proveedor | B45 y referencia estable de confirmación. Puede haber varias salidas por devolución. | Cabecera B26, partida B46 y posición B24. Un total por combinación dentro del acto. | Salida física. Comprobar existencia, SKU, lote y cantidades acumuladas, incluido lo recibido en B17. |
| Ajuste de saldo | Un movimiento original por B30 confirmado. | Un tramo por ajuste en el primer alcance. La posición se obtiene de B30 o, para un ajuste basado en conteo, se propone derivarla de B29 y evitar guardarla dos veces. | Entrada o salida según el signo de la variación autorizada. Un conteo conserva lo observado. El ajuste explica el cambio aplicado. |
| Saldo inicial | Un movimiento original por ajuste B30 de apertura, autorizado y basado en un conteo B29. | Misma ruta del ajuste. La posición se obtiene del conteo y del ajuste asociado. | Entrada inicial positiva. Máximo una apertura por posición. Debe ser su primer movimiento y coincidir con el conteo aprobado. Una posición que inicia en cero no necesita movimiento. |
| Merma física en almacén | Un movimiento original de ajuste B30 respaldado por una merma confirmada B44 de almacén. | Misma ruta del ajuste. Identificar posición y cantidad autorizadas desde el origen. | Salida única. La incidencia B43 y la merma B44 documentan la anomalía y la resolución. Solo B26–B27 aplican el saldo. |
| Recuperación de pérdida en tránsito | B44 y referencia estable de confirmación. Se admiten recuperaciones parciales. | Cabecera B26 y posición receptora. Candidata por cabecera y posición. B44 se obtiene de la cabecera. | Entrada tras recepción física. Acumulado no mayor que lo perdido. El tránsito original conserva su cierre. |
| Reversión simple | FK única al movimiento B26 original. Una reversión total por acto en el alcance propuesto. | FK única al tramo original B27. Desde él se recuperan cabecera original, cabecera inversa, posición y cantidad. | Efecto físico opuesto. Se conserva el movimiento original. Esta ruta queda limitada a actos aprobados para reversión simple. |

### Controles de apertura, merma y reversión

- **Apertura.** La ventana de carga inicial y los permisos de confirmación requieren aprobación. Serializar por posición para que no se aplique una apertura después de su primer movimiento. Si el arranque incorpora inventario ya existente, preservar el conteo documentado y su autorización.
- **Ajustes y mermas.** Si B30 referencia un conteo o una merma que ya determina la posición, evitar almacenar otra referencia que pudiera contradecirla. Para el primer alcance se propone un ajuste por una sola posición, con procedencia y autorización verificables. Los importes físicos se obtienen de la variación autorizada. La merma en tránsito consume tránsito en B44. Su despacho ya descontó el almacén.
- **Reversión simple.** Comprobar que el acto original está confirmado y pertenece a un tipo habilitado. Validar que la nueva salida, si aplica, no deje saldo físico insuficiente ni afecte reservas vigentes. Registrar todos los tramos inversos en una transacción y exigir un tramo inverso por cada tramo original, una sola vez. La regla se propone para ajustes simples que se puedan compensar sin efectos adicionales. La apertura, las compras, las ventas, los despachos con reserva, las transferencias, las devoluciones y las recuperaciones requieren su corrección de negocio si tienen efectos en reservas, tránsito o conciliación. Se definirán con sus casos y autorizaciones.

| Escenario de revisión | Resultado esperado |
|---|---|
| Se autoriza la apertura de una posición en siete unidades y se repite la confirmación. | El saldo sigue en siete y hay una sola apertura. |
| Se detecta una merma de dos unidades en almacén y se confirma su ajuste. | Una incidencia, una resolución y una sola salida de dos. |
| Se devuelven dos unidades al proveedor de seis aceptadas. | Salida de dos y reducción de la cantidad elegible para nuevas conciliaciones. El ajuste monetario tiene su propio registro. |
| Se recuperan dos unidades de una pérdida confirmada de tres. | Se registra entrada de dos y queda una recuperable. El tránsito original no se reabre. |
| Se revierte un ajuste positivo de cinco, pero solo quedan cuatro disponibles. | Se rechaza la reversión del ajuste completo. |

La matriz completa las propuestas de procedencia para estas rutas. Quedan por validar su alcance, aplicar las referencias al diccionario de B26–B27, definir los tipos autorizados de reversión y probar las reglas en los dos gestores.
