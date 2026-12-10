# Diccionario preliminar de Comercio — A01–A50

Asignación documental: integrante 1. Esta primera versión consolida la cobertura de Comercio. Las fichas describen el grano, los atributos del tramo, sus referencias, restricciones y decisiones pendientes. Las claves compuestas, obligatoriedad y dominios se proponen para revisión. La asignación no acredita autoría.

## Lectura de los atributos

Todas las fichas A01–A50 incluyen los siete [atributos comunes de auditoría y baja lógica](AUDITORIA-TRANSVERSAL.md), además de los campos particulares que se enumeran en cada fila.

Cada fila declara una PK técnica `id` de dominio identificador. Su nombre físico definitivo debe alinearse con las fichas especializadas, como `id_partida_venta` en A24. `UK` señala una unicidad candidata para el grano indicado. `fA01`, por ejemplo, es un identificador con FK a la PK de A01. Una FK obligatoria identifica exactamente un padre para cada fila. Con `?` el mínimo es cero. En sentido inverso el padre admite 0..N filas salvo una unicidad o mínimo de negocio señalado. Los campos sin `?` se proponen obligatorios y sin valor por defecto. La generación de IDs queda para el diseño físico.

| Código | Dominio | SQL Server | PostgreSQL |
|---|---|---|---|
| id, f<ID> | Identificador entero positivo | BIGINT | BIGINT |
| n, n0, nz | Entero positivo, no negativo o distinto de cero, respectivamente | INTEGER | INTEGER |
| ts | Instante en UTC de precisión de microsegundos | DATETIMEOFFSET(6) | TIMESTAMP(6) WITH TIME ZONE |
| cN | Código o referencia alfanumérica de hasta N caracteres | VARCHAR(N) | VARCHAR(N) |
| tN | Texto de hasta N caracteres, con equivalencia Unicode por verificar | NVARCHAR(N) | VARCHAR(N) |
| m2, m4 | Decimal de escala 2 o 4 | DECIMAL(19,2) / DECIMAL(19,4) | NUMERIC(19,2) / NUMERIC(19,4) |
| bool | Indicador verdadero/falso | BIT | BOOLEAN |
| b512 | Dato binario protegido de hasta 512 bytes | VARBINARY(512) | BYTEA con límite equivalente |

## Fichas por submódulo

### Clientes y cuentas

| ID y tabla | Propósito | Atributos además de la PK | Candidatas y controles |
|---|---|---|---|
| A01 `clientes` | Identifica al comprador | `codigo:c40`, `nombre:t160`, `registrado:ts` | UK código. Cliente 0..N pedidos y ventas; POS permite anonimato. |
| A02 `direcciones_cliente` | Registra un domicilio reutilizable del cliente | `cliente:fA01`, `alias:c40`, `linea_1:t160`, `localidad:t100`, `codigo_postal:c12`, `referencia:t160?` | UK(cliente,alias) si el alias identifica el domicilio. Cliente 0..N domicilios. El destino de un pedido se conserva históricamente. |
| A03 `contactos_cliente` | Registra un medio de contacto | `cliente:fA01`, `tipo:c24`, `valor:t160`, `verificado_en:ts?` | UK(cliente,tipo,valor) con normalización por tipo. Cliente 0..N contactos. |
| A04 `segmentos_cliente` | Define un segmento comercial | `codigo:c40`, `descripcion:t120` | UK código. Segmento 0..N asignaciones A05. |
| A05 `clientes_segmentos` | Asigna un cliente a un segmento | `cliente:fA01`, `segmento:fA04`, `desde:ts`, `hasta:ts?` | UK(cliente,segmento,desde); hasta > desde. Prohibir intervalos solapados si existe una sola afiliación vigente por par. |
| A06 `cuentas_cliente` | Registra la cuenta comercial y su afiliación | `cliente:fA01`, `programa:fA49?`, `afiliada_en:ts?` | UK cliente. Programa y fecha se informan juntos. Proteger el programa si hay movimientos A50. |
| A07 `consentimientos_cliente` | Registra un acto de consentimiento o retiro | `cliente:fA01`, `finalidad:c40`, `decision:c24`, `otorgado_en:ts`, `version_aviso:c40` | Cliente 0..N actos. Dominio de decisión. Definir fuente verificable de versión del aviso y clave de procedencia. |
| A08 `solicitudes_datos_personales` | Registra una solicitud sobre datos personales | `cliente:fA01`, `folio:c40`, `tipo:c24`, `recibida_en:ts`, `estado:c24` | UK folio. El tipo y estado deben pertenecer a dominios acordados. Cliente 0..N solicitudes. |
| A09 `metodos_pago_cliente` | Identifica una referencia tokenizada de un medio de pago | `cliente:fA01`, `metodo:fA26`, `emisor:c40`, `token_protegido:b512`, `registrado_en:ts`, `revocado_en:ts?` | Cliente 0..N referencias. Conservar token protegido, revocación posterior al alta y acordar cómo reconocer duplicados sin exponerlo. |
| A10 `preferencias_cliente` | Registra una preferencia por cliente y ámbito | `cliente:fA01`, `ambito:c40`, `habilitada:bool`, `actualizada_en:ts` | UK(cliente,ambito). La preferencia de comunicación se verifica junto con el consentimiento aplicable. |

