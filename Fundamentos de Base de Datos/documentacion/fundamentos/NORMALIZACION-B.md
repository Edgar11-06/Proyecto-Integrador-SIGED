# Normalización de Logística

[Método y demostraciones de descomposición](NORMALIZACION.md) · [Diccionario definitivo](DICCIONARIO-B.md)

El cierre de atributos se calcula con las dependencias globales de identificación del DDL. La revisión semántica de cada ficha amplía ese resultado con el grano y el alcance de negocio. La FK por sí sola no impone una dependencia entre dos atributos de la hija.

## B01 proveedores

**Grano.** Un proveedor, con nombre y estado propios.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código identifica razón social y estado. Clave simple.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si se usa un identificador fiscal, acordar su alcance y probar si también identifica al proveedor.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b01-proveedores)

## B02 contactos_proveedor

**Grano.** Un contacto con un medio y un valor.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(proveedor, medio, valor)` → todos los atributos de negocio. Atributos primos `id`, `proveedor`, `medio`, `valor`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 7 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(proveedor, medio, valor)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** El par medio–valor puede repetirse por proveedor. La candidata (proveedor,medio,valor) exige que no se comparta entre contactos.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si el mismo medio y valor identifican al contacto en todo el sistema, la candidata propuesta sobra. Validar política antes de cerrar.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b02-contactos_proveedor)

## B03 direcciones_proveedor

**Grano.** Un domicilio del proveedor.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(proveedor, alias)` → todos los atributos de negocio. Atributos primos `id`, `proveedor`, `alias`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(proveedor, alias)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (proveedor,alias) determina ubicación declarada. Ambos componentes pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Revisar si el código postal determina localidad bajo el catálogo o si se conserva el dato declarado.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b03-direcciones_proveedor)

## B04 contratos_proveedor

**Grano.** Un contrato de un proveedor.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(proveedor, folio)` → todos los atributos de negocio. Atributos primos `id`, `proveedor`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `fin`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(proveedor, folio)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (proveedor,folio) determina vigencia y estado si el folio es local.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si el folio es global, ajustar la candidata. Las condiciones individuales se registran en B10.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b04-contratos_proveedor)

## B05 productos_proveedor

**Grano.** Una oferta de variante de un proveedor.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(proveedor, variante)` → todos los atributos de negocio, `(proveedor, sku_proveedor)` → todos los atributos de negocio. Atributos primos `id`, `proveedor`, `variante`, `sku_proveedor`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 4 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(proveedor, variante)`, `(proveedor, sku_proveedor)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (proveedor,variante) determina SKU del proveedor si hay una sola oferta identificable por par.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Verificar si (proveedor,SKU del proveedor) también identifica variante y si varias vigencias requieren otro grano.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b05-productos_proveedor)

## B06 cotizaciones_proveedor

**Grano.** Una cotización de proveedor.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(proveedor, referencia)` → todos los atributos de negocio. Atributos primos `id`, `proveedor`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `vence_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(proveedor, referencia)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (proveedor,referencia) determina emisión, vigencia y moneda.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Confirmar alcance de la referencia. Los precios y cantidades de renglón pertenecen a B07.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b06-cotizaciones_proveedor)

## B07 detalles_cotizacion_proveedor

**Grano.** Un renglón de cotización.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(cotizacion, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `cotizacion`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(cotizacion, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (cotización,número de línea) determina variante, cantidad y costo. Cada componente se repite.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La moneda viene de B06. Revisar si puede repetirse un SKU con otra condición antes de imponer unicidad por variante.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b07-detalles_cotizacion_proveedor)

## B08 evaluaciones_proveedor

**Grano.** Un resultado de evaluación.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `observacion`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina proveedor, evaluador, instante, puntuación y observación.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Definir si una combinación de proveedor, período y evaluador también identifica el resultado. Sin esa regla solo se justifica la candidata técnica.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b08-evaluaciones_proveedor)

## B09 documentos_proveedor

