# Períodos contables y transferencias parciales

Propuestas de Fundamentos de Base de Datos para completar los cruces abiertos del [diccionario operativo](ER-DICCIONARIO-OPERATIVO.md) y del [CU-04](CASO-TRANSFERENCIA.md). Se mantienen los IDs y las asignaciones del inventario maestro.

Convenciones de las fichas. Los campos son obligatorios y carecen de valores por defecto salvo indicación. Los identificadores y los ordinales se proponen positivos. Los tipos se indican en el orden SQL Server / PostgreSQL. La generación de identificadores queda para el diseño físico.

## C24 — periodos_contables

Integrante asignado 3. Un período controla qué fechas pueden recibir movimientos contables. Se propone un calendario único para SIGED, con períodos que no se superponen y cierre por período. Cada póliza tiene exactamente un período aplicable para contabilizarse. Un período puede abarcar cero o más pólizas.

| Atributo | Dominio lógico y tipos físicos | Restricción |
|---|---|---|
| id_periodo | Identificador, BIGINT / BIGINT | PK. |
| fecha_inicio | Primer día incluido, DATE / DATE | UNIQUE en el calendario único. Candidata de negocio. |
| fecha_fin_exclusiva | Primer día fuera del período, DATE / DATE | CHECK de que sea posterior al inicio. Candidata por la regla de intervalos válidos sin solapamiento. |
| estado | Abierto o cerrado, CHAR(1) / CHAR(1) | CHECK de dominio A/C. |

**Propuesta para C22.** Con un solo calendario, conservar la fecha contable en la póliza y obtener su período buscando `inicio ≤ fecha_contable < fin_exclusivo`. Guardar también la FK del período en C22 repetiría un dato determinado por la fecha. En este diseño la relación es conceptual y la pertenencia se valida al contabilizar. Se debe resolver exactamente un período abierto, coordinar el registro con su cierre y proteger los límites de los intervalos que ya contienen pólizas contabilizadas. También debe impedirse que los cambios de calendario creen solapamientos bajo concurrencia. Si el alcance requiere varios calendarios, el discriminante que seleccione el calendario deberá formar parte del diseño antes de retirar la FK propuesta en C22.

**1FN a FNBC.** Cada campo representa un valor individual. Las tres candidatas del calendario único, `id_periodo`, `fecha_inicio` y `fecha_fin_exclusiva`, son simples y determinan la fila. La ficha admite períodos de duraciones distintas y órdenes de cierre que dependen de la operación contable. Bajo estas reglas no se identificaron determinantes no clave. Un cierre siempre valida el estado del período dentro de la transacción que lo actualiza.

## B31 — transferencias_inventario

Integrante asignado 2. Registra la solicitud de traslado entre dos almacenes. Cada transferencia identifica exactamente un almacén de origen y uno de destino. Un almacén puede participar en múltiples transferencias en cualquiera de los dos roles. Una transferencia preparada puede tener cero partidas. La autorización exige una o más.

| Atributo | Dominio lógico y tipos físicos | Restricción |
|---|---|---|
| id_transferencia | Identificador, BIGINT / BIGINT | PK y candidata. |
| id_almacen_origen | Identificador de almacén, BIGINT / BIGINT | FK a B21. |
| id_almacen_destino | Identificador de almacén, BIGINT / BIGINT | FK a B21. CHECK de origen distinto de destino. |
| solicitada_en | Instante, DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE | Convención UTC. |

**1FN a FNBC.** Los campos son individuales. La única candidata identificada es simple y determina el par de almacenes y el instante. Los almacenes pueden participar en distintos pares en operaciones distintas. El avance de entrega puede calcularse por partidas y movimientos. Los estados administrativos de autorización y cancelación quedan pendientes de la política de transferencia.

## B32 — detalles_transferencia

Integrante asignado 2. Una fila ordena trasladar una cantidad de un SKU. Cada fila corresponde a una transferencia B31 y a una variante A12. Una partida puede originar varias fracciones de despacho.