### Productos y precios

| ID y tabla | Propósito | Atributos además de la PK | Candidatas y controles |
|---|---|---|---|
| A11 `productos` | Identifica un producto del catálogo | `marca:fA13`, `categoria:fA14`, `nombre:t160`, `descripcion:t250?`, `activo:bool` | Marca y categoría 0..N productos. Producto 0..N variantes en borrador. Revisar marca opcional y clasificación múltiple. |
| A12 `variantes_producto` | Identifica una presentación vendible | `producto:fA11`, `sku:c64`, `control_por_lote:bool`, `activo:bool` | UK SKU. Dominio ASCII mayúsculas, dígitos y guion propuesto. El control por lote es obligatorio en el borrador y se protege al registrar el primer movimiento o reserva de la variante. |
| A13 `marcas` | Identifica una marca comercial | `codigo:c40`, `nombre:t120` | UK código. Marca 0..N productos. |
| A14 `categorias_producto` | Identifica una categoría jerárquica | `codigo:c40`, `nombre:t120`, `padre:fA14?` | UK código. FK opcional a sí misma, padre distinto y prohibición de ciclos. Categoría 0..N hijas. |
| A15 `atributos_producto` | Define un atributo de variantes | `codigo:c40`, `nombre:t120` | UK código. Atributo 0..N valores. |
| A16 `valores_atributo` | Define un valor permitido de un atributo | `atributo:fA15`, `codigo:c40`, `etiqueta:t120` | UK(atributo,codigo). Cada valor tiene un atributo. Revisar si la etiqueta identifica además el valor dentro de ese atributo. |
| A17 `variantes_atributos` | Asigna un valor a una variante | `variante:fA12`, `valor:fA16` | UK(variante,valor). Si el atributo es monovalor, comprobar uno por tipo de atributo consultado desde A16. |
| A18 `imagenes_producto` | Ordena los recursos visuales de un producto | `producto:fA11`, `ordinal:n`, `referencia_recurso:c200`, `texto_alternativo:t160?` | UK(producto,ordinal). Producto 0..N imágenes. Acordar si la referencia identifica un recurso reutilizable. |
| A19 `listas_precio` | Identifica una lista de precios | `codigo:c40`, `nombre:t120`, `moneda:c3`, `activa:bool` | UK código. Lista 0..N precios. Definir reglas de moneda y vigencia de lista. |
| A20 `precios_producto` | Registra el precio de una variante por lista y vigencia | `lista:fA19`, `variante:fA12`, `vigente_desde:ts`, `vigente_hasta:ts?`, `importe:m4` | UK(lista,variante,vigente_desde). Importe no negativo y fin posterior al inicio. Sin solapamiento por lista y variante. |

### Ventas físicas