**Grano.** Un documento del proveedor.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(proveedor, referencia)` → todos los atributos de negocio. Atributos primos `id`, `proveedor`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Atributos de negocio opcionales `emitido_el`, `vence_el`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(proveedor, referencia)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (proveedor,referencia) determina clase, fechas y recurso si la referencia es única dentro del proveedor.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si el emisor reutiliza referencias por clase, incluirla en la clave. Verificar si fechas dependen de metadatos del recurso.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b09-documentos_proveedor)

## B10 condiciones_comerciales_proveedor

**Grano.** Una condición contractual con un valor e intervalo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(contrato, tipo, desde)` → todos los atributos de negocio. Atributos primos `id`, `contrato`, `tipo`, `desde`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `hasta`.

**2FN.** Se comprobaron 7 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(contrato, tipo, desde)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (contrato,tipo,desde) determina valor y fin si hay una condición por tipo e inicio.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El tipo define el dominio. Si el valor es deducible de otra condición o un parámetro representa varios valores, revisar el grano.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b10-condiciones_comerciales_proveedor)

## B11 solicitudes_compra

**Grano.** Una solicitud de compra.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio. Atributos primos `id`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `presentada_en`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Folio identifica solicitante, presentación y estado. Candidata simple.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El estado corresponde a la solicitud. Confirmar si se deriva de sus autorizaciones o se preservan transiciones propias.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b11-solicitudes_compra)

## B12 detalles_solicitud_compra

**Grano.** Una línea solicitada.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(solicitud, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `solicitud`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(solicitud, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (solicitud,número de línea) determina variante y cantidad. Ambos pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Variante no determina cantidad. Decidir dónde registrar la cantidad autorizada si difiere de la solicitada.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b12-detalles_solicitud_compra)

## B13 ordenes_compra

**Grano.** Una revisión de orden.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio, numero_revision)` → todos los atributos de negocio. Atributos primos `id`, `folio`, `numero_revision`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Atributos de negocio opcionales `presentada_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(folio, numero_revision)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (folio,número de revisión) determina proveedor, preparador, presentación y estado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La política se obtiene por vigencia. Si el proveedor queda fijo por folio, revisar la dependencia parcial. Sustitución de orden emitida pendiente de aprobación.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b13-ordenes_compra)

## B14 detalles_orden_compra

**Grano.** Una línea de revisión.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(revision, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `revision`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Atributos de negocio opcionales `solicitud`, `variante_directa`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(revision, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (revisión,número de línea) determina origen y cantidad y costo pactados.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La variante de la ruta con solicitud se obtiene de B12. La compra directa conserva variante_directa. El CHECK impone exclusividad y cada ruta se estudia por separado.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b14-detalles_orden_compra)

## B15 aprobaciones_compra

**Grano.** Una decisión por nivel y revisión.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(revision, nivel)` → todos los atributos de negocio. Atributos primos `id`, `revision`, `nivel`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(revision, nivel)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (revisión,nivel) determina aprobador, resultado e instante. Ningún componente solo identifica la decisión.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El nivel expresa el orden. Si se admiten decisiones repetidas en un nivel, la candidata deja de identificar una fila.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b15-aprobaciones_compra)

## B16 recepciones_compra

**Grano.** Una recepción de compra.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(revision, referencia)` → todos los atributos de negocio. Atributos primos `id`, `revision`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `confirmada_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(revision, referencia)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (revisión,referencia) determina el acto de recepción. La revisión admite varias fracciones.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El proveedor se obtiene desde B13. Acordar si se permite más de una contabilización por recepción.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b16-recepciones_compra)

## B17 detalles_recepcion

**Grano.** Un resultado de recepción de una partida de compra.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(recepcion, partida_orden)` → todos los atributos de negocio. Atributos primos `id`, `recepcion`, `partida_orden`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `aceptada`, `rechazada`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(recepcion, partida_orden)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (recepción,partida de orden) determina aceptadas y rechazadas. Cada componente puede repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El total recibido al cierre se deduce de ambas cantidades. La pertenencia a la misma revisión es un control de integridad adicional.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b17-detalles_recepcion)

## B18 partidas_factura_proveedor

