# Revisión individual de normalización de Logística

Complementa el [diccionario preliminar](DICCIONARIO-LOGISTICA.md). Cada fila identifica el grano que sustenta 1FN, las claves que requieren comprobar 2FN y las dependencias que afectan 3FN y FNBC. La PK técnica determina los atributos almacenados en cada ficha que la usa. B50 usa PK id y conserva la candidata compuesta (paquete, partida). La existencia de una PK no prueba FNBC.

## B01–B10 — Proveedores

| ID | Grano y 1FN | Candidatas y 2FN | Revisión de 3FN y FNBC |
|---|---|---|---|
| B01 | Un proveedor, con nombre y estado propios. | Código identifica razón social y estado. Clave simple. | Si se usa un identificador fiscal, acordar su alcance y probar si también identifica al proveedor. |
| B02 | Un contacto con un medio y un valor. | El par medio–valor puede repetirse por proveedor. La candidata (proveedor,medio,valor) exige que no se comparta entre contactos. | Si el mismo medio y valor identifican al contacto en todo el sistema, la candidata propuesta sobra. Validar política antes de cerrar. |
| B03 | Un domicilio del proveedor. | (proveedor,alias) determina ubicación declarada. Ambos componentes pueden repetirse. | Revisar si el código postal determina localidad bajo el catálogo o si se conserva el dato declarado. |
| B04 | Un contrato de un proveedor. | (proveedor,folio) determina vigencia y estado si el folio es local. | Si el folio es global, ajustar la candidata. Las condiciones individuales se registran en B10. |
| B05 | Una oferta de variante de un proveedor. | (proveedor,variante) determina SKU del proveedor si hay una sola oferta identificable por par. | Verificar si (proveedor,SKU del proveedor) también identifica variante y si varias vigencias requieren otro grano. |
| B06 | Una cotización de proveedor. | (proveedor,referencia) determina emisión, vigencia y moneda. | Confirmar alcance de la referencia. Los precios y cantidades de renglón pertenecen a B07. |
| B07 | Un renglón de cotización. | (cotización,número de línea) determina variante, cantidad y costo. Cada componente se repite. | La moneda viene de B06. Revisar si puede repetirse un SKU con otra condición antes de imponer unicidad por variante. |
| B08 | Un resultado de evaluación. | PK determina proveedor, evaluador, instante, puntuación y observación. | Definir si una combinación de proveedor, período y evaluador también identifica el resultado. Sin esa regla solo se justifica la candidata técnica. |
| B09 | Un documento del proveedor. | (proveedor,referencia) determina clase, fechas y recurso si la referencia es única dentro del proveedor. | Si el emisor reutiliza referencias por clase, incluirla en la clave. Verificar si fechas dependen de metadatos del recurso. |
| B10 | Una condición contractual con un valor e intervalo. | (contrato,tipo,desde) determina valor y fin si hay una condición por tipo e inicio. | El tipo define el dominio. Si el valor es deducible de otra condición o un parámetro representa varios valores, revisar el grano. |

## B11–B20 — Compras y recepción

| ID | Grano y 1FN | Candidatas y 2FN | Revisión de 3FN y FNBC |
|---|---|---|---|
| B11 | Una solicitud de compra. | Folio identifica solicitante, presentación y estado. Candidata simple. | El estado corresponde a la solicitud. Confirmar si se deriva de sus autorizaciones o se preservan transiciones propias. |
| B12 | Una línea solicitada. | (solicitud,número de línea) determina variante y cantidad. Ambos pueden repetirse. | Variante no determina cantidad. Decidir dónde registrar la cantidad autorizada si difiere de la solicitada. |
| B13 | Una revisión de orden. | (folio,número de revisión) determina proveedor, preparador, presentación y estado. | La política se obtiene por vigencia. Si el proveedor queda fijo por folio, revisar la dependencia parcial. Sustitución de orden emitida pendiente de aprobación. |
| B14 | Una línea de revisión. | (revisión,número de línea) determina origen y cantidad y costo pactados. | El SKU se obtiene de B12 en compras originadas por solicitud; la ruta directa guarda su FK. Si la revisión fija costo por SKU, revisar el determinante adicional. |
| B15 | Una decisión por nivel y revisión. | (revisión,nivel) determina aprobador, resultado e instante. Ningún componente solo identifica la decisión. | El nivel expresa el orden. Si se admiten decisiones repetidas en un nivel, la candidata deja de identificar una fila. |
| B16 | Una recepción de compra. | (revisión,referencia) determina el acto de recepción. La revisión admite varias fracciones. | El proveedor se obtiene desde B13. Acordar si se permite más de una contabilización por recepción. |
| B17 | Un resultado de recepción de una partida de compra. | (recepción,partida de orden) determina aceptadas y rechazadas. Cada componente puede repetirse. | El total recibido al cierre se deduce de ambas cantidades. La pertenencia a la misma revisión es un control de integridad adicional. |
| B18 | Un renglón de factura o nota. | (documento,número de línea) determina cantidades, importes y origen correctivo. Ambos componentes pueden repetirse. | Moneda se obtiene del documento. Si la nota fija el precio desde el renglón original, distinguir el precio declarado del ajustado. |
| B19 | Una factura o documento correctivo. | Proveedor efectivo, clase y referencia completa identifican el documento bajo la regla propuesta; la PK determina la fila. | La nota obtiene proveedor y moneda de la factura original. Los totales declarados se distinguen del cálculo. La unicidad cruza ambas rutas. |
| B20 | Un acto de aplicación o reversión. | Referencia de acto única además de la PK. La aplicación original identifica la reversión total en su subconjunto. Claves simples. | La reversión obtiene cantidad y padres del original. Reversiones parciales exigirían revisar la candidata. Se conserva el acto correctivo por separado. |

