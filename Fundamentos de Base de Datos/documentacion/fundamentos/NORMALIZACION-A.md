# Normalización de Comercio

[Método y demostraciones de descomposición](NORMALIZACION.md) · [Diccionario definitivo](DICCIONARIO-A.md)

El cierre de atributos se calcula con las dependencias globales de identificación del DDL. La revisión semántica de cada ficha amplía ese resultado con el grano y el alcance de negocio. La FK por sí sola no impone una dependencia entre dos atributos de la hija.

## A01 clientes

**Grano.** Un comprador con nombre y fecha propios. Contactos y domicilios tienen filas aparte.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y código identifican nombre y registro. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Nombre puede repetirse y la fecha no identifica al cliente. Justificación preliminar.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a01-clientes)

## A02 direcciones_cliente

**Grano.** Un domicilio identificado por un alias dentro del cliente.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(cliente, alias)` → todos los atributos de negocio. Atributos primos `id`, `cliente`, `alias`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Atributos de negocio opcionales `referencia`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(cliente, alias)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (cliente, alias) determinan los datos del domicilio. Cliente puede tener varios y alias puede repetirse entre clientes.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si un catálogo oficial determina localidad desde el código postal, decidir si localidad documenta lo declarado o debe derivarse. FNBC pendiente de la regla territorial.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a02-direcciones_cliente)

## A03 contactos_cliente

**Grano.** Un medio de contacto por fila.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(cliente, tipo, valor)` → todos los atributos de negocio. Atributos primos `id`, `cliente`, `tipo`, `valor`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `verificado_en`.

**2FN.** Se comprobaron 7 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(cliente, tipo, valor)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (cliente, tipo, valor normalizado) determinan verificación. La verificación es de ese contacto en esa cuenta.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Validar si valor determina tipo en el dominio propuesto y si el mismo contacto puede compartirse. FNBC pendiente de reglas de identidad y normalización.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a03-contactos_cliente)

## A04 segmentos_cliente

**Grano.** Una definición de segmento con una descripción individual.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y código determinan descripción. Son simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Descripción puede repetirse si el negocio lo permite. Justificación preliminar.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a04-segmentos_cliente)

## A05 clientes_segmentos

**Grano.** Un intervalo de pertenencia a un segmento.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(cliente, segmento, desde)` → todos los atributos de negocio. Atributos primos `id`, `cliente`, `segmento`, `desde`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `hasta`.

**2FN.** Se comprobaron 7 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(cliente, segmento, desde)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (cliente, segmento, desde) determinan hasta. Cada par admite varios intervalos y una fecha puede servir a varios pares.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Ningún par parcial determina el fin bajo el grano propuesto. Los solapamientos requieren comprobar intervalos de otras filas.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a05-clientes_segmentos)

## A06 cuentas_cliente

**Grano.** Una cuenta comercial con afiliación opcional.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(cliente)` → todos los atributos de negocio. Atributos primos `id`, `cliente`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Atributos de negocio opcionales `programa`, `afiliada_en`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y cliente determinan programa y fecha. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Programa no fija la fecha de cada afiliación. Justificación preliminar para una sola cuenta por cliente. Múltiples afiliaciones obligan a revisar el grano.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a06-cuentas_cliente)

## A07 consentimientos_cliente

**Grano.** Un acto sobre una finalidad y una versión de aviso.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** La PK determina cliente, finalidad, decisión, instante y aviso. Compra, retiro y reotorgamiento pueden generar actos separados; falta una referencia de procedencia estable.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El código version_aviso registra la versión presentada en ese acto. La fecha no sustituye la evidencia de la versión. El DDL solo relaciona el acto con el cliente y carece de FK a C46. La candidata global acreditada es id. Una futura política que derive siempre la versión por fecha obligaría a revisar esta ficha.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a07-consentimientos_cliente)

## A08 solicitudes_datos_personales

