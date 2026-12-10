# E-R integrado y diccionario operativo

Vista de trabajo de los casos CU-08, CU-12 y CU-20. El [borrador relacional](DISENO-RELACIONAL-OPERATIVO.md) conserva las reglas detalladas. La vista reúne propuestas para revisión y cubre los cruces de estos tres casos.

## E-R de los cruces operativos

```mermaid
erDiagram
    A21 ||--o{ A22 : aloja
    A22 o|--o{ A23 : registra_venta_pos
    A23 ||--o{ A24 : desglosa
    A23 ||--o{ A25 : recibe_pago
    A12 o|--o{ A24 : identifica_variante_pos
    A01 o|--o{ A23 : identifica_cliente_pos
    A33 o|--o| A23 : origina_venta_digital
    A34 o|--o| A24 : origina_partida_digital
    A23 o|--o| B26 : origina_salida_pos
    A24 o|--o{ B27 : origina_tramo_pos
    B24 o|--o{ B27 : posicion_directa
    B01 ||--o{ B13 : surte_revision
    B13 ||--o{ B14 : detalla_revision
    A12 o|--o{ B14 : identifica_variante_directa
    B12 o|--o{ B14 : origina_partida
    B13 ||--o{ B15 : recibe_decision
    C46 o|..o{ B13 : aplica_por_vigencia
    C45 ||--o{ C46 : conserva_version
    C31 o|--o{ C46 : publica_edicion
    C31 ||--o{ B15 : registra_decision
    B13 ||--o{ B16 : recibe_entrega
    B16 ||--o{ B17 : desglosa_recepcion
    B16 o|--o| B26 : origina_entrada_compra
    B14 ||--o{ B17 : recibe_parcialmente
    B19 ||--o{ B18 : contiene_renglones
    B19 o|--o| C27 : origina_obligacion_de_factura
    B19 o|--o| C28 : respalda_derecho_por_credito_excedente
    B18 o|--o{ B20 : origina_aplicacion
    B18 o|--o{ B18 : corrige_renglon
    B46 o|--o{ B18 : respalda_credito_por_devolucion
    C28 o|--o{ C26 : recibe_cobro_de_excedente
    B17 o|--o{ B20 : respalda_aplicacion
    B20 o|--o| B20 : revierte_aplicacion
    B16 o|--o{ B43 : presenta_incidencia_general
    B17 o|--o{ B43 : presenta_incidencia_de_partida
    B17 o|--o{ B27 : origina_entrada_compra
    C24 o|..o{ C22 : periodo_por_fecha
    C22 ||--o{ C23 : contiene_movimientos
    C21 ||--o{ C23 : recibe_imputacion
    A23 o|--o| C22 : origina_reconocimiento
    B19 o|--o| C22 : origina_reconocimiento
    C22 o|--o{ C22 : origina_reversion
```

Los mínimos cero permiten preparar operaciones y conservar registros que pertenecen a otros canales u orígenes. Al confirmar se exige al menos una partida para la venta y la orden emitida, y al menos dos movimientos para la póliza. La venta POS requiere una sesión. La recepción debe corresponder a la revisión emitida y a sus partidas. Las relaciones de B27 y C22 se condicionan por el tipo de operación. El detalle POS obtiene la cabecera B26 por A24 → A23, mientras que el detalle de compra la obtiene por B17 → B16.

## Convenciones del diccionario

Los tipos del cuadro son propuestas compatibles para SQL Server y PostgreSQL. Todos los campos listados son obligatorios y carecen de valor por defecto. La generación de identificadores se definirá en el diseño físico. En este tramo, los identificadores enteros y los números de línea se proponen positivos. La escala de importes y el alcance de moneda requieren revisión con Finanzas.

## A24 — detalles_venta

Integrante asignado 1. Registra una línea de venta y conserva la cantidad y el precio acordados para esa operación. Una línea pertenece a una venta y a una variante. Cada venta puede tener varias líneas, incluso de la misma variante cuando lo permita la política comercial.