**Grano.** Un renglón de factura o nota.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(documento, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `documento`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 8 campos de negocio son escalares del DDL. Atributos de negocio opcionales `linea_original`, `detalle_devuelto`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(documento, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (documento,número de línea) determina cantidades, importes y origen correctivo. Ambos componentes pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Moneda se obtiene del documento. Si la nota fija el precio desde el renglón original, distinguir el precio declarado del ajustado.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b18-partidas_factura_proveedor)

## B19 facturas_proveedor

**Grano.** Una factura o documento correctivo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 9 campos de negocio son escalares del DDL. Atributos de negocio opcionales `proveedor`, `moneda`, `vence_el`, `factura_original`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Proveedor efectivo, clase y referencia completa identifican el documento bajo la regla propuesta; la PK determina la fila.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La nota obtiene proveedor y moneda de la factura original. Los totales declarados se distinguen del cálculo. La unicidad cruza ambas rutas.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b19-facturas_proveedor)

## B20 conciliaciones_factura_compra

**Grano.** Un acto de aplicación o reversión.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia)` → todos los atributos de negocio. Atributos primos `id`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 11 campos de negocio son escalares del DDL. Atributos de negocio opcionales `partida_factura`, `detalle_recepcion`, `cantidad`, `aplicacion_original`, `motivo`, `linea_correctiva`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Referencia de acto única además de la PK. La aplicación original identifica la reversión total en su subconjunto. Claves simples.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La reversión obtiene cantidad y padres del original. Reversiones parciales exigirían revisar la candidata. Se conserva el acto correctivo por separado.

**Unicidades de alcance restringido.** `(aplicacion_original)` para `aplicacion_original IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b20-conciliaciones_factura_compra)

## B21 almacenes

**Grano.** Un almacén de un establecimiento.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(establecimiento, codigo)` → todos los atributos de negocio. Atributos primos `id`, `establecimiento`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(establecimiento, codigo)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (establecimiento,código) determina nombre si el código es local.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Tipo de establecimiento se consulta en C01. Revisar códigos globales antes de fijar la candidata.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b21-almacenes)

## B22 zonas_almacen

**Grano.** Una zona del almacén.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(almacen, codigo)` → todos los atributos de negocio. Atributos primos `id`, `almacen`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(almacen, codigo)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (almacén,código) determina el nombre. Cada componente puede repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El establecimiento se obtiene por B21. No se identifica otra dependencia en el tramo.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b22-zonas_almacen)

## B23 ubicaciones_almacen

**Grano.** Una ubicación de una zona.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(zona, codigo)` → todos los atributos de negocio. Atributos primos `id`, `zona`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(zona, codigo)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (zona,código) determina la ubicación y su estado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El almacén se obtiene desde B22. Revisar si el código ya identifica toda la ubicación.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b23-ubicaciones_almacen)

## B24 existencias_inventario

**Grano.** Una posición sin lote por SKU o una posición por lote.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Atributos de negocio opcionales `variante`, `lote`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** (ubicación,variante) sin lote, o (ubicación,lote) con lote, identifica la posición. Ubicación y origen pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La variante de una posición con lote se deriva de B25. En la ruta sin lote se informa variante. La fila identifica una posición y el saldo se calcula con movimientos.

**Unicidades de alcance restringido.** `(ubicacion, variante)` para `variante IS NOT NULL`; `(ubicacion, lote)` para `lote IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b24-existencias_inventario)

## B25 lotes_inventario