## B21–B30 — Almacenes e inventarios

| ID | Grano y 1FN | Candidatas y 2FN | Revisión de 3FN y FNBC |
|---|---|---|---|
| B21 | Un almacén de un establecimiento. | (establecimiento,código) determina nombre si el código es local. | Tipo de establecimiento se consulta en C01. Revisar códigos globales antes de fijar la candidata. |
| B22 | Una zona del almacén. | (almacén,código) determina el nombre. Cada componente puede repetirse. | El establecimiento se obtiene por B21. No se identifica otra dependencia en el tramo. |
| B23 | Una ubicación de una zona. | (zona,código) determina la ubicación y su estado. | El almacén se obtiene desde B22. Revisar si el código ya identifica toda la ubicación. |
| B24 | Una posición sin lote por SKU o una posición por lote. | (ubicación,variante) sin lote, o (ubicación,lote) con lote, identifica la posición. Ubicación y origen pueden repetirse. | Con lote la variante se deriva de B25. El saldo proviene del libro. Verificar la unicidad en ambos gestores y la política de lote. |
| B25 | Un lote de una variante. | (variante,código de lote) determina fechas si el código es local al SKU. | Si otro origen fija fabricante o fechas, revisar esas dependencias y si se necesita distinguir lotes de proveedor. |
| B26 | Una contabilización de inventario. | Cada ruta usa un origen único o el par origen–referencia. La etapa de transferencia pertenece al acto. | La clase se obtiene del origen. La etapa de transferencia se almacena porque una transferencia admite varias. Mantener la referencia local si se conserva la candidata compuesta. |
| B27 | Un tramo aplicado a una posición. | Candidatas por ruta, desde origen único hasta cabecera, partida y posición. Verificar que los repartos hagan necesarios los componentes. | Obtener cabecera, posición o cantidad del origen cuando se deduzcan. Validar los límites transaccionales y FNBC de las rutas en conjunto. |
| B28 | Una sesión de conteo. | (almacén,referencia) determina inicio y cierre si la referencia es local. | El establecimiento se obtiene del almacén. Si las sesiones pueden abarcar varios almacenes, revisar el grano. |
| B29 | Un resultado de conteo de una posición. | (conteo,posición) determina cantidad observada e instante cuando hay un resultado por sesión y posición. | Reconteos múltiples requieren distinguir intentos. Si se guarda un saldo esperado, debe representar el corte del conteo y no un saldo actual repetido. |
| B30 | Una aplicación de ajuste autorizada. | La aprobación directa o la merma identifica a lo sumo un ajuste en su ruta. Candidatas simples condicionadas. | Tipo, posición y efecto se obtienen desde la autorización o la merma. El instante confirmado corresponde al acto. |

## B31–B40 — Distribución y transporte

| ID | Grano y 1FN | Candidatas y 2FN | Revisión de 3FN y FNBC |
|---|---|---|---|
| B31 | Una solicitud de traslado. | PK determina almacenes de origen y destino e instante. Otra referencia de negocio está pendiente. | El avance se calcula desde partidas y movimientos. Confirmar los estados que representan decisiones propias. |
| B32 | Una línea de transferencia. | (transferencia,número de línea) determina variante y cantidad. Ambos componentes pueden repetirse. | Si se permite una sola línea por SKU, comprobar esa candidata adicional. El tránsito se obtiene desde B26–B27 y B44. |
| B33 | Un envío. | Referencia identifica pedido y despacho si es global. Cada pedido puede generar varios envíos. | No trasladar comprador o variante desde pedido y partidas. Precisar qué orígenes además del pedido admite el envío. |
| B34 | Un paquete de un envío. | (envío,número de paquete) identifica el bulto. Cada componente puede repetirse. | Pedido proviene del envío. Las cantidades por SKU se obtienen de B50. Si el número de paquete es global, revisar minimalidad. |
| B35 | Una edición de una ruta de distribución. | (código, edición) determina nombre y estado. Código puede repetirse. | Las paradas se registran por edición. Si nombre es fijo para todo el código, revisar la dependencia antes de aprobar. |
| B36 | Una parada numerada dentro de la ruta. | (ruta,ordinal) determina el destino. Tanto ruta como ordinal pueden repetirse. | Si C01 determina la dirección de una parada interna, derivarla salvo que se preserve un destino operativo distinto. |
| B37 | Un vehículo de transporte. | Código identifica referencia y estado. Validar si la referencia de unidad también es candidata. | Si se vincula a C10, revisar cuáles atributos pertenecen al activo y cuáles a la habilitación de transporte. |
| B38 | Un conductor habilitado. | PK identifica la habilitación. Si hay una ficha por empleado, empleado es candidata del subconjunto interno. | Los datos personales del empleado vienen de C11. Definir historial de habilitaciones y conductores externos. |
| B39 | Una asignación de ruta, vehículo y conductor. | PK determina ruta, vehículo, conductor e intervalo. Falta acordar la clave de negocio por ventana y ámbito. | Ningún actor fija por sí solo la ruta. El control de solapamientos es adicional. Falta fijar vínculo con despachos. |
| B40 | Un evento de traslado o resultado de entrega. | (origen,referencia_evento) identifica el acto si la referencia es local al origen. Ambos componentes pueden repetirse. | El envío de un evento de paquete se obtiene de B34. Un único éxito por paquete es unicidad de un subconjunto, no del historial. |