**Grano.** Una solicitud de datos personales por fila.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio. Atributos primos `id`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y folio determinan cliente, tipo, fecha y estado. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El tipo no fija el estado de una solicitud. Antes del cierre se revisará si se necesita conservar su historial en otro flujo. Justificación preliminar del tramo.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a08-solicitudes_datos_personales)

## A09 metodos_pago_cliente

**Grano.** Una referencia de pago tokenizada para un cliente.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Atributos de negocio opcionales `revocado_en`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** La PK determina cliente, método, emisor, dato protegido y fechas. Candidata de negocio pendiente de la política del emisor.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Verificar si el emisor determina método y si puede emitir referencias para varios. Se debe decidir cómo detectar duplicados con un identificador protegido, sin almacenar credenciales en claro. FNBC pendiente.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a09-metodos_pago_cliente)

## A10 preferencias_cliente

**Grano.** Una preferencia por cliente y ámbito.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(cliente, ambito)` → todos los atributos de negocio. Atributos primos `id`, `cliente`, `ambito`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(cliente, ambito)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (cliente, ámbito) determinan valor y actualización. Ambos componentes se repiten.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El consentimiento se consulta desde A07. La preferencia y su actualización corresponden al par. Justificación preliminar.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a10-preferencias_cliente)

## A11 productos

**Grano.** Un producto, con variantes y recursos en filas separadas.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `descripcion`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina marca, categoría, nombre, descripción y estado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Marca o categoría pueden tener varios productos. Confirmar clasificación única y si el producto tiene código candidato propio. Justificación condicionada al grano.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a11-productos)

## A12 variantes_producto

**Grano.** Una variante vendible con un SKU.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(sku)` → todos los atributos de negocio. Atributos primos `id`, `sku`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y SKU determinan producto, control por lote y estado. Ambas simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El DDL ubica el control por lote en la variante. Dos SKU de un producto pueden tomar valores distintos de ese indicador. Si una política futura lo fija por producto, producto → control_por_lote contradiría la justificación de FNBC de esta proyección.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a12-variantes_producto)

## A13 marcas

**Grano.** Una marca por fila.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y código determinan nombre. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Validar si el nombre normalizado también identifica una marca. Los determinantes identificados son candidatas en el borrador.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a13-marcas)

## A14 categorias_producto

**Grano.** Una categoría con un padre opcional.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Atributos de negocio opcionales `padre`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y código determinan nombre y padre. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Un padre admite varias hijas. La ausencia de ciclos es una regla adicional. Justificación preliminar.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a14-categorias_producto)

## A15 atributos_producto

**Grano.** Una definición de atributo por fila.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y código determinan nombre. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Valores permitidos pertenecen a A16. Si se agrega un indicador monovalor, verificar que pertenece a la definición del atributo.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a15-atributos_producto)

## A16 valores_atributo

**Grano.** Un valor permitido dentro de un atributo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(atributo, codigo)` → todos los atributos de negocio. Atributos primos `id`, `atributo`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(atributo, codigo)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (atributo, código) determinan etiqueta. Los códigos pueden repetirse entre atributos.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si el código puede identificar la etiqueta globalmente, revisar esa dependencia antes de aprobar FNBC. Verificar si la etiqueta también es candidata por atributo.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a16-valores_atributo)

## A17 variantes_atributos

**Grano.** Una asignación de valor a variante.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(variante, valor)` → todos los atributos de negocio. Atributos primos `id`, `variante`, `valor`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(variante, valor)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (variante, valor) identifican la fila. Ambos componentes pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El tipo del atributo se obtiene desde A16. Para atributos monovalor se limita además el par efectivo variante–atributo. Justificación preliminar con esa validación.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a17-variantes_atributos)

## A18 imagenes_producto