**Grano.** Un lote de una variante.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(variante, codigo_lote)` → todos los atributos de negocio. Atributos primos `id`, `variante`, `codigo_lote`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `fabricado_el`, `vence_el`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(variante, codigo_lote)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (variante,código de lote) determina fechas si el código es local al SKU.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si otro origen fija fabricante o fechas, revisar esas dependencias y si se necesita distinguir lotes de proveedor.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b25-lotes_inventario)

## B26 movimientos_inventario

**Grano.** Una contabilización de inventario.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 13 campos de negocio son escalares del DDL. Atributos de negocio opcionales `envio`, `recepcion`, `venta_pos`, `transferencia`, `etapa_transferencia`, `devolucion_cliente`, `devolucion_proveedor`, `ajuste`, `merma_recuperada`, `movimiento_original`, `referencia_confirmacion`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Cada ruta usa un origen único o el par origen–referencia. La etapa de transferencia pertenece al acto.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Una cabecera conserva el acto de origen que corresponde a su ruta. Los índices parciales describen candidatas por origen y por confirmación. Las referencias de rutas distintas no forman una clave global común.

**Unicidades de alcance restringido.** `(envio)` para `envio IS NOT NULL`; `(recepcion)` para `recepcion IS NOT NULL`; `(venta_pos)` para `venta_pos IS NOT NULL`; `(ajuste)` para `ajuste IS NOT NULL`; `(movimiento_original)` para `movimiento_original IS NOT NULL`; `(transferencia, referencia_confirmacion)` para `transferencia IS NOT NULL AND referencia_confirmacion IS NOT NULL`; `(devolucion_cliente, referencia_confirmacion)` para `devolucion_cliente IS NOT NULL AND referencia_confirmacion IS NOT NULL`; `(devolucion_proveedor, referencia_confirmacion)` para `devolucion_proveedor IS NOT NULL AND referencia_confirmacion IS NOT NULL`; `(merma_recuperada, referencia_confirmacion)` para `merma_recuperada IS NOT NULL AND referencia_confirmacion IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b26-movimientos_inventario)

## B27 detalles_movimiento_inventario

**Grano.** Un tramo aplicado a una posición.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 13 campos de negocio son escalares del DDL. Atributos de negocio opcionales `cantidad`, `movimiento`, `posicion`, `asignacion`, `detalle_reserva`, `detalle_recepcion`, `partida_venta`, `partida_transferencia`, `tramo_salida`, `detalle_devolucion_cliente`, `detalle_devolucion_proveedor`, `tramo_original`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Candidatas por ruta, desde origen único hasta cabecera, partida y posición. Verificar que los repartos hagan necesarios los componentes.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** En despacho, detalle_reserva permite recuperar la posición. En recepción y venta de caja la cabecera se obtiene de la procedencia. Para una reversión íntegra, tramo_original identifica el hecho previo. En las rutas de transferencia, la cabecera y la partida o tramo deben pertenecer a la misma transferencia. Los identificadores retenidos conservan el vínculo operativo y sus comprobaciones de coherencia. La FNBC semántica de esas rutas requiere separar cualquier atributo que una regla operativa determine desde una parte propia de su clave condicional. Se presenta por separado del resultado global por PK.

**Unicidades de alcance restringido.** `(asignacion, detalle_reserva)` para `asignacion IS NOT NULL AND detalle_reserva IS NOT NULL`; `(detalle_recepcion, posicion)` para `detalle_recepcion IS NOT NULL AND posicion IS NOT NULL`; `(partida_venta, posicion)` para `partida_venta IS NOT NULL AND posicion IS NOT NULL`; `(movimiento, partida_transferencia, posicion)` para `movimiento IS NOT NULL AND partida_transferencia IS NOT NULL AND posicion IS NOT NULL`; `(movimiento, tramo_salida, posicion)` para `movimiento IS NOT NULL AND tramo_salida IS NOT NULL AND posicion IS NOT NULL`; `(movimiento, detalle_devolucion_cliente, posicion)` para `movimiento IS NOT NULL AND detalle_devolucion_cliente IS NOT NULL AND posicion IS NOT NULL`; `(movimiento, detalle_devolucion_proveedor, posicion)` para `movimiento IS NOT NULL AND detalle_devolucion_proveedor IS NOT NULL AND posicion IS NOT NULL`; `(tramo_original)` para `tramo_original IS NOT NULL`; `(movimiento)` para `movimiento IS NOT NULL AND posicion IS NULL`; `(movimiento, posicion)` para `movimiento IS NOT NULL AND posicion IS NOT NULL AND partida_transferencia IS NULL AND tramo_salida IS NULL AND detalle_devolucion_cliente IS NULL AND detalle_devolucion_proveedor IS NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b27-detalles_movimiento_inventario)

## B28 conteos_fisicos

**Grano.** Una sesión de conteo.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(almacen, referencia)` → todos los atributos de negocio. Atributos primos `id`, `almacen`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `cerrada_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(almacen, referencia)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (almacén,referencia) determina inicio y cierre si la referencia es local.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El establecimiento se obtiene del almacén. Si las sesiones pueden abarcar varios almacenes, revisar el grano.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b28-conteos_fisicos)

## B29 detalles_conteo_fisico

**Grano.** Un resultado de conteo de una posición.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(conteo, posicion)` → todos los atributos de negocio. Atributos primos `id`, `conteo`, `posicion`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(conteo, posicion)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (conteo,posición) determina cantidad observada e instante cuando hay un resultado por sesión y posición.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Reconteos múltiples requieren distinguir intentos. Si se guarda un saldo esperado, debe representar el corte del conteo y no un saldo actual repetido.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b29-detalles_conteo_fisico)

