# Diccionario preliminar de Logística — B01–B50

Asignación documental: integrante 2. Consolida los granos, atributos, claves y controles propuestos de las 50 tablas. Las fichas especializadas siguen siendo la referencia para las reglas de cada transacción y sus decisiones pendientes.

## Convenciones

Todas las fichas B01–B50 incluyen los siete [atributos comunes de auditoría y baja lógica](AUDITORIA-TRANSVERSAL.md), además de los campos particulares que se enumeran en cada fila.

Se usan los [dominios del diccionario de Comercio](DICCIONARIO-COMERCIO.md#lectura-de-los-atributos), con `dt` para una fecha sin hora de tipo DATE en ambos motores. Cada fila usa una PK técnica del dominio `id`, salvo B50, que conserva la PK propuesta por par y puede tener un identificador técnico único adicional. El nombre físico de cada identificador se alinea con su ficha especializada. `UK` identifica una unicidad propuesta. Una referencia `f<ID>` indica FK al padre nombrado. Para B27 → B50, la FK por identificador se dirige a la candidata técnica de B50, si se confirma. Los campos sin `?` son obligatorios y carecen de valor por defecto. Una FK obligatoria exige un padre y una opcional permite cero o uno. Cada padre admite 0..N hijos salvo unicidad o regla de negocio indicada. Las restricciones por tipo se revisarán con datos de ambos motores después de aprobar el diseño.

## Fichas por submódulo

### Proveedores

| ID y tabla | Propósito | Atributos | Candidatas y controles |
|---|---|---|---|
| B01 `proveedores` | Identifica una empresa proveedora | `codigo:c40`, `razon_social:t200`, `activa:bool` | UK código. Confirmar si un identificador fiscal ficticio es candidato adicional según la jurisdicción propuesta. |
| B02 `contactos_proveedor` | Registra un contacto del proveedor | `proveedor:fB01`, `nombre:t160`, `medio:c24`, `valor:t160` | Revisar UK(proveedor,medio,valor) si un contacto no puede compartir ese medio. Proveedor 0..N contactos. |
| B03 `direcciones_proveedor` | Registra un domicilio del proveedor | `proveedor:fB01`, `alias:c40`, `domicilio:t200`, `localidad:t100`, `codigo_postal:c12` | UK(proveedor,alias) si identifica un domicilio. Proveedor 0..N domicilios. |
| B04 `contratos_proveedor` | Registra un acuerdo de suministro | `proveedor:fB01`, `folio:c40`, `inicio:dt`, `fin:dt?`, `estado:c24` | UK(proveedor,folio). Fin posterior a inicio cuando exista. El proveedor puede tener varios contratos. |
| B05 `productos_proveedor` | Identifica una oferta de SKU de un proveedor | `proveedor:fB01`, `variante:fA12`, `sku_proveedor:c64` | UK(proveedor,variante) si existe un código por SKU. Revisar UK(proveedor,sku_proveedor) y vigencia. |
| B06 `cotizaciones_proveedor` | Identifica una cotización de proveedor | `proveedor:fB01`, `referencia:c64`, `emitida_en:ts`, `vence_en:ts?`, `moneda:c3` | UK(proveedor,referencia). Vencimiento posterior a emisión. Una cotización puede tener varias líneas. |
| B07 `detalles_cotizacion_proveedor` | Registra una línea cotizada | `cotizacion:fB06`, `numero_linea:n`, `variante:fA12`, `cantidad:n`, `costo_unitario:m4` | UK(cotizacion,numero_linea). Costo no negativo. Moneda desde B06. |
| B08 `evaluaciones_proveedor` | Registra el resultado de evaluar a un proveedor | `proveedor:fB01`, `evaluador:fC31`, `realizada_en:ts`, `puntuacion:n`, `observacion:t250?` | Definir escala y si se permite una evaluación por proveedor y período. Preservar el resultado histórico. |
| B09 `documentos_proveedor` | Identifica un documento del proveedor | `proveedor:fB01`, `referencia:c64`, `tipo:c24`, `emitido_el:dt?`, `vence_el:dt?`, `recurso:c200` | UK(proveedor,referencia) si el emisor distingue documentos. Validar intervalo y custodia del archivo. |
| B10 `condiciones_comerciales_proveedor` | Registra una condición de suministro pactada | `contrato:fB04`, `tipo:c24`, `desde:dt`, `hasta:dt?`, `valor:t160` | UK(contrato,tipo,desde) si el tipo admite un valor por fecha. Definir dominios y solapamientos por tipo. |

### Compras y recepción

| ID y tabla | Propósito | Atributos | Candidatas y controles |
|---|---|---|---|
| B11 `solicitudes_compra` | Identifica una solicitud de compra | `folio:c40`, `solicitante:fC31`, `presentada_en:ts?`, `estado:c24` | UK folio. Al presentar requiere una o más líneas B12. Definir autorización y sus efectos. |
| B12 `detalles_solicitud_compra` | Registra una partida solicitada | `solicitud:fB11`, `numero_linea:n`, `variante:fA12`, `cantidad_solicitada:n` | UK(solicitud,numero_linea). Definir cantidad autorizada si difiere de solicitada. Una línea puede dividirse entre varias B14. |
| B13 `ordenes_compra` | Registra una revisión de orden de compra | `folio:c40`, `numero_revision:n`, `proveedor:fB01`, `preparador:fC31`, `presentada_en:ts?`, `estado:c24` | UK(folio,numero_revision). Política aplicable derivada por vigencia. Proteger revisión presentada y revisar vínculo de sustitución. |
| B14 `detalles_orden_compra` | Registra una línea de revisión de compra | `revision:fB13`, `numero_linea:n`, `solicitud:fB12?`, `variante_directa:fA12?`, `cantidad_autorizada:n`, `costo_neto:m4` | UK(revision,numero_linea). Costo no negativo. Ruta propuesta excluyente entre solicitud y variante directa; confirmar si se permite sustituir SKU. |
| B15 `aprobaciones_compra` | Registra una decisión sobre una revisión de compra | `revision:fB13`, `nivel:n`, `aprobador:fC31`, `decision:c1`, `decidida_en:ts` | UK(revision,nivel). Nivel 1 o 2 y decisión A/R en la política provisional. Validar separación y orden. |
| B16 `recepciones_compra` | Identifica una recepción de compra | `revision:fB13`, `referencia:c64`, `recibida_en:ts`, `confirmada_en:ts?`, `estado:c24` | UK(revision,referencia) como origen de reintento. Una revisión emitida admite 0..N recepciones. |
| B17 `detalles_recepcion` | Registra una partida de recepción | `recepcion:fB16`, `partida_orden:fB14`, `aceptada:n0?`, `rechazada:n0?` | UK(recepcion,partida_orden). Ambas cantidades se exigen al cerrar y su suma es positiva. Verificar misma revisión y límite acumulado. |
| B18 `partidas_factura_proveedor` | Registra un renglón de factura o crédito | `documento:fB19`, `numero_linea:n`, `cantidad:n`, `precio_unitario_neto:m4`, `impuesto_informado:m2`, `linea_original:fB18?`, `detalle_devuelto:fB46?` | UK(documento,numero_linea). Importes no negativos; definir rutas de crédito y tratamiento de ajustes solo de precio. |
| B19 `facturas_proveedor` | Identifica una factura o documento correctivo | `proveedor:fB01?`, `referencia:c64`, `tipo:c24`, `moneda:c3?`, `emitido_el:dt`, `vence_el:dt?`, `factura_original:fB19?`, `estado:c24` | Identidad por proveedor efectivo, clase documental y referencia completa. Nota deriva proveedor y moneda de la factura original. Vencimiento pactado obligatorio para liberar una factura y nulo en notas. |
| B20 `conciliaciones_factura_compra` | Registra una aplicación de factura o reversión | `referencia:c64`, `tipo:c24`, `autor:fC31`, `confirmado_en:ts`, `partida_factura:fB18?`, `detalle_recepcion:fB17?`, `cantidad:n?`, `aplicacion_original:fB20?`, `motivo:t250?`, `linea_correctiva:fB18?` | UK referencia y UK condicional de aplicación original. Rutas excluyentes. Aplicación exige ambos padres y cantidad; reversión exige origen y motivo. Validar límites. |

### Almacenes e inventarios

| ID y tabla | Propósito | Atributos | Candidatas y controles |
|---|---|---|---|
| B21 `almacenes` | Identifica un almacén dentro de un establecimiento | `establecimiento:fC01`, `codigo:c40`, `nombre:t120` | UK(establecimiento,codigo). Cada almacén tiene un establecimiento y admite 0..N zonas. |
| B22 `zonas_almacen` | Identifica una zona de almacén | `almacen:fB21`, `codigo:c40`, `nombre:t120` | UK(almacen,codigo). Zona 0..N ubicaciones. |
| B23 `ubicaciones_almacen` | Identifica una ubicación en una zona | `zona:fB22`, `codigo:c40`, `activa:bool` | UK(zona,codigo). El almacén se obtiene desde B22. |
| B24 `existencias_inventario` | Identifica una posición de saldo por SKU o lote | `ubicacion:fB23`, `variante:fA12?`, `lote:fB25?` | Referencias excluyentes. Variante controlada exige lote y variante sin control exige referencia directa. UK por ubicación y variante o lote según la ruta. Saldo físico derivado del libro. |
| B25 `lotes_inventario` | Identifica un lote de una variante | `variante:fA12`, `codigo_lote:c64`, `fabricado_el:dt?`, `vence_el:dt?` | UK(variante,codigo_lote) si identifica un lote. Validar fecha y alcance del lote usado en recepciones. |
| B26 `movimientos_inventario` | Registra una contabilización de inventario | `contabilizado_en:ts`, `envio:fB33?`, `recepcion:fB16?`, `venta_pos:fA23?`, `transferencia:fB31?`, `etapa_transferencia:c24?`, `devolucion_cliente:fA46?`, `devolucion_proveedor:fB45?`, `ajuste:fB30?`, `merma_recuperada:fB44?`, `movimiento_original:fB26?`, `referencia_confirmacion:c64?` | Un origen. La clase se deriva del origen y, para ajuste, de su autorización. La etapa de transferencia es obligatoria solo con B31. Unicidad por origen para acto único y por origen y referencia para fracciones. |
| B27 `detalles_movimiento_inventario` | Registra un tramo aplicado en una posición | `cantidad:n?`, `movimiento:fB26?`, `posicion:fB24?`, `asignacion:fB50?`, `detalle_reserva:fA37?`, `detalle_recepcion:fB17?`, `partida_venta:fA24?`, `partida_transferencia:fB32?`, `tramo_salida:fB27?`, `detalle_devolucion_cliente:fA47?`, `detalle_devolucion_proveedor:fB46?`, `tramo_original:fB27?` | CHECK de rutas. Ajuste y reversión derivan posición y cantidad. Revisar si la cabecera de reversión también se deriva. La [ficha B27](ER-DICCIONARIO-OPERATIVO.md#b27--detalles_movimiento_inventario) precisa candidatas y referencias por ruta. |
| B28 `conteos_fisicos` | Identifica una sesión de conteo físico | `almacen:fB21`, `referencia:c64`, `iniciada_en:ts`, `cerrada_en:ts?` | UK(almacen,referencia). Cierre posterior a inicio. La sesión admite varias posiciones contadas. |
| B29 `detalles_conteo_fisico` | Registra el conteo de una posición | `conteo:fB28`, `posicion:fB24`, `cantidad_contada:n0`, `medida_en:ts` | UK(conteo,posicion) si hay un resultado final por sesión. Confirmar política de reconteos y evidencia de saldo esperado. |
| B30 `ajustes_inventario` | Registra la aplicación de una corrección autorizada | `aprobacion:fC44?`, `merma:fB44?`, `confirmada_en:ts` | Una sola referencia. UK de aprobación para ajuste o apertura y UK de merma física. Derivar tipo, posición y efecto de la autorización. Un ajuste produce un acto B26–B27. |

### Distribución y transporte

| ID y tabla | Propósito | Atributos | Candidatas y controles |
|---|---|---|---|
| B31 `transferencias_inventario` | Identifica un traslado solicitado entre almacenes | `almacen_origen:fB21`, `almacen_destino:fB21`, `solicitada_en:ts` | Almacenes distintos. Una autorización exige al menos una línea B32. Definir estados administrativos y referencia de negocio. |
| B32 `detalles_transferencia` | Registra la cantidad solicitada de un SKU a trasladar | `transferencia:fB31`, `numero_linea:n`, `variante:fA12`, `cantidad_solicitada:n` | UK(transferencia,numero_linea). Puede originar varios despachos. Controlar remanente, tránsito y resolución. |
| B33 `envios` | Identifica un despacho | `pedido:fA33?`, `asignacion_transporte:fB39?`, `referencia:c64`, `estado:c24`, `despachado_en:ts?` | UK referencia si es global. Para envío en línea exige pedido. Un despacho propio exige asignación vigente al confirmar. Otros orígenes y transporte multietapa siguen en revisión. |
| B34 `paquetes_envio` | Identifica un paquete de un envío | `envio:fB33`, `numero_paquete:n` | UK(envio,numero_paquete). Cada paquete despachado contiene una o más partidas B50. |
| B35 `rutas_distribucion` | Identifica una edición de una ruta de distribución | `codigo:c40`, `numero_edicion:n`, `nombre:t120`, `activa:bool` | UK(codigo,numero_edicion). Preservar la edición y sus paradas tras su primer despacho confirmado. |
| B36 `paradas_ruta` | Identifica una parada ordenada de una ruta | `ruta:fB35`, `ordinal:n`, `establecimiento:fC01?`, `destino:t200?` | UK(ruta,ordinal). Definir ruta excluyente o complementaria entre establecimiento y destino externo. |
| B37 `vehiculos` | Identifica una unidad de transporte | `codigo:c40`, `referencia_unidad:c64`, `activa:bool` | UK código. Acordar si la referencia es candidata adicional. Revisar relación con activos C10. |
| B38 `conductores` | Registra un conductor habilitado | `empleado:fC11`, `identificador_habilitacion:c64`, `vence_el:dt?` | Revisar UK empleado si se admite una ficha de conductor interno. Personal externo queda por decidir. |
| B39 `asignaciones_transporte` | Registra una asignación de transporte | `ruta:fB35`, `vehiculo:fB37`, `conductor:fB38`, `desde:ts`, `hasta:ts?` | La FK identifica una edición de ruta. Puede respaldar varios despachos. Fin posterior al inicio y prohibición propuesta de solapamiento por conductor o vehículo. |
| B40 `seguimientos_envio` | Registra traslado, intento de entrega o anulación de un éxito | `envio:fB33?`, `paquete:fB34?`, `aprobacion_correccion:fC44?`, `tipo:c24`, `ocurrido_en:ts`, `origen:c40`, `referencia_evento:c64` | UK(origen,referencia_evento). Una sola referencia por tipo. En anulación, UK de aprobación y éxito original derivado de C43. Validar una anulación por éxito y un éxito vigente por paquete. |

### Calidad y reposición

| ID y tabla | Propósito | Atributos | Candidatas y controles |
|---|---|---|---|
| B41 `inspecciones_calidad` | Identifica una inspección de calidad | `inspector:fC31`, `iniciada_en:ts`, `cerrada_en:ts?`, `referencia:c64`, `recepcion:fB16?`, `devolucion:fA46?`, `posicion:fB24?` | UK referencia. Una sola referencia de origen. Al cerrar exige resultados aplicables. |
| B42 `detalles_inspeccion` | Registra un resultado de inspección por artículo | `inspeccion:fB41`, `numero_linea:n`, `detalle_recepcion:fB17?`, `detalle_devolucion:fA47?`, `cantidad_revisada:n`, `resultado:c24` | UK(inspeccion,numero_linea). Un resultado por partida dentro de la inspección. En almacén, uno por inspección de posición. Una reinspección usa nueva B41. |
| B43 `incidencias_inventario` | Registra anomalías de recepción, conteo, almacén, calidad o tránsito | `autor:fC31`, `tipo:c24`, `estado:c24`, `reportada_en:ts`, `descripcion:t250`, `recepcion:fB16?`, `detalle_recepcion:fB17?`, `posicion:fB24?`, `conteo:fB29?`, `inspeccion:fB42?`, `tramo:fB27?` | Un origen principal según tipo para reporte formal. B17 permite recuperar B16 y la resolución no equivale por sí sola a un movimiento. |
| B44 `mermas_inventario` | Registra una pérdida confirmada en almacén o tránsito | `aprobacion:fC44`, `confirmada_en:ts` | UK aprobación. Posición o tramo, cantidad y motivo se obtienen de C43 a través de C44. La merma física produce un ajuste B30. La pérdida en tránsito consume el remanente del tramo. |
| B45 `devoluciones_proveedor` | Identifica una devolución al proveedor | `proveedor:fB01`, `folio:c40`, `confirmada_en:ts?`, `estado:c24` | UK(proveedor,folio). Revisar si agrupa varias recepciones del mismo proveedor y cómo conservar la autorización. |
| B46 `detalles_devolucion_proveedor` | Registra una partida devuelta a un proveedor | `devolucion:fB45`, `numero_linea:n`, `recepcion:fB17`, `cantidad_devuelta:n` | UK(devolucion,numero_linea). Validar proveedor, SKU, lote y cupo acumulado. El SKU se obtiene desde B17. |
| B47 `ordenes_reposicion` | Identifica una orden de reposición | `almacen_destino:fB21`, `folio:c40`, `solicitada_en:ts`, `estado:c24` | UK folio. Emisión exige una o más partidas B48. Definir vínculo con compra o transferencia. |
| B48 `detalles_reposicion` | Registra una necesidad de reposición por SKU | `reposicion:fB47`, `numero_linea:n`, `variante:fA12`, `cantidad:n` | UK(reposicion,numero_linea). Revisar si se permite más de una línea por variante. |
| B49 `mantenimientos_almacen` | Registra un mantenimiento de almacén | `almacen:fB21`, `referencia:c64`, `programado_en:ts`, `terminado_en:ts?`, `descripcion:t250` | UK(almacen,referencia). Distinguir realizado, cancelado y reprogramado. Revisar enlace con activos. |
| B50 `partidas_paquete` | Registra cuántas unidades de una partida contiene un paquete | `id:id`, `paquete:fB34`, `partida:fA34`, `cantidad_empacada:n` | PK id y UNIQUE (paquete, partida). B27 referencia id. Validar mismo pedido y cantidad. |

## Dependencias y normalización pendientes por tabla

1. **1FN.** Las líneas de compra, recepción, factura y devolución representan partidas individuales. Los orígenes de movimientos, aplicaciones e incidencias se proponen como referencias por ruta. Confirmar que recursos y descripciones conservan datos individuales y que los motivos que deban consultarse por separado tengan un dominio definido.
2. **2FN.** En las candidatas compuestas verificar que la combinación completa determine los atributos. Por ejemplo, en B18 la factura y el número de línea identifican la cantidad y el precio. En B50 el paquete y la partida determinan la cantidad. En B27 las candidatas dependen de la ruta.
3. **3FN y FNBC.** B14 puede obtener la variante de la solicitud; B24, del lote; B27, la cabecera o posición según su procedencia; B40, el envío desde el paquete. B19, B30, B42 y B45 tienen decisiones explícitas sobre dependencias adicionales. Completar el conjunto de dependencias por ficha y comprobar cada determinante antes de declarar FNBC.
4. **Integridad transaccional.** Las FK no verifican por sí solas los acumulados, la pertenencia a una misma orden, el saldo disponible ni los efectos de reintentos. Revisar cuáles se exigen por fila y cuáles deben validarse en la misma confirmación.

## Diseños que complementan las fichas

| Alcance | Referencia de diseño |
|---|---|
| B13–B17 | [E-R operativo](ER-DICCIONARIO-OPERATIVO.md), [aprobaciones](DISENO-APROBACIONES-COMPRAS.md) y [recepción](CASO-RECEPCION-PARCIAL.md). |
| B18–B20, B43, B45–B46 | [Conciliación](DISENO-CONCILIACION-COMPRAS.md), [cuentas por pagar](DISENO-CUENTAS-POR-PAGAR.md) y [revisión integrada de compras](REVISION-INTEGRADA-COMPRAS.md). |
| B24–B27, B31–B32, B44 | [Libro de inventario](DISENO-LIBRO-INVENTARIO.md), [transferencias](DISENO-PERIODOS-TRANSFERENCIAS.md) y [pérdida en tránsito](DISENO-MERMA-TRANSITO.md). |
| B33–B34, B40 y B50 | [Pedido parcial](CASO-PEDIDO-PARCIAL.md) y [despacho](DISENO-DESPACHO-CU01.md). |

La [revisión individual de Logística](REVISION-NORMALIZACION-LOGISTICA.md) documenta las candidatas y dependencias identificadas de B01–B50. Falta resolver las decisiones por proceso y probar la equivalencia en los gestores.