**Grano.** Un recurso en un ordinal de producto.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(producto, ordinal)` → todos los atributos de negocio. Atributos primos `id`, `producto`, `ordinal`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `texto_alternativo`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(producto, ordinal)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (producto, ordinal) determinan recurso y texto alternativo. Los productos pueden tener varias posiciones.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si el texto pertenece siempre al recurso, revisar `referencia_recurso → texto_alternativo`. Se propone que sea contextual al uso en el producto.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a18-imagenes_producto)

## A19 listas_precio

**Grano.** Una lista con su moneda de publicación.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y código determinan nombre, moneda y estado. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Varias listas pueden compartir moneda. Si todo el sistema usa una sola moneda, revisar si la columna es necesaria en este alcance.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a19-listas_precio)

## A20 precios_producto

**Grano.** Un precio por lista, variante e inicio.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(lista, variante, vigente_desde)` → todos los atributos de negocio. Atributos primos `id`, `lista`, `variante`, `vigente_desde`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `vigente_hasta`.

**2FN.** Se comprobaron 7 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(lista, variante, vigente_desde)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (lista, variante, vigente_desde) determinan importe y fin. Se permiten cambios históricos y precios distintos por lista.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La moneda se obtiene de A19 y el importe pertenece al intervalo identificado por (lista, variante, vigente_desde). El fin del intervalo puede conservar una retirada explícita. El no solapamiento se comprueba entre filas.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a20-precios_producto)

## A21 terminales_venta

**Grano.** Una terminal de un establecimiento.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(establecimiento, codigo)` → todos los atributos de negocio. Atributos primos `id`, `establecimiento`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(establecimiento, codigo)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (establecimiento, código) determinan la terminal. Ambos componentes pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El tipo de establecimiento se consulta desde C01. Validar si el código de terminal es único localmente o en todo SIGED.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a21-terminales_venta)

## A22 sesiones_caja

**Grano.** Una sesión de una terminal, con operador y fondo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `cerrada_en`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina terminal, operador, inicio, cierre y fondo. Una terminal admite varias sesiones históricas.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** No se duplica el establecimiento. Una sola sesión abierta por terminal es unicidad condicional, no clave del historial.

**Unicidades de alcance restringido.** `(terminal)` para `cerrada_en IS NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a22-sesiones_caja)

## A23 ventas

**Grano.** Una venta por fila y una ruta de canal.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio. Atributos primos `id`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `cliente_pos`, `sesion_caja`, `pedido`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y folio determinan la venta. El pedido identifica a lo sumo una venta en digital. Claves simples en su alcance.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El cliente digital se obtiene de A33. En caja se conserva cliente_pos si se conoce. La venta digital tiene pedido único en su propio subconjunto.

**Unicidades de alcance restringido.** `(pedido)` para `pedido IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a23-ventas)

## A24 detalles_venta

**Grano.** Una línea con cantidad y precio de venta.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(venta, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `venta`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 9 campos de negocio son escalares del DDL. Atributos de negocio opcionales `variante_pos`, `partida_pedido`, `precio_pos`, `descuento_pos`, `impuesto_pos`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(venta, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (venta, número de línea) determinan la fila. La partida A34 identifica la línea en el subconjunto digital bajo la regla de venta única.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La variante digital se obtiene de A34. La cantidad de A24 es la reconocida en venta. Si una regla exige igualdad permanente con la cantidad pedida, esa duplicación se debe revisar. El precio de caja y sus ajustes pertenecen a la línea de venta.

**Unicidades de alcance restringido.** `(partida_pedido)` para `partida_pedido IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a24-detalles_venta)

## A25 pagos_venta

**Grano.** Una aplicación monetaria de pago a una venta.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia_acto)` → todos los atributos de negocio. Atributos primos `id`, `referencia_acto`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Atributos de negocio opcionales `venta_pos`, `metodo_pos`, `importe_pos`, `captura`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y referencia interna global determinan la fila. En digital, la captura aplicada es candidata adicional.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** En POS se conservan venta, medio e importe. En digital los datos se obtienen de la captura y del pedido asociado. La FNBC del tramo depende de conservar una venta por pedido y una aplicación íntegra por captura.

**Unicidades de alcance restringido.** `(captura)` para `captura IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a25-pagos_venta)

## A26 metodos_pago