## B30 ajustes_inventario

**Grano.** Una aplicación de ajuste autorizada.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Atributos de negocio opcionales `aprobacion`, `merma`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** La aprobación directa o la merma identifica a lo sumo un ajuste en su ruta. Candidatas simples condicionadas.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Tipo, posición y efecto se obtienen desde la autorización o la merma. El instante confirmado corresponde al acto.

**Unicidades de alcance restringido.** `(aprobacion)` para `aprobacion IS NOT NULL`; `(merma)` para `merma IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b30-ajustes_inventario)

## B31 transferencias_inventario

**Grano.** Una solicitud de traslado.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina almacenes de origen y destino e instante. Otra referencia de negocio está pendiente.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El avance se calcula desde partidas y movimientos. Confirmar los estados que representan decisiones propias.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b31-transferencias_inventario)

## B32 detalles_transferencia

**Grano.** Una línea de transferencia.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(transferencia, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `transferencia`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(transferencia, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (transferencia,número de línea) determina variante y cantidad. Ambos componentes pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si se permite una sola línea por SKU, comprobar esa candidata adicional. El tránsito se obtiene desde B26–B27 y B44.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b32-detalles_transferencia)

## B33 envios

**Grano.** Un envío.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia)` → todos los atributos de negocio. Atributos primos `id`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `pedido`, `asignacion_transporte`, `despachado_en`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Referencia identifica pedido y despacho si es global. Cada pedido puede generar varios envíos.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** No trasladar comprador o variante desde pedido y partidas. Precisar qué orígenes además del pedido admite el envío.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b33-envios)

## B34 paquetes_envio

**Grano.** Un paquete de un envío.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(envio, numero_paquete)` → todos los atributos de negocio. Atributos primos `id`, `envio`, `numero_paquete`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(envio, numero_paquete)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (envío,número de paquete) identifica el bulto. Cada componente puede repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Pedido proviene del envío. Las cantidades por SKU se obtienen de B50. Si el número de paquete es global, revisar minimalidad.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b34-paquetes_envio)

## B35 rutas_distribucion

**Grano.** Una edición de una ruta de distribución.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo, numero_edicion)` → todos los atributos de negocio. Atributos primos `id`, `codigo`, `numero_edicion`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(codigo, numero_edicion)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (código, edición) determina nombre y estado. Código puede repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Las paradas se registran por edición. Si nombre es fijo para todo el código, revisar la dependencia antes de aprobar.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b35-rutas_distribucion)

## B36 paradas_ruta

**Grano.** Una parada numerada dentro de la ruta.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(ruta, ordinal)` → todos los atributos de negocio. Atributos primos `id`, `ruta`, `ordinal`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `establecimiento`, `destino`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(ruta, ordinal)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (ruta,ordinal) determina el destino. Tanto ruta como ordinal pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si C01 determina la dirección de una parada interna, derivarla salvo que se preserve un destino operativo distinto.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b36-paradas_ruta)

## B37 vehiculos

**Grano.** Un vehículo de transporte.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(codigo)` → todos los atributos de negocio. Atributos primos `id`, `codigo`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Código identifica referencia y estado. Validar si la referencia de unidad también es candidata.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si se vincula a C10, revisar cuáles atributos pertenecen al activo y cuáles a la habilitación de transporte.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b37-vehiculos)

## B38 conductores