| ID y tabla | Propósito | Atributos además de la PK | Candidatas y controles |
|---|---|---|---|
| A21 `terminales_venta` | Identifica una terminal en un establecimiento | `establecimiento:fC01`, `codigo:c40`, `activa:bool` | UK(establecimiento,codigo). Validar que el tipo de establecimiento permita venta física. Terminal 0..N sesiones. |
| A22 `sesiones_caja` | Registra una sesión de caja | `terminal:fA21`, `operador:fC31`, `abierta_en:ts`, `cerrada_en:ts?`, `fondo_inicial:m2` | Fondo no negativo y cierre posterior a apertura. A lo sumo una sesión abierta por terminal según la propuesta. |
| A23 `ventas` | Identifica una venta de mostrador o digital | `folio:c40`, `cliente_pos:fA01?`, `sesion_caja:fA22?`, `pedido:fA33?` | UK folio. Exactamente una ruta sesión o pedido en venta confirmada. UK condicional del pedido en la ruta digital. En digital, el cliente se obtiene de A33. Estado y confirmación se obtienen de A30. |
| A24 `detalles_venta` | Registra una línea de venta | `venta:fA23`, `numero_linea:n`, `variante_pos:fA12?`, `partida_pedido:fA34?`, `cantidad:n`, `precio_pos:m4?`, `descuento_pos:m4?`, `impuesto_pos:m2?` | UK(venta,numero_linea). POS registra importes no negativos. Digital deriva esos importes de A34 y exige cantidad igual a la pedida al confirmar. UK condicional de partida digital. |
| A25 `pagos_venta` | Aplica un pago a una venta | `venta_pos:fA23?`, `metodo_pos:fA26?`, `referencia_acto:c64`, `importe_pos:m2?`, `captura:fA38?`, `aplicado_en:ts` | UK referencia interna y UK condicional de captura. POS exige venta, medio e importe. Digital deriva venta e importe desde la captura. Para confirmar, la suma de aplicaciones debe coincidir con el total pactado. |
| A26 `metodos_pago` | Define un medio de pago | `codigo:c40`, `descripcion:t120` | UK código. Medio 0..N pagos A25. Definir códigos de efectivo y medio simulado. |
| A27 `movimientos_caja` | Identifica una entrada o retiro de caja | `sesion:fA22`, `referencia:c64`, `tipo:c24`, `importe:m2`, `ocurrido_en:ts`, `motivo:t160` | UK referencia. Importe positivo y tipo de entrada o retiro. El corte debe evitar duplicar el efectivo de A25. |
| A28 `cortes_caja` | Registra un corte de una sesión de caja | `sesion:fA22`, `numero_corte:n`, `contado_en:ts`, `efectivo_contado:m2` | UK(sesion,numero_corte). Efectivo no negativo. Se propone derivar el esperado desde actos aplicables; definir si hay cortes parciales. |
| A29 `comprobantes_venta` | Identifica un comprobante simulado de venta | `venta:fA23`, `folio:c40`, `emitido_en:ts`, `tipo:c24` | UK folio. Venta 0..N comprobantes. Definir si hay un comprobante original por venta y cómo se identifican correcciones. |
| A30 `historial_estado_venta` | Registra una transición de estado de venta | `venta:fA23`, `numero_evento:n`, `estado_destino:c24`, `ocurrido_en:ts`, `referencia_acto:c64`, `actor:fC31?`, `captura:fA38?` | UK(venta,numero_evento) y UK(venta,referencia_acto). Captura obligatoria al confirmar la ruta digital. El mayor ordinal da el estado vigente. |

### Comercio electrónico