**Grano.** Un medio de pago por fila.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y código determinan descripción. Son claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Las aplicaciones pertenecen a A25. El borrador justifica las dependencias identificadas si la descripción no se usa como clave alterna.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a26-metodos_pago)

## A27 movimientos_caja

**Grano.** Una entrada o retiro con su motivo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia)` → todos los atributos de negocio. Atributos primos `id`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y referencia global determinan sesión, tipo, importe e instante.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La sesión determina la terminal, que se consulta desde A22. Validar si los pagos en efectivo se concilian desde A25 o A27 para evitar dos efectos sobre caja.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a27-movimientos_caja)

## A28 cortes_caja

**Grano.** Un corte numerado con efectivo contado.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(sesion, numero_corte)` → todos los atributos de negocio. Atributos primos `id`, `sesion`, `numero_corte`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(sesion, numero_corte)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (sesión, número de corte) determinan cantidad e instante. Ambos componentes pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El efectivo esperado se deriva de los actos aplicables al punto de corte. Acordar cómo se fija el límite temporal del cálculo y si hay cortes parciales.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a28-cortes_caja)

## A29 comprobantes_venta

**Grano.** Un comprobante simulado emitido.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio. Atributos primos `id`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y folio determinan venta, tipo y emisión. Ambas claves son simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Tipo y venta solo forman candidata si se limita a un comprobante por tipo. Distinguir el original y los actos correctivos.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a29-comprobantes_venta)

## A30 historial_estado_venta

**Grano.** Una transición de venta con un evento por fila.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(venta, numero_evento)` → todos los atributos de negocio, `(venta, referencia_acto)` → todos los atributos de negocio. Atributos primos `id`, `venta`, `numero_evento`, `referencia_acto`.

**1FN.** Cada fila representa el hecho indicado. Los 8 campos de negocio son escalares del DDL. Atributos de negocio opcionales `actor`, `captura`.

**2FN.** Se comprobaron 4 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(venta, numero_evento)`, `(venta, referencia_acto)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK, (venta, ordinal) y (venta, referencia) determinan estado, instante y procedencia. La clave requiere la cabecera si ordinal y referencia son locales.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El estado anterior se obtiene del evento precedente. Validar si una captura A38 identifica siempre un único evento y si ese evento determina también la venta digital.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a30-historial_estado_venta)

## A31 carritos_compra

**Grano.** Un carrito de una cuenta con fechas propias.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Atributos de negocio opcionales `cerrado_en`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina cuenta y vigencia. Cuenta puede registrar varios carritos históricos.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La unicidad de un carrito activo sería condicional. Cliente se consulta desde A06. Validar carrito invitado antes de cerrar.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a31-carritos_compra)

## A32 articulos_carrito

**Grano.** Una variante acumulada en un carrito.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(carrito, variante)` → todos los atributos de negocio. Atributos primos `id`, `carrito`, `variante`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(carrito, variante)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (carrito, variante) determinan cantidad. Ambos pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Precio y características se consultan desde sus orígenes. Revisar el grano si se permiten líneas con el mismo SKU y condiciones distintas.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a32-articulos_carrito)

## A33 pedidos_online

**Grano.** Un pedido con destino acordado.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio. Atributos primos `id`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y folio determinan cliente, fecha y destino. Ambas simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Los datos del destino conservan la dirección acordada al crear el pedido. El código postal declarado no se usa como determinante único de localidad. Una dependencia externa que impusiera esa regla cambiaría el análisis.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a33-pedidos_online)

## A34 detalles_pedido