## B41–B50 — Calidad y reposición

| ID | Grano y 1FN | Candidatas y 2FN | Revisión de 3FN y FNBC |
|---|---|---|---|
| B41 | Una inspección de calidad. | Referencia identifica inspector e intervalo si se confirma su alcance global. | La procedencia según tipo se debe especificar. Si el origen fija un atributo ya guardado, revisar si debe derivarse. |
| B42 | Un resultado consolidado por partida o por inspección de posición. | (inspección,número de línea) y las candidatas condicionales según el origen identifican cantidad y resultado. | La variante se obtiene del origen. Una reinspección crea otra B41. |
| B43 | Un caso de anomalía con origen principal. | PK determina autor, tipo, estado, instante, descripción y referencia aplicable. Un origen puede tener varias incidencias. | Si el tipo solo indica qué FK tiene valor, revisar su derivación. Si clasifica la anomalía, distinguirlo de la procedencia. Cantidad aceptada pertenece a B17. |
| B44 | Una pérdida confirmada. | La aprobación es candidata simple adicional bajo el alcance de un acto por autorización. | Tipo, posición o tramo, cantidad y motivo se obtienen de C43 por C44. El instante pertenece al acto confirmado. |
| B45 | Una devolución confirmable a proveedor. | (proveedor,folio) determina la cabecera si el folio es local. | Confirmar si el proveedor es un dato propio de la autorización o se obtiene de todas las recepciones devueltas. |
| B46 | Una partida de devolución a proveedor. | (devolución,número de línea) determina recepción y cantidad. Ambos se repiten entre líneas válidas. | La variante se obtiene desde B17. El límite acumulado y la coherencia del proveedor se validan al confirmar. |
| B47 | Una orden de reposición. | Folio identifica destino, fecha y estado. Clave simple. | Precisar qué parte del estado describe decisiones propias y qué parte viene de compra o transferencia. |
| B48 | Una línea de reposición. | (reposición,número de línea) determina variante y cantidad. Ningún componente por sí solo identifica la línea. | Si se permite un solo renglón por SKU, agregar y revisar la candidata correspondiente. |
| B49 | Un mantenimiento de almacén. | (almacén,referencia) identifica fechas y descripción si la referencia es local. | Si se vincula a un activo C10, definir cuándo el activo determina el almacén y cuándo se registra la ubicación del trabajo. |
| B50 | Una cantidad de la partida empacada. | PK id y candidata UNIQUE (paquete, partida). El par completo determina cantidad; paquete y partida pueden repetirse. | Pedido y SKU se obtienen de B34/B33 y A34. Se impide empacar una partida de otro pedido y superar el acumulado. |

## Decisiones que afectan el cierre

- **Compras y facturación.** Confirmar si una línea de orden puede consolidar solicitudes o sustituir SKU. Fijar la referencia documental por proveedor y las reglas de correcciones monetarias.
- **Inventario.** Conservar el saldo derivado para el alcance inicial. Validar la política de lote y la minimalidad de las claves por ruta con los repartos y actos parciales permitidos.
- **Despacho y calidad.** Definir la asignación de despacho a transporte y la procedencia de inspecciones, incidencias y reposiciones antes de declarar FNBC de esas fichas.

Esta revisión incorpora los [hallazgos del libro de inventario](REVISION-NORMALIZACION-INVENTARIO.md), la [normalización financiera](REVISION-NORMALIZACION-FINANZAS.md) y las [autorizaciones](REVISION-NORMALIZACION-AUTORIZACIONES.md). Los escenarios se revisaron documentalmente. Las pruebas en SQL Server y PostgreSQL siguen pendientes. El siguiente bloque del diccionario es Administración, C01–C50.
