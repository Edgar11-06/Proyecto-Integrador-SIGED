# CU-01 — Trazabilidad del despacho de inventario

Propuesta para revisión de Fundamentos de Base de Datos. Complementa el [caso de uso](CASO-PEDIDO-PARCIAL.md) y desarrolla RN-06, RN-07, RN-10 y RN-19. Reutiliza los IDs del inventario confirmado de 150 tablas.

## Hechos y relaciones

| ID | Grano para este flujo | Vínculo y cardinalidad propuestos |
|---|---|---|
| A36 | Una reserva del pedido, con vigencia. | Un pedido A33 puede tener 0..N reservas en su historial. Cada reserva corresponde a un pedido. |
| A37 | Una cantidad reservada de una partida, en una posición de inventario. | Cada detalle tiene una reserva A36, una partida A34 y una posición B24. Una partida puede repartirse entre 0..N detalles. La partida y la cabecera deben ser del mismo pedido. |
| B24 | Una posición de saldo, con identidad estable. | Cada posición identifica una variante y ubicación. Cuando aplique control por lote, distingue también B25. La identidad de la posición debe corresponder al mismo SKU que la partida. |
| B50 | Cantidad de una partida empacada en un paquete. | Conserva la PK `(id_paquete, id_partida)`. Una asignación preparada puede tener cero salidas. Una asignación despachada puede tener varias si toma unidades de varios detalles de reserva. |
| B26 | Cabecera de salida de inventario del envío digital. | Para CU-01, un envío B33 tiene a lo sumo una salida confirmada B26. Correcciones y retornos se registran como movimientos posteriores con su propio origen. |
| B27 | Un tramo de salida de una asignación que consume un detalle de reserva. | Cada salida del CU-01 referencia su cabecera B26, la asignación B50 y el detalle A37. Cada detalle A37 puede consumirse en 0..N tramos. |

La trazabilidad responde tres preguntas distintas. A37 indica de dónde se apartaron las unidades. B50 indica en qué paquete viajaron. B27 indica qué cantidad salió físicamente de cada posición. Un paquete con dos unidades puede consumir una unidad de cada posición y seguir apareciendo como una sola asignación B50.

## Claves y normalización del tramo

Todos los identificadores propuestos usan dominio entero positivo y tipo BIGINT en ambos gestores. Las cantidades de este caso son enteras positivas, de tipo INTEGER en ambos motores. Las columnas obligatorias del tramo carecen de valor por defecto.

- **A37.** PK propuesta `id_detalle_reserva`. Candidata `(id_reserva, id_partida, id_posicion)` si cada combinación guarda un único total originalmente reservado. FK obligatorias a A36, A34 y B24. `cantidad_reservada` es positiva. Ningún componente por separado identifica el total. La identidad del pedido se verifica entre A36 y A34.
- **B50.** Usa `id` como PK y conserva `(paquete, partida)` como candidata UNIQUE. B27 referencia `B50.id`. Las dependencias identificadas son `(id_paquete, id_partida) → id, cantidad_empacada` e `id → paquete, partida, cantidad_empacada`. Ambos determinantes son superclaves.
- **B26.** PK propuesta `id_movimiento`. Cada salida de despacho referencia B33. La unicidad del envío aplica al subconjunto de salidas de despacho digital. Otras operaciones y sus referencias se revisarán al integrar el libro de movimientos.
- **B27.** Propuesta para el tramo de despacho: PK `id_detalle_movimiento`, FK a B26, FK `asignacion` a B50.id, FK `id_detalle_reserva` a A37 y `cantidad_salida` positiva. La posición se obtiene de A37 para las salidas del CU-01. El diseño general de B27 debe definir la procedencia de posición en otros tipos de movimiento. El par asignación y detalle de reserva identifica un único consumo en este flujo si se confirma cada envío una sola vez. Dado que el envío de la asignación determina la cabecera de despacho en este subconjunto, una versión que guarde ambas referencias exige revisar esa dependencia al cerrar B27. Evaluar derivar B26 desde la asignación en salidas digitales o documentar y garantizar la consistencia del vínculo antes de aprobar el diccionario.

La atomicidad de atributos sustenta 1FN en este tramo. Las candidatas de A37 y B50 determinan la fila completa y las cantidades dependen del grano completo, lo que permite revisar 2FN. Recuperar pedido, variante y posición desde su hecho de origen evita duplicarlos en B27. La demostración de 3FN y FNBC de B27 queda abierta hasta decidir cómo se representa su relación con B26 para todos los orígenes. La ficha final de B24 deberá justificar la clave de posición con y sin lote y su unicidad equivalente en los dos gestores.

## Reglas de despacho