**Grano.** Una partida de un pedido.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(pedido, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `pedido`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 9 campos de negocio son escalares del DDL. Atributos de negocio opcionales `cantidad_cancelada_al_cierre`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(pedido, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (pedido, número de línea) determinan SKU y cantidad. Ambos componentes pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** SKU no determina la cantidad. El precio y descuento acordados quedan pendientes de ficha. Si se limita a una línea por SKU, incorporar y comprobar esa candidata.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a34-detalles_pedido)

## A35 historial_estado_pedido

**Grano.** Una transición de pedido, con un origen aplicable.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(pedido, numero_evento)` → todos los atributos de negocio, `(pedido, referencia_acto)` → todos los atributos de negocio. Atributos primos `id`, `pedido`, `numero_evento`, `referencia_acto`.

**1FN.** Cada fila representa el hecho indicado. Los 10 campos de negocio son escalares del DDL. Atributos de negocio opcionales `actor`, `captura`, `envio`, `evento_entrega`.

**2FN.** Se comprobaron 4 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(pedido, numero_evento)`, `(pedido, referencia_acto)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK, (pedido, ordinal) y (pedido, referencia) determinan estado, instante y origen.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Captura y envío pueden determinar el pedido. Un evento B40 también permite recuperarlo por el paquete. Revisar si hace falta distinguir la cabecera almacenada de la deducida por ruta o si se impondrá una candidata única por origen.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a35-historial_estado_pedido)

## A36 reservas_producto

**Grano.** Una reserva temporal de un pedido.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina pedido, creación y vencimiento. Varias reservas pueden corresponder al mismo pedido.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si el vencimiento siempre resulta de una duración fija o de una política versionada, revisar si es derivable o si se debe conservar como decisión histórica.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a36-reservas_producto)

## A37 detalles_reserva

**Grano.** Cantidad apartada por reserva, partida y posición.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(reserva, partida, posicion)` → todos los atributos de negocio. Atributos primos `id`, `reserva`, `partida`, `posicion`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 7 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(reserva, partida, posicion)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (reserva, partida, posición) determinan la cantidad. Si se usa el mismo par en una renovación distinta, la reserva sigue siendo necesaria.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El pedido se verifica entre A36 y A34. El SKU de la posición se obtiene desde B24. Validar si un par parcial determina el total bajo alguna política de distribución.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a37-detalles_reserva)

## A38 transacciones_pago

**Grano.** Una operación de cobro o un intento de restitución en pasarela simulada.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(origen, referencia)` → todos los atributos de negocio. Atributos primos `id`, `origen`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 10 campos de negocio son escalares del DDL. Atributos de negocio opcionales `pedido`, `metodo`, `restitucion`, `importe`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(origen, referencia)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (origen, referencia) determinan el acto. La referencia puede repetirse entre orígenes.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La notificación repetida conserva el mismo acto. En el intento de restitución directa se derivan pedido, medio e importe desde A48 y su captura. Falta validar transiciones y alcance para pagos aplicados.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a38-transacciones_pago)

## A39 resenas_producto

**Grano.** Una reseña de un cliente sobre un producto.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(cliente, producto)` → todos los atributos de negocio. Atributos primos `id`, `cliente`, `producto`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `comentario`, `publicada_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(cliente, producto)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (cliente, producto) determinan calificación y comentario para una reseña por par. Cada componente se repite.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La compra elegible se verifica en las ventas. Versionar reseñas exige revisar la candidata y la fecha de publicación.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a39-resenas_producto)

## A40 listas_deseos

**Grano.** Un producto guardado por un cliente.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(cliente, producto)` → todos los atributos de negocio. Atributos primos `id`, `cliente`, `producto`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(cliente, producto)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (cliente, producto) determinan el instante de guardado. Ambos componentes se repiten.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La fila solo guarda el hecho de guardar el producto. Si se admiten listas múltiples, la lista debe formar parte del grano.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a40-listas_deseos)

## A41 promociones

**Grano.** Una promoción en la vigencia propuesta.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y código determinan nombre e intervalo. Ambas claves son simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si un código puede tener varias ediciones, revisar su candidata y el historial de reglas antes de aprobar FNBC.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a41-promociones)

## A42 reglas_promocion

