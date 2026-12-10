# Revisión de normalización de B24, B26 y B27

Revisión documental de Fundamentos de Base de Datos. Usa la [matriz de rutas](DISENO-LIBRO-INVENTARIO.md) y las [fichas operativas](ER-DICCIONARIO-OPERATIVO.md). Las dependencias se expresan con los nombres del borrador. Una candidata por subtipo solo identifica filas en ese subtipo. Cada tabla conserva su PK técnica como candidata general.

## B24 — existencias_inventario

**Grano.** Una posición por ubicación y variante sin lote, o por ubicación y lote. Un lote B25 identifica una variante. La variante efectiva se obtiene de B25 cuando existe lote. El saldo se obtiene del libro.

| Alcance | Candidata | Dependencia identificada |
|---|---|---|
| Todas las posiciones | `id_posicion` | `id_posicion → id_ubicacion, id_variante, id_lote`. |
| Sin lote | `(id_ubicacion, id_variante)` | El par identifica la posición. El lote queda nulo. |
| Con lote | `(id_ubicacion, id_lote)` | El par identifica la posición. La FK directa a variante queda nula y la variante se obtiene de B25. |

**1FN.** Una fila identifica una posición. No se guardan listas de lotes ni saldos por canal en la misma fila. **2FN.** Una ubicación puede contener varias variantes y lotes. Una variante o lote puede existir en varias ubicaciones. Los pares completos identifican la posición. **3FN y FNBC.** Al conservar rutas excluyentes, se evita guardar en la fila con lote una variante que el lote ya determina. Al derivar el saldo desde B26–B27 se evita reconciliar una segunda representación en el borrador inicial. Bajo estos granos, los determinantes identificados son candidatas generales o del subconjunto que se analiza. Esto sustenta la revisión preliminar de FNBC por ruta.

**Regla del borrador.** Toda variante controlada por lote usa posiciones con lote. La variante sin control usa la referencia directa. A12 guarda el indicador, que se protege cuando existe el primer movimiento o reserva. La FK y el CHECK de exclusividad se complementan con una validación que consulta la variante. En ambos gestores se verificará por separado la unicidad de cada par con el otro origen nulo.

## B26 — movimientos_inventario

**Grano.** Un acto confirmado. La PK `id_movimiento` determina el instante, las referencias de origen y, cuando corresponde, la etapa de transferencia y la referencia de confirmación. Las siguientes candidatas se proponen dentro de sus rutas.

| Ruta | Candidata de origen | Dependencia que se debe revisar |
|---|---|---|
| Despacho digital, recepción de compra y venta POS | Envío B33, recepción B16 o venta A23, respectivamente. | Cada origen identifica el único acto original de su ruta. |
| Ajuste, apertura y merma física | Ajuste B30. | El ajuste identifica la cabecera. El origen operativo del ajuste puede determinar su subtipo. Evitar que B26 conserve dos clasificaciones equivalentes. |
| Transferencia, devolución de cliente, devolución al proveedor y recuperación | Par origen–referencia de confirmación, según la ruta. | Un origen puede tener varias fracciones. La referencia puede repetirse entre orígenes. El par determina la confirmación, incluido el efecto cuando el tipo distingue etapas. |
| Reversión simple | Movimiento B26 original. | El original identifica como máximo una reversión total. |

**1FN.** Cada atributo contiene un valor individual. Una cabecera describe un solo acto. **2FN.** En las candidatas compuestas, ni el origen ni la referencia identifican por sí solos el instante o todos los datos de la confirmación. Si se fija una referencia global única, se debe revisar la minimalidad. **3FN y FNBC.** El borrador elimina el tipo general almacenado, ya que la FK aplicable identifica la familia. Se conserva la etapa de transferencia. B31 por sí sola no determina si un acto es despacho, recepción o retorno. La etapa y el instante dependen de la confirmación identificada por origen y referencia. La revisión queda sujeta a que se mantengan el grano y las reglas de referencia por ruta.

**Control adicional.** La PK y las unicidades identifican el acto. La confirmación debe verificar que su origen sea válido y que los tramos esperados existan. Una repetición con la misma referencia y otros datos se rechaza conforme a la política de reintentos.

## B27 — detalles_movimiento_inventario

**Grano.** Un tramo aplicado a una posición. `id_detalle_movimiento` determina los atributos almacenados del tramo. La posición, cantidad y cabecera son efectivas aunque, según la ruta, algunos de esos datos se obtengan por relación.