1. Localizar el envío en preparación y sus paquetes. Comprobar que cada paquete a despachar tenga contenido y que cada partida empacada pertenezca al mismo pedido que el envío.
2. Coordinar las operaciones de despacho, cancelación y vencimiento sobre las partidas y reservas afectadas. Reservar o consumir capacidad en las posiciones B24 con el mismo orden de adquisición de recursos en todos los flujos. Propuesta de orden a validar al diseñar las demás operaciones: partidas, detalles de reserva, posiciones. Dentro de cada grupo, recorrer IDs en orden ascendente.
3. Releer cantidades confirmadas bajo ese control. Para cada partida, la cantidad despachada acumulada más la cancelada más la nueva salida debe ser menor o igual a la pedida. Para cada A37, el consumo acumulado más la cantidad liberada y el nuevo consumo debe ser menor o igual a la reserva original. Cada tramo debe apuntar a la misma partida por A37 y B50. La posición debe conservar disponibilidad para aplicar la salida.
4. Confirmar que las líneas de salida de cada asignación suman exactamente su cantidad empacada. Registrar salida, consumo de reserva y confirmación del envío en una transacción. Propuesta de fuente de verdad: B26–B27 para movimientos confirmados. B24 puede mantener el saldo operativo si la actualización pertenece a esa misma transacción y se diseña una conciliación con el libro.
5. La repetición de la confirmación del mismo envío debe devolver el resultado confirmado sin registrar otra salida. Una vez publicado el despacho, proteger el empacado y sus referencias frente a cambios directos. Cualquier corrección debe dejar un movimiento trazable.

La entrega exitosa en B40 informa lo recibido. El descuento de inventario se produce al despachar, de modo que un intento fallido y otro exitoso sobre el mismo paquete conservan la misma salida. Una cancelación libera solo el remanente sin despachar. El retorno de mercancía se documentará con su flujo y confirma una entrada separada cuando corresponda.

## Escenarios de aceptación

| Escenario | Resultado esperado |
|---|---|
| A34 solicita tres unidades. B50 empaca dos en paquete 201. Una unidad proviene de cada una de dos posiciones. | B27 contiene dos tramos de una unidad, que comparten la asignación y tienen distintos A37. Queda una unidad por despachar. |
| Se registra un tramo de reserva correspondiente a otra partida del mismo SKU. | Se rechaza por discordancia de partida. |
| El contenido de B50 suma dos y las salidas propuestas suman una. | La confirmación se rechaza sin aplicar cambios parciales. |
| Despacho y cancelación compiten por la última unidad. | Una operación obtiene la unidad. La otra vuelve a validar y respeta el resultado ya confirmado. |
| Se repite la solicitud de confirmación del envío tras perder la respuesta. | Se recupera la confirmación anterior sin duplicar B26, B27 ni el descuento. |
| La confirmación falla antes de completar el registro. | Salida, consumo de reserva, saldo y estado se mantienen coherentes. El envío puede reintentarse. |
| El paquete tiene un intento fallido y luego uno exitoso. | B40 guarda los dos eventos. El saldo de inventario conserva una sola salida. |

## Contraste con el libro de movimientos integrado

Revisión conceptual de los otros orígenes del inventario. Los vínculos son candidatos para verificar al documentar cada proceso.

| Operación | Origen identificable | Efecto que debe rastrear B27 |
|---|---|---|
| Venta física | Partida A24 de una venta POS | Salida de la posición que entrega la mercancía. Una partida puede surtirse desde varias posiciones. |
| Despacho digital | Asignación B50 y reserva A37 | Salida de la posición reservada y vínculo con el paquete. |
| Recepción parcial | Partida de recepción B17 | Entrada de lo recibido y aceptado a la posición y lote correspondientes. Puede repetirse la recepción sobre la partida de compra B14. |
| Transferencia | Partida B32 y etapa del traslado | Salida de origen y entrada de destino. Entre ambas puede existir inventario en tránsito. Registrar por etapa permite conciliar casos parciales. |
| Ajuste y merma | Ajuste autorizado B30 o merma B44 según la política a confirmar | Entrada o salida con motivo y autorización rastreables. Coordinar ambos orígenes para que una merma aprobada produzca un solo efecto. |
| Devolución del cliente | Partida de devolución A47 y resultado de recepción | Entrada a una posición de mercancía aceptada o de revisión. La autorización y el reembolso tienen su propio ciclo. |
| Devolución al proveedor | Partida B46 | Salida de la posición de la mercancía devuelta, asociada a la devolución B45. |

**Criterio común.** B26 agrupa una contabilización de inventario. B27 representa un cambio de cantidad en una posición. La operación que genera el cambio puede imponer restricciones adicionales de variante, lote, origen, autorización o cantidad. Una referencia de origen debe tener integridad referencial y granularidad suficiente para distinguir contabilizaciones parciales. Una misma operación puede producir varios tramos válidos. La deduplicación debe identificar el tramo o acto de contabilización según el proceso.

**Decisión abierta.** Para el despacho digital, derivar B26 desde el vínculo de B50 a B33 evita la dependencia adicional observada. Guardar B26 directamente en cada B27 simplifica las consultas generales del libro, pero en el subconjunto digital requiere examinar si la dependencia `asignacion → movimiento` causa una anomalía y cómo se garantizaría su consistencia. Se propone comparar ambas representaciones con los siete orígenes antes de elegir una forma de integración. Cualquier especialización que requiera una tabla adicional necesita una revisión del reparto y aprobación previa.

Validación realizada en esta etapa: revisión documental del encadenamiento A37–B50–B27, de siete escenarios de aceptación y del contraste con los otros orígenes. Ejecución en gestores pendiente. La [propuesta de libro integrado](DISENO-LIBRO-INVENTARIO.md) resuelve a nivel conceptual cómo derivar la cabecera de un despacho digital y cómo distinguir posiciones con y sin lote.