| ID y tabla | Propósito | Atributos además de la PK | Candidatas y controles |
|---|---|---|---|
| A31 `carritos_compra` | Identifica un carrito digital | `cuenta:fA06`, `creado_en:ts`, `cerrado_en:ts?` | Validar que el cierre sea posterior a la creación. Definir si se permite un solo carrito activo por cuenta y si existe carrito invitado. |
| A32 `articulos_carrito` | Registra una variante en un carrito | `carrito:fA31`, `variante:fA12`, `cantidad:n` | UK(carrito,variante) si se acumula una sola línea por SKU. Carrito 0..N artículos. |
| A33 `pedidos_online` | Identifica un pedido digital | `cliente:fA01`, `folio:c40`, `creado_en:ts`, `destino_linea:t160`, `destino_localidad:t100`, `destino_cp:c12` | UK folio. El destino es evidencia del acto. Definir compra como invitado y si caben varios destinos por pedido. |
| A34 `detalles_pedido` | Registra una línea de pedido y sus condiciones acordadas | `pedido:fA33`, `numero_linea:n`, `variante:fA12`, `cantidad_pedida:n`, `precio_unitario:m4`, `descuento_linea:m4`, `impuesto_linea:m2`, `cantidad_cancelada_al_cierre:n0?` | UK(pedido,numero_linea). Congelar importes antes del primer cobro. Cantidad cancelada entre cero y lo pedido, nula antes de cancelar e inmutable tras el cierre terminal. |
| A35 `historial_estado_pedido` | Registra una transición de estado de pedido | `pedido:fA33`, `numero_evento:n`, `estado_destino:c24`, `ocurrido_en:ts`, `referencia_acto:c64`, `actor:fC31?`, `captura:fA38?`, `envio:fB33?`, `evento_entrega:fB40?` | UK(pedido,numero_evento) y UK(pedido,referencia_acto). Referencias según transición. El mayor ordinal da el estado vigente. |
| A36 `reservas_producto` | Registra una reserva temporal de pedido | `pedido:fA33`, `creada_en:ts`, `vence_en:ts` | Vencimiento posterior a creación. Pedido 0..N reservas históricas. Acordar renovación y estado operativo. |
| A37 `detalles_reserva` | Registra unidades apartadas de una partida en una posición | `reserva:fA36`, `partida:fA34`, `posicion:fB24`, `cantidad_reservada:n` | UK(reserva,partida,posicion) bajo un total por combinación. Verificar mismo pedido y SKU. Consumo y liberación acumulados no superan la reserva. |
| A38 `transacciones_pago` | Registra una operación de cobro o un intento de restitución | `pedido:fA33?`, `metodo:fA26?`, `restitucion:fA48?`, `origen:c40`, `referencia:c64`, `tipo:c24`, `resultado:c24`, `ocurrido_en:ts`, `importe:m2?` | UK(origen,referencia). Cobro exige pedido, medio e importe de su acto. Intento de restitución directa exige A48 y deriva esos datos. Una captura aprobada puede respaldar A25. La restitución confirma un solo efecto. |
| A39 `resenas_producto` | Registra una reseña sobre un producto | `cliente:fA01`, `producto:fA11`, `calificacion:n`, `comentario:t250?`, `publicada_en:ts?` | CHECK calificación de 1 a 5 para el ejercicio. UK(cliente,producto) si se permite una reseña por producto. Acordar elegibilidad por compra. |
| A40 `listas_deseos` | Registra un producto guardado por un cliente | `cliente:fA01`, `producto:fA11`, `guardado_en:ts` | UK(cliente,producto) para una lista personal. Si hay listas múltiples, revisar entidad titular y grano. |

### Promociones y posventa

| ID y tabla | Propósito | Atributos además de la PK | Candidatas y controles |
|---|---|---|---|
| A41 `promociones` | Identifica una promoción y su vigencia | `codigo:c40`, `nombre:t120`, `vigente_desde:ts`, `vigente_hasta:ts` | UK código. Fin posterior al inicio. Promoción 0..N reglas en borrador. |
| A42 `reglas_promocion` | Registra una condición de promoción | `promocion:fA41`, `numero_regla:n`, `tipo:c24`, `umbral:m4?` | UK(promocion,numero_regla). Umbral positivo cuando el tipo lo exige. Acordar composición de reglas y sus dominios. |
| A43 `productos_promocion` | Vincula una promoción con una variante elegible | `promocion:fA41`, `variante:fA12` | UK(promocion,variante). Se propone alcance por SKU; revisar si también debe existir elegibilidad por familia sin duplicar asignaciones. |
| A44 `cupones` | Identifica un cupón de una promoción | `promocion:fA41`, `codigo:c40`, `limite_usos:n?`, `emitido_en:ts` | UK código. Promoción 0..N cupones. El límite aplica a redenciones confirmadas. |
| A45 `redenciones_cupon` | Registra el canje de un cupón en una venta | `cupon:fA44`, `venta:fA23`, `registrado_en:ts` | UK(cupon,venta) si solo se aplica una vez a cada venta. Validar vigencia y cupo concurrente. |
| A46 `devoluciones_venta` | Identifica una devolución de venta | `venta:fA23`, `folio:c40`, `solicitada_en:ts`, `estado:c24` | UK folio. Venta 0..N devoluciones. Definir estados de revisión física sin confundirlos con reembolso. |
| A47 `detalles_devolucion` | Registra la resolución sobre una partida devuelta | `devolucion:fA46`, `partida_venta:fA24`, `cantidad_solicitada:n`, `cantidad_aceptada:n0?`, `inicio_asignacion:n?` | UK(devolucion,partida_venta) para un total por par. Inicio obligatorio con aceptación confirmada positiva. UK condicional (partida_venta,inicio_asignacion). Validar misma venta, cantidad aceptada, rango entregado y ausencia de solapamientos. |
| A48 `reembolsos` | Registra una restitución de un pago aplicado o una captura sin aplicar | `pago:fA25?`, `captura_sin_aplicar:fA38?`, `devolucion:fA46?`, `evento_cancelacion:fA35?`, `referencia:c64`, `importe:m2?`, `motivo_conciliacion:t250?`, `registrada_en:ts`, `estado:c24` | UK referencia y rutas excluyentes. Pago aplicado exige importe positivo y motivo de negocio por A46 o A35. Captura directa exige motivo, UK de la captura y deriva el importe total. Verificar saldo y compatibilidad con A25. |
| A49 `programas_fidelizacion` | Identifica un programa de fidelización | `codigo:c40`, `nombre:t120`, `activo:bool` | UK código. Programa 0..N cuentas afiliadas. Acordar políticas de obtención y canje vigentes. |
| A50 `movimientos_puntos` | Registra una variación confirmada de puntos | `cuenta:fA06`, `tipo:c24`, `variacion:nz`, `referencia:c64`, `confirmado_en:ts` | UK referencia. Variación no cero, signo por tipo y cuenta afiliada. Saldo derivado. Cerrar FK de procedencia del acto. |