| Atributo | Tipo lógico | SQL Server / PostgreSQL | Restricción |
|---|---|---|---|
| id_partida_venta | Identificador | BIGINT / BIGINT | PK. |
| id_venta | Identificador de venta | BIGINT / BIGINT | FK a A23. Parte de UNIQUE. |
| numero_linea | Ordinal positivo | INTEGER / INTEGER | Parte de UNIQUE con id_venta. |
| id_variante_pos | Variante de línea POS | BIGINT / BIGINT | FK a A12. Obligatoria en POS y nula para digital. |
| id_partida_pedido | Partida de origen de la línea digital | BIGINT / BIGINT | FK a A34. Obligatoria en digital y nula para POS. Única cuando tiene valor, bajo el alcance propuesto. |
| cantidad | Unidades enteras positivas | INTEGER / INTEGER | CHECK de cantidad positiva. Representa la cantidad reconocida en la venta. |
| precio_pos | Importe unitario reconocido en POS | DECIMAL(19,4) / NUMERIC(19,4) | Obligatorio en POS y nulo en digital. CHECK no negativo. |
| descuento_pos | Descuento monetario de la línea POS | DECIMAL(19,4) / NUMERIC(19,4) | Obligatorio en POS y nulo en digital. CHECK entre cero y cantidad por precio. |
| impuesto_pos | Impuesto simulado de la línea POS | DECIMAL(19,2) / NUMERIC(19,2) | Obligatorio en POS y nulo en digital. CHECK no negativo. |

Candidatas: `id_partida_venta` y `(id_venta, numero_linea)`. En digital, `id_partida_pedido` identifica también una única línea. Se exige exactamente una referencia entre variante POS y partida de pedido. El canal y la pertenencia de la partida al pedido se validan al confirmar. En digital se obtienen variante y condiciones monetarias desde A34. La [propuesta de importe y reembolso](DISENO-IMPORTE-PEDIDO.md) describe el cálculo y la asignación parcial.

## B13 — ordenes_compra

Integrante asignado 2. Registra una revisión de una orden para un proveedor. Una revisión pertenece a un proveedor. Puede tener varias decisiones B15 y, cuando esté emitida, varias recepciones B16.

| Atributo | Tipo lógico | SQL Server / PostgreSQL | Restricción |
|---|---|---|---|
| id_revision_orden | Identificador de revisión | BIGINT / BIGINT | PK. |
| folio_orden | Código estable de la orden lógica | VARCHAR(40) / VARCHAR(40) | Parte de UNIQUE. Alfabeto y equivalencia de comparación por definir. |
| numero_revision | Ordinal positivo | INTEGER / INTEGER | Parte de UNIQUE con folio_orden. |
| id_proveedor | Identificador de proveedor de esa revisión | BIGINT / BIGINT | FK a B01. |
| estado_revision | Código de estado de la revisión | VARCHAR(24) / VARCHAR(24) | CHECK de dominio una vez acordadas las transiciones. |
| id_preparador | Usuario que prepara la revisión | BIGINT / BIGINT | FK a C31. Obligatorio. |
| presentada_en | Instante en que se presenta | DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE | Nulo durante el borrador previo a la presentación. Convención UTC. |