**Grano.** Un conductor habilitado.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(empleado)` → todos los atributos de negocio. Atributos primos `id`, `empleado`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Atributos de negocio opcionales `vence_el`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK identifica la habilitación. Si hay una ficha por empleado, empleado es candidata del subconjunto interno.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Los datos personales del empleado vienen de C11. Definir historial de habilitaciones y conductores externos.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b38-conductores)

## B39 asignaciones_transporte

**Grano.** Una asignación de ruta, vehículo y conductor.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `hasta`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina ruta, vehículo, conductor e intervalo. Falta acordar la clave de negocio por ventana y ámbito.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Ningún actor fija por sí solo la ruta. El control de solapamientos es adicional. Falta fijar vínculo con despachos.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b39-asignaciones_transporte)

## B40 seguimientos_envio

**Grano.** Un evento de traslado o resultado de entrega.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(origen, referencia_evento)` → todos los atributos de negocio. Atributos primos `id`, `origen`, `referencia_evento`.

**1FN.** Cada fila representa el hecho indicado. Los 8 campos de negocio son escalares del DDL. Atributos de negocio opcionales `envio`, `paquete`, `aprobacion_correccion`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(origen, referencia_evento)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (origen,referencia_evento) identifica el acto si la referencia es local al origen. Ambos componentes pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** El envío de un evento de paquete se obtiene de B34. Un único éxito por paquete es unicidad de un subconjunto, no del historial.

**Unicidades de alcance restringido.** `(aprobacion_correccion)` para `aprobacion_correccion IS NOT NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b40-seguimientos_envio)

## B41 inspecciones_calidad

**Grano.** Una inspección de calidad.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(referencia)` → todos los atributos de negocio. Atributos primos `id`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 8 campos de negocio son escalares del DDL. Atributos de negocio opcionales `cerrada_en`, `recepcion`, `devolucion`, `posicion`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Referencia identifica inspector e intervalo si se confirma su alcance global.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La procedencia según tipo se debe especificar. Si el origen fija un atributo ya guardado, revisar si debe derivarse.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b41-inspecciones_calidad)

## B42 detalles_inspeccion

**Grano.** Un resultado consolidado por partida o por inspección de posición.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(inspeccion, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `inspeccion`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 7 campos de negocio son escalares del DDL. Atributos de negocio opcionales `detalle_recepcion`, `detalle_devolucion`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(inspeccion, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (inspección,número de línea) y las candidatas condicionales según el origen identifican cantidad y resultado.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La variante se obtiene del origen. Una reinspección crea otra B41.

**Unicidades de alcance restringido.** `(inspeccion, detalle_recepcion)` para `detalle_recepcion IS NOT NULL`; `(inspeccion, detalle_devolucion)` para `detalle_devolucion IS NOT NULL`; `(inspeccion)` para `detalle_recepcion IS NULL AND detalle_devolucion IS NULL`. Cada conjunto identifica la fila en el ámbito señalado. Para la forma normal semántica del subtipo se revisan además los determinantes parciales propios de la ruta.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b42-detalles_inspeccion)

## B43 incidencias_inventario

**Grano.** Un caso de anomalía con origen principal.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio. Atributos primos `id`.

**1FN.** Cada fila representa el hecho indicado. Los 12 campos de negocio son escalares del DDL. Atributos de negocio opcionales `recepcion`, `detalle_recepcion`, `posicion`, `conteo`, `inspeccion`, `tramo`.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** PK determina autor, tipo, estado, instante, descripción y referencia aplicable. Un origen puede tener varias incidencias.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si el tipo solo indica qué FK tiene valor, revisar su derivación. Si clasifica la anomalía, distinguirlo de la procedencia. Cantidad aceptada pertenece a B17.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b43-incidencias_inventario)

## B44 mermas_inventario