| Ruta | Candidata por subtipo | Datos que se obtienen de su origen |
|---|---|---|
| Despacho digital | `(asignacion, id_detalle_reserva)` | La cabecera desde el envío de B50 y la posición desde A37. |
| Recepción de compra | `(id_detalle_recepcion, id_posicion)` | La cabecera desde B16, identificado por B17. |
| Venta POS | `(id_partida_venta, id_posicion)` | La cabecera desde A23, identificado por A24. |
| Despacho de transferencia | `(id_movimiento, id_partida_transferencia, id_posicion)` | La transferencia desde B26 y B32, con validación de pertenencia. |
| Recepción o retorno de transferencia | `(id_movimiento, id_tramo_salida, id_posicion)` | La partida, variante y lote de origen desde el tramo que salió. |
| Devoluciones | `(id_movimiento, id_detalle_devolucion, id_posicion)`, con la FK de cliente o proveedor según ruta. | El acto desde B26 y la partida devuelta desde A47 o B46. |
| Ajuste, apertura o merma física | `id_movimiento` | La posición y cantidad desde el ajuste B30 y su procedencia. |
| Recuperación de pérdida | `(id_movimiento, id_posicion)` | La pérdida B44 desde B26. |
| Reversión simple | `id_tramo_original` | Cabecera inversa, posición y cantidad desde el tramo original y la unicidad de su reversión. |

**1FN.** Una fila representa un solo tramo, con cantidad positiva si se guarda explícitamente. **2FN.** En las rutas con cantidad almacenada, se propone un único total por combinación completa. Si algún subconjunto ya identifica el tramo, se debe reducir la candidata o justificar que se permiten varios tramos con ese subconjunto. Por ejemplo, si una devolución solo permite una posición por partida y acto, la candidata ya no necesita el campo de posición.

**3FN y FNBC.** En despacho, la asignación determina la cabecera y el detalle de reserva determina la posición, bajo las reglas de CU-01. En recepción y POS, la partida de origen determina la cabecera original. Se excluyen esas referencias del tramo cuando se deducen unívocamente. Para reversiones se excluyen cabecera, posición y cantidad porque el tramo original los determina bajo la regla de una reversión total por acto. En las rutas con cabecera directa, el diseño admite varios actos legítimos por partida o tramo. La partida o tramo por sí solos no identifican una cabecera de devolución o transferencia posterior. Queda pendiente validar ese supuesto, las candidatas mínimas y los atributos definitivos antes de declarar FNBC global.

## Escenarios que no se resuelven con normalización

| Verificación prevista | Qué debe comprobarse |
|---|---|
| Una posición con lote y otra sin lote para el mismo SKU | La política de control de lotes decide si pueden coexistir. |
| Un detalle derivado identifica una cabecera inexistente o de tipo incompatible | La confirmación completa se rechaza. |
| Una transferencia intenta consumir el mismo tramo de salida dos veces | Recepción, retorno y pérdida se coordinan y respetan lo pendiente. |
| La suma de tramos no explica la cantidad que debe aplicarse | La confirmación se rechaza sin cambiar el libro. |
| Se construye una reversión incompleta o repetida | La confirmación mantiene una sola reversión total y preserva todos los tramos originales. |

## Reglas resueltas en el borrador

| Decisión | Criterio de aceptación |
|---|---|
| Lote obligatorio según A12. | Se rechaza una posición sin lote para un SKU marcado y una posición con lote para un SKU sin control. La posición con lote obtiene su SKU desde B25. |
| Clase B26 derivada y etapa de transferencia almacenada. | La misma transferencia puede tener un despacho, una recepción y un retorno. Cada acto conserva su etapa. Una recepción de compra obtiene su clase de la referencia B16. |
| Recepción de compra y POS con varias posiciones por partida. | Dos tramos de la misma partida en posiciones distintas son válidos. Con la misma posición se consolidan. El par es necesario en cada ruta. |
| Despacho digital con varias reservas por asignación. | Una asignación puede consumir varias reservas. Una reserva también puede distribuirse entre varios paquetes. Se necesita el par asignación–detalle de reserva. |
| Transferencias y devoluciones con varios orígenes y posiciones por acto. | Un acto puede distribuir una partida o tramo entre posiciones y aplicar varias partidas o tramos en una posición. Una misma línea o tramo puede aparecer en varios actos parciales. Cada componente es necesario para la candidata del tramo. |
| Recuperación con distribución en varias posiciones. | Un acto puede ingresar en varias posiciones. Una posición puede recibir varios actos. El par identifica el tramo consolidado. |
| Ajuste y reversión simple con clave de un solo atributo por ruta. | Un B26 de ajuste identifica su único tramo. Un tramo original identifica como máximo su tramo inverso. |

**Resultado.** Se fijaron los supuestos del borrador para las tres tablas y se actualizaron sus fichas. El análisis de claves mínimas solo vale mientras se permitan las distribuciones y los actos parciales descritos. Falta validar estas reglas con el equipo y verificarlas en ambos gestores tras aprobar el diseño.