Candidatas: `id_revision_orden` y `(folio_orden, numero_revision)`. La regla propuesta permite cambiar el proveedor al preparar una nueva revisión, por lo que el folio por sí solo no determina el proveedor. Si el negocio fija el proveedor para toda la orden lógica, deberá revisarse esa dependencia. Las revisiones presentadas identifican la [versión aplicable de la política](DISENO-APROBACIONES-COMPRAS.md#versión-de-la-política-aplicada) por vigencia y el nivel por sus partidas B14. El enlace C46–B13 dibujado es derivado. La edición y el nivel quedan fuera de los atributos almacenados de B13. La unicidad por folio de la revisión emitida aplica al subconjunto acordado. Queda pendiente cómo se modifica o sustituye formalmente una orden ya emitida.

## B14 — detalles_orden_compra

Integrante asignado 2. Registra una línea de la revisión de compra. Cada línea pertenece a B13 y a una variante A12. Puede tener varias recepciones parciales B17.

| Atributo | Tipo lógico | SQL Server / PostgreSQL | Restricción |
|---|---|---|---|
| id_partida_orden | Identificador de partida | BIGINT / BIGINT | PK. |
| id_revision_orden | Identificador de revisión | BIGINT / BIGINT | FK a B13. Parte de UNIQUE. |
| numero_linea | Ordinal positivo | INTEGER / INTEGER | Parte de UNIQUE con id_revision_orden. |
| id_variante_directa | Variante de una compra sin solicitud | BIGINT / BIGINT | FK a A12. Opcional. |
| id_partida_solicitud | Partida de solicitud que origina la línea | BIGINT / BIGINT | FK a B12. Opcional. |
| cantidad_autorizada | Unidades enteras positivas | INTEGER / INTEGER | CHECK de cantidad positiva. |
| costo_unitario | Costo de esa línea | DECIMAL(19,4) / NUMERIC(19,4) | CHECK de importe no negativo. |

Candidatas: `id_partida_orden` y `(id_revision_orden, numero_linea)`. El borrador exige exactamente una de las dos referencias de SKU. Cuando existe solicitud, la variante se obtiene desde B12. La ruta directa identifica la variante por FK a A12. Se debe confirmar si se permite sustituir el SKU o consolidar solicitudes. El costo corresponde a las condiciones de la línea. Si la revisión fija un único costo por variante, se debe revisar esa dependencia antes de cerrar FNBC.

## C23 — movimientos_poliza

Integrante asignado 3. Registra un cargo o abono de una póliza en una cuenta. Cada línea pertenece a una póliza y una cuenta. Una cuenta puede aparecer en varias líneas y pólizas.

| Atributo | Tipo lógico | SQL Server / PostgreSQL | Restricción |
|---|---|---|---|
| id_movimiento_poliza | Identificador de línea contable | BIGINT / BIGINT | PK. |
| id_poliza | Identificador de póliza | BIGINT / BIGINT | FK a C22. Parte de UNIQUE. |
| numero_linea | Ordinal positivo | INTEGER / INTEGER | Parte de UNIQUE con id_poliza. |
| id_cuenta_contable | Identificador de cuenta | BIGINT / BIGINT | FK a C21. |
| lado | Cargo o abono | CHAR(1) / CHAR(1) | CHECK de dominio propuesto C/A. |
| importe | Importe positivo en el lado indicado | DECIMAL(19,4) / NUMERIC(19,4) | CHECK de importe positivo. |

Candidatas: `id_movimiento_poliza` y `(id_poliza, numero_linea)`. Cada una determina la fila. El lado depende del asiento realizado y puede variar para una misma cuenta. La fecha y el período se consultan desde C22. El balance se valida al contabilizar y se coordina con el cierre de C24.

## Revisión de 1FN a FNBC

| Ficha | 1FN | 2FN | 3FN y FNBC para el subconjunto |
|---|---|---|---|
| A24 | Cada línea tiene valores individuales. | Venta y ordinal juntos determinan sus datos. El precio y la cantidad dependen de la línea. | Bajo las reglas descritas, el precio histórico no queda determinado por la variante y las dependencias identificadas tienen como determinantes las candidatas. |
| B13 | Folio, revisión, proveedor y estado se registran individualmente. | Folio y revisión juntos determinan el estado y proveedor de esa revisión. | Las dependencias identificadas tienen como determinantes las candidatas si el proveedor puede cambiar por revisión. |
| B14 | Una línea contiene un SKU y cantidades individuales. | Revisión y ordinal identifican los datos pactados de la línea. | Sujeto a comprobar las reglas de costo. Si una candidata identifica la línea y ningún otro determinante fija el costo, las dependencias identificadas cumplen FNBC. |
| C23 | Lado e importe se registran como valores individuales. | Póliza y ordinal juntos determinan cuenta, lado e importe. | La naturaleza de una cuenta no fija el lado de todos sus movimientos. Las dependencias identificadas tienen como determinantes las candidatas. |

## B15 — aprobaciones_compra

Integrante asignado 2. Registra una decisión sobre una revisión exacta de compra. Cada decisión corresponde a una revisión B13 y a un usuario C31. Una revisión puede recibir varias decisiones conforme a los niveles acordados.

| Atributo | Tipo lógico | SQL Server / PostgreSQL | Restricción |
|---|---|---|---|
| id_aprobacion | Identificador | BIGINT / BIGINT | PK. |
| id_revision_orden | Identificador de revisión | BIGINT / BIGINT | FK a B13. Parte de la candidata compuesta. |
| nivel_aprobacion | Nivel de la decisión | SMALLINT / SMALLINT | CHECK 1 o 2. UNIQUE con id_revision_orden bajo la política provisional. |
| id_aprobador | Usuario que emitió la decisión | BIGINT / BIGINT | FK a C31. |
| decision | Aprobada o rechazada | CHAR(1) / CHAR(1) | CHECK de dominio A/R. |
| decidida_en | Instante de la decisión | DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE | Convención UTC. |

Candidatas propuestas: `id_aprobacion` y, bajo la [política provisional](DISENO-APROBACIONES-COMPRAS.md#regla-provisional-para-el-diccionario), `(id_revision_orden, nivel_aprobacion)`. El nivel ya expresa el orden y distingue la decisión dentro de la revisión. Cada candidata determina los demás atributos. Los campos son individuales (1FN). El nivel puede repetirse entre revisiones y la revisión admite hasta dos niveles, por lo que el par completo determina los datos de la decisión (2FN). Bajo el grano propuesto, las dependencias identificadas tienen como determinantes las candidatas (3FN y FNBC de este subconjunto). El máximo de niveles, su orden y los permisos se validan al decidir. Para emitir se vuelve a comprobar la vigencia y el permiso de cada aprobador exigido.

## B26 — movimientos_inventario

Integrante asignado 2. Registra un acto de contabilización. Un movimiento publicado agrupa uno o más tramos B27. Para este subconjunto, la cabecera distingue una salida digital, una entrada por compra o una salida POS. Los demás orígenes se especificarán con sus casos.

| Atributo | Tipo lógico | SQL Server / PostgreSQL | Restricción |
|---|---|---|---|
| id_movimiento | Identificador del acto | BIGINT / BIGINT | PK. |
| contabilizado_en | Instante de registro | DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE | Convención UTC. |
| id_envio | Identificador de envío | BIGINT / BIGINT | FK a B33. Nullable fuera de la salida digital. Único para la salida original de ese envío. |
| id_recepcion | Identificador de recepción | BIGINT / BIGINT | FK a B16. Nullable fuera de la entrada de compra. Único para la entrada original de esa recepción. |
| id_venta | Identificador de venta | BIGINT / BIGINT | FK a A23. Nullable fuera de la salida POS. Único para la salida original de esa venta. |
| id_transferencia | Identificador de transferencia | BIGINT / BIGINT | FK a B31. Obligatorio para despacho, recepción o retorno de transferencia. Nulo fuera de esas rutas. |
| etapa_transferencia | Etapa de la confirmación de traslado | VARCHAR(24) / VARCHAR(24) | Obligatoria con id_transferencia y nula fuera de esa ruta. Dominio propuesto DESPACHO, RECEPCION y RETORNO. |
| id_devolucion_cliente | Devolución de venta | BIGINT / BIGINT | FK a A46. Obligatorio para ingreso por devolución de cliente. |
| id_devolucion_proveedor | Devolución al proveedor | BIGINT / BIGINT | FK a B45. Obligatorio para salida por devolución al proveedor. |
| id_ajuste | Ajuste autorizado de inventario | BIGINT / BIGINT | FK a B30. Obligatorio y UNIQUE para ajuste original, apertura y merma física que usa esa ruta. |
| id_merma_recuperada | Pérdida en tránsito de origen | BIGINT / BIGINT | FK a B44. Obligatorio para ingreso por recuperación. |
| id_movimiento_original | Movimiento objeto de reversión simple | BIGINT / BIGINT | FK a B26. Obligatorio y UNIQUE al revertir. Debe identificar un acto confirmado de un tipo habilitado. |
| referencia_confirmacion | Identificador estable de la solicitud | VARCHAR(64) / VARCHAR(64) | Obligatorio para transferencia, devolución y recuperación. UNIQUE por el origen específico y la referencia. Dominio y comparación por acordar. |

El CHECK exige exactamente una FK de origen y condiciona etapa y referencia a su ruta. La clase de movimiento se obtiene de la referencia que tiene valor. En ajuste se obtiene además la clase y el signo desde la autorización. En transferencia se conserva la etapa porque B31 puede originar etapas distintas. Las candidatas condicionales simples son envío, recepción, venta POS, ajuste y movimiento original. Las candidatas condicionales compuestas reúnen transferencia, devolución o pérdida de origen con su referencia de confirmación. Una referencia se puede repetir entre orígenes y solo identifica un acto en conjunto con su origen.

## B27 — detalles_movimiento_inventario

Integrante asignado 2. Registra la cantidad de un tramo aplicado a una posición. La cabecera y la posición se recuperan por la ruta que corresponda. Se usa la [propuesta del libro de inventario](DISENO-LIBRO-INVENTARIO.md) y se añade la ruta POS como candidata de integración.

| Atributo | Tipo lógico | SQL Server / PostgreSQL | Restricción |
|---|---|---|---|
| id_detalle_movimiento | Identificador de tramo | BIGINT / BIGINT | PK. |
| cantidad | Unidades enteras positivas | INTEGER / INTEGER | CHECK positivo cuando se almacena. Nulo en ajuste, apertura, merma física y reversión simple, cuya cantidad se deriva. |
| asignacion | Identificador de línea de paquete | BIGINT / BIGINT | FK a B50.id. Nullable fuera de despacho digital. |
| id_detalle_reserva | Identificador de reserva de una partida y posición | BIGINT / BIGINT | FK a A37. Nullable fuera de despacho digital. |
| id_detalle_recepcion | Identificador de partida recibida | BIGINT / BIGINT | FK a B17. Nullable fuera de recepción de compra. |
| id_partida_venta | Identificador de partida vendida | BIGINT / BIGINT | FK a A24. Nullable fuera de la ruta POS propuesta. |
| id_movimiento | Identificador de la cabecera directa | BIGINT / BIGINT | FK a B26. Nullable cuando la cabecera se deriva por el origen. |
| id_posicion | Identificador de la posición directa | BIGINT / BIGINT | FK a B24. Nullable en la ruta digital, cuya posición se obtiene desde A37. |
| id_partida_transferencia | Identificador de partida solicitada | BIGINT / BIGINT | FK a B32. Obligatorio para salida de transferencia y nulo en las otras rutas. |
| id_tramo_salida | Identificador del tramo que abrió tránsito | BIGINT / BIGINT | FK a B27. Obligatorio para recepción y retorno de transferencia y nulo en las otras rutas. |
| id_detalle_devolucion_cliente | Partida devuelta por el cliente | BIGINT / BIGINT | FK a A47. Obligatorio para su ingreso y nulo en las otras rutas. |
| id_detalle_devolucion_proveedor | Partida devuelta al proveedor | BIGINT / BIGINT | FK a B46. Obligatorio para su salida y nulo en las otras rutas. |
| id_tramo_original | Tramo compensado por reversión simple | BIGINT / BIGINT | FK a B27. Obligatorio y UNIQUE por tramo original en esta ruta. |

| Ruta | Referencias obligatorias | Candidata condicional propuesta |
|---|---|---|
| Despacho digital | Asignación y detalle de reserva. | `(asignacion, id_detalle_reserva)` |
| Recepción de compra | Partida recibida y posición. | `(id_detalle_recepcion, id_posicion)` |
| Salida POS | Partida vendida y posición. | `(id_partida_venta, id_posicion)` |
| Salida de transferencia | Cabecera, partida y posición de origen. | `(id_movimiento, id_partida_transferencia, id_posicion)` |
| Recepción o retorno de transferencia | Cabecera, tramo de salida y posición receptora. | `(id_movimiento, id_tramo_salida, id_posicion)` |
| Devolución de cliente | Cabecera, partida A47 y posición receptora. | `(id_movimiento, id_detalle_devolucion_cliente, id_posicion)` |
| Devolución al proveedor | Cabecera, partida B46 y posición de salida. | `(id_movimiento, id_detalle_devolucion_proveedor, id_posicion)` |
| Ajuste, apertura o merma física | Cabecera que identifica un B30. Posición y cantidad se obtienen del ajuste y su procedencia. | `id_movimiento` para un único tramo de esa cabecera. |
| Recuperación de pérdida | Cabecera que identifica B44 y posición receptora. | `(id_movimiento, id_posicion)` |
| Reversión simple | Solo el tramo original. La cabecera inversa se obtiene desde la cabecera original y su única reversión. La posición y cantidad se obtienen del tramo. | `id_tramo_original`, único para reversión total. |

El CHECK admite un solo conjunto completo de referencias y deja nulos los campos inaplicables. Cuando el tipo se obtiene de B26, la operación debe comprobar que las referencias corresponden a ese tipo, ya que un CHECK de fila no consulta la cabecera. Las candidatas condicionales identifican un tramo o el total de una combinación. Los atributos son individuales (1FN). En las candidatas compuestas se verifica si algún subconjunto determina otro atributo almacenado (2FN). En recuperación, la cantidad asignada a una posición depende del acto y la posición. Las columnas derivadas se excluyen cuando el grano las determina. En reversión simple se deriva la cabecera, la posición y la cantidad desde el tramo original. La FNBC global queda pendiente de validar las dependencias entre subtipos.

Las confirmaciones verifican existencia de la cabecera efectiva, compatibilidad de origen y posición, cantidades y saldo. La reversión simple confirma todos sus tramos juntos y valida que pertenezcan al movimiento original. La [matriz correctiva](DISENO-LIBRO-INVENTARIO.md#matriz-de-devoluciones-ajustes-y-correcciones) conserva el detalle de los efectos por ruta.

Para las rutas de cantidad directa se admite distribuir una partida, tramo o acto entre varias posiciones cuando corresponde. En una misma combinación se consolida un solo tramo. Así, quitar posición permitiría que dos tramos válidos compartieran la supuesta clave. En transferencias y devoluciones, quitar el identificador de partida o tramo permitiría confundir distintos orígenes que se aplican a la misma posición. Quitar la cabecera impediría distinguir actos parciales sucesivos del mismo origen. Ajuste y reversión conservan sus candidatas simples. Los escenarios e hipótesis por ruta se registran en la [revisión de normalización](REVISION-NORMALIZACION-INVENTARIO.md#reglas-resueltas-en-el-borrador).

## C22 — polizas_contables

Integrante asignado 3. Identifica un asiento contable. Cada póliza pertenece a un período C24. Puede prepararse con cero movimientos C23 y debe contener al menos dos al contabilizar. El origen y el tipo deben ser coherentes.

| Atributo | Tipo lógico | SQL Server / PostgreSQL | Restricción |
|---|---|---|---|
| id_poliza | Identificador | BIGINT / BIGINT | PK. |
| fecha_contable | Fecha imputada | DATE / DATE | Debe caer dentro del período. |
| tipo_origen | Acto contable registrado | VARCHAR(24) / VARCHAR(24) | CHECK de dominio para asiento manual, reconocimiento o reversión, según tipos aprobados. |
| concepto | Justificación o concepto del asiento | NVARCHAR(250) / VARCHAR(250) | Texto obligatorio. Acordar la equivalencia de longitud Unicode y el criterio de contenido. |
| id_venta | Venta de origen | BIGINT / BIGINT | FK a A23. Nullable fuera del reconocimiento de venta. |
| id_factura_proveedor | Factura de origen | BIGINT / BIGINT | FK a B19. Nullable fuera del reconocimiento de compra. |
| id_poliza_original | Asiento que se revierte | BIGINT / BIGINT | FK a C22. Nullable fuera de reversión. El origen debe estar contabilizado y ser distinto de la nueva póliza. |
| estado | Estado del asiento | VARCHAR(24) / VARCHAR(24) | CHECK de dominio una vez acordadas las transiciones. |

La PK determina la póliza. Los reconocimientos originales de venta y factura admiten una única póliza por origen en sus respectivos subconjuntos. Un CHECK exige un origen verificable según el tipo y permite cero FK de origen para el asiento manual justificado. Los atributos se almacenan como valores individuales (1FN) y las claves identificadas del subconjunto son simples (2FN). Con el calendario único propuesto, C24 se obtiene por fecha contable y su identificador queda fuera de los atributos almacenados. La relación del E-R es derivada. Al contabilizar se exige exactamente un período abierto y se coordina el cierre con el balance de C23 en la misma transacción. Si Finanzas confirma varios calendarios, se debe identificar el ámbito que determina el período antes de cerrar 3FN y FNBC.

## C45 — documentos_corporativos

Integrante asignado 3. Identifica un documento corporativo a través de sus ediciones. Para compras se propone un único documento que representa la política de aprobación. Cada documento puede tener 0..N versiones C46 y cada versión tiene un documento.

| Atributo | Dominio lógico | SQL Server / PostgreSQL | Restricción |
|---|---|---|---|
| id_documento | Identificador positivo | BIGINT / BIGINT | PK. Obligatorio. |
| codigo_documento | Código corporativo estable | VARCHAR(40) / VARCHAR(40) | UNIQUE. Obligatorio. Definir alfabeto y comparación equivalentes. |
| titulo | Nombre general del documento | NVARCHAR(200) / VARCHAR(200) | Obligatorio. Acordar longitud Unicode equivalente. |
| clase_documento | Clase documental | VARCHAR(24) / VARCHAR(24) | Obligatorio. Dominio pendiente del catálogo completo. |

Candidatas propuestas: `id_documento` y `codigo_documento`. La clase identifica una familia, cuyos documentos pueden tener distintos títulos. Para compras se usará el código estable de la política, con verificación de clase al referenciarla. El título general pertenece al documento. Los cambios que deban conservarse tal como se publicaron pertenecen al contenido de la edición.

**1FN a FNBC.** Los atributos contienen valores individuales. Las dos candidatas son simples. Bajo el grano propuesto, sus dependencias determinan título, código y clase sin dependencias transitivas identificadas. Si se decide que solo existe un documento por clase, la clase se revisará como candidata adicional. Los campos carecen de valor por defecto en esta propuesta.

## C46 — versiones_documento

Integrante asignado 3. Conserva una edición de un documento. Una edición publicada de la política de compras puede aplicarse a 0..N revisiones B13. Cada revisión presentada se vincula con una sola edición y la conserva en su historial.

| Atributo | Dominio lógico | SQL Server / PostgreSQL | Nulabilidad y restricción |
|---|---|---|---|
| id_version_documento | Identificador positivo de edición | BIGINT / BIGINT | Obligatorio, PK. |
| id_documento | Documento al que pertenece | BIGINT / BIGINT | Obligatorio, FK a C45. Parte de UNIQUE. |
| numero_version | Ordinal positivo dentro del documento | INTEGER / INTEGER | Obligatorio, UNIQUE con id_documento. |
| id_publicador | Usuario que ejecutó la publicación | BIGINT / BIGINT | FK a C31. Nulo en borrador y obligatorio al publicar. |
| publicada_en | Instante de publicación en UTC | DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE | Nulo en borrador. |
| vigente_desde | Instante inicial de aplicación en UTC | DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE | Obligatorio para una política publicada. Cuando exista, debe ser igual o posterior a publicada_en. UNIQUE por documento e inicio de vigencia en el subconjunto publicado de políticas. |
| moneda_umbral | Código de moneda | CHAR(3) / CHAR(3) | Obligatorio para una política publicada. Para la primera regla se propone MXN. |
| umbral_segundo_nivel | Importe decimal positivo | DECIMAL(19,4) / NUMERIC(19,4) | Obligatorio para una política publicada. CHECK positivo cuando exista. |
| codigo_formula | Código estable de una fórmula versionada | VARCHAR(40) / VARCHAR(40) | Obligatorio para una política publicada. Debe corresponder a una fórmula reconocida y preservada. |

Los campos carecen de valor por defecto. El publicador y el instante se registran juntos. La FK identifica al usuario y la publicación verifica que tenga permiso para esa operación. Cada usuario puede publicar 0..N ediciones. Un usuario dado de baja conserva su vínculo histórico. Para documentos ajenos a la política de compras, los tres atributos de cálculo quedan nulos. La pertenencia al tipo de documento se verifica desde C45 al publicar. En una política, la publicación exige el conjunto completo de cálculo y vigencia. Los atributos estructurados son la fuente del cálculo.

**Cálculo propuesto.** El código de fórmula identifica una definición inmutable que incluye la comparación. La primera definición suma cantidad por costo unitario neto antes de impuestos en la moneda de la edición y aplica el segundo nivel si el resultado decimal alcanza o supera el umbral. La edición de demostración usa MXN y el alcance inicial acepta órdenes en esa moneda. No se propone conversión. El código identifica la operación aritmética, la comparación y la regla de redondeo. Como propuesta para ambos gestores, multiplicar cantidad entera por costo de escala cuatro y sumar conservando esa escala, con revisión de límites de precisión y desbordamiento en el diseño físico. Una fórmula que cambie su lógica recibe otro código, y el significado de los códigos usados se conserva.

**Claves y 1FN a FNBC.** Las candidatas generales son `id_version_documento` y `(id_documento, numero_version)`. En el subconjunto de políticas publicadas, `(id_documento, vigente_desde)` identifica también la edición bajo la unicidad propuesta. Cada campo representa un valor individual (1FN). El número de versión y el inicio de vigencia pueden repetirse entre documentos. Documento, número o fecha por separado pueden identificar varias ediciones, por lo que los datos dependen de la combinación completa (2FN). El código de fórmula no determina por sí mismo el umbral ni la moneda, que son entradas de la edición. Bajo estas reglas, las dependencias identificadas tienen como determinantes las candidatas y se mantiene una justificación preliminar de 3FN y FNBC para este tramo. Queda por revisar el resto de las clases documentales.

**Aplicación a B13.** Al presentar, verificar que el instante oficial tenga una edición aplicable. Se coordinan publicación y presentación para preservar el historial. La edición se obtiene desde el instante de B13 al consultar o emitir. Los datos de cálculo de la edición publicada y las partidas presentadas quedan protegidos. La demostración de FNBC del tramo supone una política general y la conservación de su historial.

## B18 — partidas_factura_proveedor

Integrante asignado 2. Identifica un renglón de mercancía facturada. PK `id_partida_factura` y FK obligatoria `id_factura_proveedor` a B19, ambas BIGINT en los dos gestores. `numero_linea` es INTEGER positivo y UNIQUE junto con la factura. `cantidad_facturada` es INTEGER positivo. `precio_unitario_neto` es DECIMAL(19,4) en SQL Server y NUMERIC(19,4) en PostgreSQL, con CHECK no negativo. Los campos del tramo son obligatorios y carecen de valor por defecto. Una factura puede tener varias líneas. Cada candidata determina cantidad y precio, y ninguno de los componentes de la clave compuesta los determina por sí solo. Estos valores individuales y sus dependencias sustentan 1FN a FNBC en el subconjunto. La identificación documental de la variante y las reglas monetarias quedan por cerrar.

## B20 — conciliaciones_factura_compra

Integrante asignado 2. Una fila registra un acto confirmado de aplicación o reversión según el [diseño de correcciones](DISENO-CUENTAS-POR-PAGAR.md#correcciones-de-cantidad-e-historial-de-b20). Se propone PK `id_acto_conciliacion` BIGINT y candidata `referencia_acto` VARCHAR(64) UNIQUE en ambos gestores. El tipo de acto, el instante UTC y la FK a C31 para el autor son obligatorios. Se acuerdan el dominio del tipo y la comparación de referencias.

| Ruta | Atributos obligatorios específicos y restricciones |
|---|---|
| Aplicación | FKs BIGINT `id_partida_factura` a B18 e `id_detalle_recepcion` a B17, y `cantidad_aplicada` INTEGER con CHECK positivo. Un mismo par puede tener varios actos. |
| Reversión | FK BIGINT `id_aplicacion_original` a B20 y motivo obligatorio. UNIQUE condicional para una reversión por aplicación. Se obtiene la cantidad y los dos padres desde la aplicación original. |

Los atributos de la otra ruta quedan nulos y los campos carecen de valores por defecto. Se propone una FK BIGINT opcional a la línea correctiva B18 cuando el acto forme parte de una nota de crédito por cantidad después de reconocer C27. El [diseño de notas de crédito](DISENO-CUENTAS-POR-PAGAR.md#nota-de-crédito-por-cantidad-después-de-reconocer-c27) desarrolla la confirmación coordinada. Cada referencia almacenada es individual (1FN). Las candidatas generales son simples (2FN). En la ruta de reversión, la FK única a la aplicación identifica el acto. Las dependencias identificadas desde las candidatas sustentan la revisión preliminar a 3FN y FNBC del tramo. Cada confirmación valida los límites de cantidad y el estado de la factura. Los supuestos del flujo correctivo siguen sujetos a aprobación.

## B43 — incidencias_inventario

Integrante asignado 2. Registra una anomalía de recepción, conteo, almacén, calidad o tránsito. Se propone PK BIGINT `id_incidencia`, FK BIGINT a C31 para el autor, tipo y estado VARCHAR(24), instante en DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE y descripción en NVARCHAR(250) / VARCHAR(250). Estos campos se proponen obligatorios sin valor por defecto. Las referencias de procedencia son FK BIGINT opcionales a B16, B17, B29, B24, B42 o B27. Cada origen admite 0..N incidencias. Para un caso reportado, el tipo exige una sola referencia principal. Para recepción con B17, la cabecera se consulta desde el detalle. La única candidata identificada es la PK simple. Los atributos individuales y las dependencias identificadas desde la PK sustentan 1FN a FNBC del tramo. Las transiciones, la equivalencia de longitud Unicode y el eventual historial de procedencia siguen en revisión.

## C27 — cuentas_por_pagar

El [diseño de cuentas por pagar](DISENO-CUENTAS-POR-PAGAR.md) desarrolla el tramo de obligación original por factura B19. La FK propuesta es obligatoria y única para ese subtipo. La liberación y el reconocimiento se confirman conjuntamente. Los pagos, las correcciones y otros orígenes de C27 quedan por definir.

## C28 — cuentas_por_cobrar

Para el subtipo propuesto de [crédito excedente](DISENO-CUENTAS-POR-PAGAR.md#crédito-que-supera-el-saldo-por-pagar), cada derecho original referencia una nota B19 con FK obligatoria y única en ese subconjunto. Conserva el importe excedente positivo, fijado al reconocer el derecho. Se propone que C26 referencie a C28 al registrar cobros parciales. Las compensaciones y los demás orígenes de C28 quedan pendientes de ficha completa y revisión de dependencias.

## Validación pendiente antes del cierre

Las fichas de [C24, B31 y B32](DISENO-PERIODOS-TRANSFERENCIAS.md) desarrollan el calendario único propuesto y la trazabilidad de fracciones de transferencia. C22 refleja el período derivado como borrador sujeto a la revisión del calendario.

| Cruce | Escenario de revisión |
|---|---|
| B15 → B13 | La aprobación de la revisión anterior queda en el historial y no habilita emitir una revisión con cambios. |
| B26 → B27 | El libro recupera la misma cabecera para todos los tramos de una sola recepción, venta POS o salida digital, a partir del origen válido de cada ruta. |
| C22 → C23 y C24 | El cierre de período y la contabilización de una póliza se coordinan. Si se cierra primero el período, la confirmación se rechaza. Si gana la póliza, el cierre incluye el asiento balanceado. |
| C45–C46 → B13 | Una política incompleta queda sin publicar. Una revisión de 90,000 MXN presentada con un umbral de 100,000 conserva un nivel aunque una edición posterior fije 80,000. Una versión con código de fórmula desconocido no puede aplicarse. |

El E-R y estas fichas cubren un subconjunto de los 150 IDs. La revisión fue documental. El renderizado visual del diagrama y las pruebas de transacciones y equivalencia en los gestores siguen pendientes.