**Grano.** Una pérdida confirmada.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(aprobacion)` → todos los atributos de negocio. Atributos primos `id`, `aprobacion`.

**1FN.** Cada fila representa el hecho indicado. Los 3 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** La aprobación es candidata simple adicional bajo el alcance de un acto por autorización.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Tipo, posición o tramo, cantidad y motivo se obtienen de C43 por C44. El instante pertenece al acto confirmado.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b44-mermas_inventario)

## B45 devoluciones_proveedor

**Grano.** Una devolución confirmable a proveedor.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(proveedor, folio)` → todos los atributos de negocio. Atributos primos `id`, `proveedor`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Atributos de negocio opcionales `confirmada_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(proveedor, folio)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (proveedor,folio) determina la cabecera si el folio es local.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Confirmar si el proveedor es un dato propio de la autorización o se obtiene de todas las recepciones devueltas.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b45-devoluciones_proveedor)

## B46 detalles_devolucion_proveedor

**Grano.** Una partida de devolución a proveedor.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(devolucion, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `devolucion`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(devolucion, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (devolución,número de línea) determina recepción y cantidad. Ambos se repiten entre líneas válidas.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La variante se obtiene desde B17. El límite acumulado y la coherencia del proveedor se validan al confirmar.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b46-detalles_devolucion_proveedor)

## B47 ordenes_reposicion

**Grano.** Una orden de reposición.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(folio)` → todos los atributos de negocio. Atributos primos `id`, `folio`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Las candidatas globales son simples. En la cobertura de identificación no hay dependencia de un atributo no primo sobre parte de una candidata. **Contraste de negocio.** Folio identifica destino, fecha y estado. Clave simple.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Precisar qué parte del estado describe decisiones propias y qué parte viene de compra o transferencia.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b47-ordenes_reposicion)

## B48 detalles_reposicion

**Grano.** Una línea de reposición.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(reposicion, numero_linea)` → todos los atributos de negocio. Atributos primos `id`, `reposicion`, `numero_linea`.

**1FN.** Cada fila representa el hecho indicado. Los 5 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(reposicion, numero_linea)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (reposición,número de línea) determina variante y cantidad. Ningún componente por sí solo identifica la línea.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si se permite un solo renglón por SKU, agregar y revisar la candidata correspondiente.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b48-detalles_reposicion)

## B49 mantenimientos_almacen

**Grano.** Un mantenimiento de almacén.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(almacen, referencia)` → todos los atributos de negocio. Atributos primos `id`, `almacen`, `referencia`.

**1FN.** Cada fila representa el hecho indicado. Los 6 campos de negocio son escalares del DDL. Atributos de negocio opcionales `terminado_en`.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(almacen, referencia)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** (almacén,referencia) identifica fechas y descripción si la referencia es local.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** Si se vincula a un activo C10, definir cuándo el activo determina el almacén y cuándo se registra la ubicación del trabajo.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b49-mantenimientos_almacen)

## B50 partidas_paquete

**Grano.** Una cantidad de la partida empacada.

**Dependencias globales de identificación.** `(id)` → todos los atributos de negocio, `(paquete, partida)` → todos los atributos de negocio. Atributos primos `id`, `paquete`, `partida`.

**1FN.** Cada fila representa el hecho indicado. Los 4 campos de negocio son escalares del DDL. Todos los atributos de negocio son obligatorios.

**2FN.** Se comprobaron 3 subconjuntos propios distintos de las candidatas para la cobertura de identificación, incluidas las compuestas `(paquete, partida)`. Ningún subconjunto propio determina un atributo no primo en esa cobertura. **Contraste de negocio.** PK id y candidata UNIQUE (paquete, partida). El par completo determina cantidad; paquete y partida pueden repetirse.

**3FN.** Las dependencias de identificación globales tienen superclave como determinante. **Contraste de dependencias transitivas.** La PK id identifica la asignación. El par paquete y partida es una clave candidata. Una partida puede repartirse en varios paquetes y cada paquete puede alojar varias partidas. La cantidad pertenece a la asociación completa. No se guarda aquí el SKU o la cabecera del pedido.

**FNBC de la proyección de negocio.** Los determinantes de la cobertura global comprobada son superclaves. El dictamen semántico se limita al grano y a las condiciones de negocio indicadas en la ficha.

**Relación con auditoría.** La vigencia se calcula al consultar `aud_eliminado_en IS NULL`. La relación almacenada contiene el actor y el instante de la baja. La proyección de consulta añade `aud_activo` como valor derivado. Véase la [demostración transversal](NORMALIZACION.md).

[Atributos y restricciones físicas](DICCIONARIO-B.md#b50-partidas_paquete)