**Grano.** Una condición numerada dentro de la promoción.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(promocion, numero_regla)` → todos los atributos de negocio. Atributos primos `id`, `promocion`, `numero_regla`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `umbral`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(promocion, numero_regla)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (promoción, número de regla) determinan tipo y parámetro. Ambos componentes se repiten.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Del tipo se obtiene el dominio del parámetro. Si el tipo fija su valor, derivarlo o documentar una regla distinta. Queda por desarrollar qué combina varias condiciones.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a42-reglas_promocion)

## A43 productos_promocion

**Grano.** Una variante elegible para una promoción.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(promocion, variante)` → todos los atributos de negocio. Atributos primos `id`, `promocion`, `variante`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(promocion, variante)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (promoción, variante) identifican la fila. Ambos componentes pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La categoría o producto se obtienen de la variante. La elegibilidad por familia requiere revisar la ruta y su prioridad.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a43-productos_promocion)

## A44 cupones

**Grano.** Un código de cupón asociado a una promoción.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `limite_usos`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y código determinan promoción, límite y emisión. Claves simples con código global.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si el límite siempre viene de la promoción, retirar el dato de cupón o justificar que cada cupón puede fijar uno propio.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a44-cupones)

## A45 redenciones_cupon

**Grano.** Un canje de cupón en una venta.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(cupon, venta)` → todos los atributos de negocio. Atributos primos `id`, `cupon`, `venta`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(cupon, venta)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (cupón, venta) determinan el acto si hay uno por par. Ambos componentes se repiten.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Promoción y cliente se recuperan desde sus orígenes. Las restricciones de vigencia y cupo se comprueban al canjear.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a45-redenciones_cupon)

## A46 devoluciones_venta

**Grano.** Una devolución sobre una venta.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio. Atributos primos `id`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y folio determinan venta, solicitud y estado. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Los pagos y saldos de reembolso se consultan aparte. Revisar cómo conservar cambios de estado físico.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a46-devoluciones_venta)

## A47 detalles_devolucion

**Grano.** Una partida de devolución vinculada a la línea vendida.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(devolucion, partida_venta)` → todos los atributos de negocio. Atributos primos `id`, `devolucion`, `partida_venta`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `cantidad_aceptada`, `inicio_asignacion`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(devolucion, partida_venta)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK y (devolución, partida vendida) determinan cantidades y ordinal de asignación. Para rangos confirmados se propone también (partida vendida, inicio de asignación). Cada componente puede repetirse por separado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La variante y el importe original se obtienen de A24 y sus orígenes. El fin se deriva del inicio y la cantidad aceptada. La ausencia de solapamientos se valida entre filas.

**Unicidades de alcance restringido.** `(partida_venta, inicio_asignacion)` para `inicio_asignacion IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a47-detalles_devolucion)

## A48 reembolsos

**Grano.** Una restitución de pago aplicado o captura sin aplicar.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia)` → todos los atributos de negocio. Atributos primos `id`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 10 campos de negocio son escalares del DDL. Atributos de negocio opcionales `pago`, `captura_sin_aplicar`, `devolucion`, `evento_cancelacion`, `importe`, `motivo_conciliacion`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y referencia global determinan los datos del acto. En la ruta directa, la captura única identifica la restitución íntegra.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Los datos de la restitución directa se obtienen desde su captura A38. En el reembolso aplicado se conserva el pago y la devolución o el evento de cancelación que lo origina.

**Unicidades de alcance restringido.** `(captura_sin_aplicar)` para `captura_sin_aplicar IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a48-reembolsos)

## A49 programas_fidelizacion

**Grano.** Un programa de fidelización por fila.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y código determinan nombre y estado. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si las reglas tienen ediciones, su vigencia requiere representación histórica. La afiliación pertenece a A06 en el alcance inicial.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a49-programas_fidelizacion)

## A50 movimientos_puntos

**Grano.** Un cambio confirmado de puntos.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia)` → todos los atributos de negocio. Atributos primos `id`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK y referencia global determinan cuenta, tipo, variación e instante. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Programa y saldo se consultan desde A06 y los movimientos vigentes. La FK por tipo de acto sigue pendiente.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-A.md#a50-movimientos_puntos)