## Revisión inicial de dependencias y normalización

- **1FN.** Cada atributo describe un valor de su dominio. A03, A17, A24, A34 y A47 conservan una fila por contacto, asignación o partida según corresponda. El siguiente cotejo debe verificar si alguna referencia o texto oculta un grupo repetido que el negocio necesite consultar individualmente.
- **2FN.** Para una ficha con candidata compuesta, probar que los atributos no clave dependan del par o combinación completa. Por ejemplo, en A20 una lista, una variante o un inicio no identifican por separado un precio histórico. En A32 el total depende de carrito y variante. Las candidatas simples no tienen subconjuntos propios no vacíos.
- **3FN y FNBC.** La PK determina la fila en todas las fichas y cada UK es candidata bajo su regla propuesta. Esas claves son el inicio del análisis. Antes de cerrar una ficha se deben enumerar dependencias adicionales y verificar si cada determinante no trivial es superclave. Por ejemplo, una venta digital A23 puede obtener el cliente de A33, y A50 puede obtener el programa de A06. En A37, la partida y la cabecera deben corresponder al mismo pedido, y la variante se contrasta desde la posición en vez de volver a guardarla.
- **Fuente de estados.** El [diseño de historiales](DISENO-ESTADOS-VENTAS-PEDIDOS.md) propone derivar el estado vigente desde A30 y A35 y validar la transición en la confirmación.
- **Privacidad.** A01–A03, A06–A10, A33 y otras filas con vínculos a clientes son candidatas a clasificación de datos personales por atributo. La ficha final debe consignar su finalidad, custodia y acceso cuando corresponda.

## Fichas y decisiones que se conservan como referencia

| IDs | Detalle que debe preservarse al cerrar |
|---|---|
| A06 y A50 | [Cruces prioritarios](DICCIONARIO-CRUCES-PRIORITARIOS.md), con opcionalidad y vigencia de afiliación. |
| A12 | [Ficha piloto](VALIDACION-DISENO.md), con dominio propuesto de SKU y claves candidatas. |
| A24 | [Diccionario operativo](ER-DICCIONARIO-OPERATIVO.md), con grano de línea, precio histórico y restricciones. |
| A23–A25 y A33–A38 | [CU-01](CASO-PEDIDO-PARCIAL.md) y [despacho](DISENO-DESPACHO-CU01.md), con rutas de pago, reserva y procedencia logística. |
| A46–A48 | [CU-03](CASO-DEVOLUCION-REEMBOLSO.md), con límites acumulados de unidades y reembolsos. |

La [revisión individual de las 50 tablas de Comercio](REVISION-NORMALIZACION-COMERCIO.md) documenta las dependencias identificadas y las condiciones que afectan FNBC. Los supuestos de las fichas y las pruebas en ambos gestores siguen pendientes de validación.