| Atributo | Dominio lógico y tipos físicos | Restricción |
|---|---|---|
| id_partida_transferencia | Identificador de línea, BIGINT / BIGINT | PK. |
| id_transferencia | Identificador de transferencia, BIGINT / BIGINT | FK a B31. Parte de la candidata compuesta. |
| numero_linea | Ordinal positivo, INTEGER / INTEGER | UNIQUE con id_transferencia. |
| id_variante | Identificador de SKU, BIGINT / BIGINT | FK a A12. |
| cantidad_solicitada | Unidades enteras positivas, INTEGER / INTEGER | CHECK positivo. |

**1FN a FNBC.** Cada fila contiene una sola variante y cantidad. Las candidatas `id_partida_transferencia` y `(id_transferencia, numero_linea)` determinan la fila. Un ordinal se repite entre transferencias y cada transferencia tiene varias líneas, por lo que cada parte de la candidata compuesta puede repetirse. Bajo el grano propuesto, la variante no determina el total solicitado. Si se decide permitir una sola línea por variante en la transferencia, deberá agregarse como candidata `(id_transferencia, id_variante)`.

## Procedencia de la salida y de la recepción

| Acto | Referencias propuestas | Regla de contabilización |
|---|---|---|
| Confirmación de despacho o recepción | B26 registra etapa y una referencia de confirmación única dentro del canal de traslado. | Una solicitud repetida conserva su referencia. Una nueva fracción legítima tiene otra referencia. |
| Tramo de salida | B27 referencia B26, B24 de origen y B32. | La posición pertenece al almacén de origen y contiene la misma variante. Los tramos del acto y sus acumulados respetan el saldo y la cantidad solicitada. |
| Tramo de recepción | B27 referencia B26, B24 de destino y la fila B27 de salida que se está recibiendo. | La partida se obtiene desde el tramo de salida. La posición pertenece al destino y coincide en SKU y, si aplica, lote. Varias recepciones pueden referenciar la misma salida. |

Se propone que una cabecera agrupe actos de una sola transferencia y etapa. La transferencia se puede consultar desde B32 o, para recepción, desde el tramo que sale. Si también se guarda en B26, debe garantizarse que todos los tramos pertenezcan a esa transferencia. Para obtener una clave de negocio, se propone consolidar por acto, partida y posición en los tramos de salida, y por acto, tramo de salida y posición en los de recepción. Estas son candidatas condicionadas a que dentro de una confirmación se registre un único total por combinación. No se guardaría B32 otra vez en un tramo de recepción, ya que su referencia al tramo de salida lo determina. Cualquier resolución de pérdida o retorno debe consumir la fracción en tránsito con un origen trazable. Su mecanismo queda pendiente.

## Escenarios de revisión

| Escenario | Resultado esperado |
|---|---|
| Una póliza tiene fecha en el primer día del mes siguiente. | Se vincula al nuevo período si está abierto. El límite exclusivo evita asignarla al anterior. |
| Dos operadores intentan crear períodos superpuestos. | La validación concurrente permite conservar un solo calendario sin solapamiento. |
| Una póliza y el cierre llegan al mismo período. | Se coordina el orden. Si el cierre se confirma primero, se rechaza la contabilización. |
| Un despacho de seis se recibe en dos confirmaciones de cuatro y dos. | Ambas recepciones se asocian al tramo original. Se registra un total de seis y el tránsito queda en cero. |
| La primera recepción de cuatro se reenvía y luego llega una recepción nueva de dos. | El reenvío conserva el resultado previo. La segunda confirmación legítima añade dos. |
| Quedan dos en tránsito e intentan recibirse dos y dos simultáneamente. | Solo una confirmación puede consumir ese remanente. |

Se verificaron las referencias con el inventario. Los ejemplos son escenarios documentales. Quedan pendientes validar el calendario único, el alcance de la merma en tránsito y la integración de las rutas de transferencia en las fichas B26–B27.
