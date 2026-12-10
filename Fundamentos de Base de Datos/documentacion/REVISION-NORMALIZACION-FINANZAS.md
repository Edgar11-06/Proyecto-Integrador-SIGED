# Normalización de facturas, conciliaciones y tesorería

Revisión individual de Fundamentos de Base de Datos para B19, B20 y C26–C28. Usa el [diseño de conciliación](DISENO-CONCILIACION-COMPRAS.md), los [casos de pago y corrección](DISENO-CUENTAS-POR-PAGAR.md) y los diccionarios de [Logística](DICCIONARIO-LOGISTICA.md) y [Administración](DICCIONARIO-ADMINISTRACION.md). Las claves condicionales se evalúan dentro del subtipo indicado.

## B19 — facturas_proveedor

**Grano y candidatas.** Una fila representa un documento de proveedor, factura original o documento correctivo. `id_documento` identifica la fila. La candidata de negocio se propone como proveedor y referencia documental completa. Debe aclararse si serie, folio y clase forman esa referencia. No se presupone que distintos proveedores usen referencias diferentes.

**1FN y 2FN.** B19 guarda atributos del documento y B18 guarda una fila por renglón. Si la referencia solo es única dentro de un proveedor, ni el proveedor ni la referencia aislados identifican el documento y sus datos. La candidata completa determina sus atributos bajo el alcance propuesto.

**3FN y FNBC.** La nota identifica una factura original. Si el proveedor y la moneda deben coincidir con los de esa factura, entonces, en el subconjunto de notas, `id_factura_original → proveedor_efectivo, moneda_efectiva`. La factura puede tener varias notas. Se propone que las notas obtengan ambos datos desde la factura original y que B19 solo los almacene como datos operativos directos en la ruta original. Si el comprobante trae valores incompatibles, se conserva su evidencia documental y se deja en revisión antes de aplicar. Para impedir referencias duplicadas, la unicidad debe comprobar el proveedor efectivo tanto en facturas como en notas, con clave de referencia por clase si la numeración lo requiere. La propuesta necesita diseñar esa verificación porque un índice sobre los campos directos de B19 no cubre automáticamente ambas rutas. Los totales calculados se obtienen de B18. Si se conservan totales impresos, deben describirse como valores declarados del comprobante, incluidos los casos en los que difieren del cálculo.

## B20 — conciliaciones_factura_compra

**Grano y candidatas.** Una fila registra una aplicación o una reversión confirmada. `id_acto_conciliacion` y `referencia_acto`, estable y única en SIGED, son candidatas generales. En la ruta de reversión, `id_aplicacion_original` identifica como máximo una reversión total. El par B18–B17 puede repetirse en varios actos legítimos.

**1FN y 2FN.** Una aplicación registra una cantidad y sus dos padres. Una reversión identifica un acto anterior. Las candidatas identificadas son simples.

**3FN y FNBC.** En una aplicación, las claves del acto determinan la cantidad, el autor, el instante y sus referencias. La factura y la orden se obtienen a través de B18 y B17. En una reversión, la cantidad y los padres se obtienen de la aplicación original. La línea correctiva B18, cuando corresponde, identifica la corrección que motivó el acto. Su valor requiere comprobar que sea compatible con la partida de origen. Los determinantes identificados son superclaves en su ámbito. Si se admiten reversiones parciales, la aplicación original deja de identificar un único acto inverso y se deben revisar la candidata y los acumulados.

## C26 — movimientos_bancarios

**Grano y candidatas.** Un acto bancario simulado, por ejemplo un pago, un cobro o una reversión. Candidatas propuestas: `id_movimiento_bancario` y `referencia_acto`, interna y global. En el subconjunto de reversión total, el movimiento original es también candidato.

**1FN y 2FN.** Una fila tiene un estado, un resultado operativo y una referencia. Las candidatas identificadas son simples.

**3FN y FNBC.** La referencia interna identifica el acto bancario. Un pago referencia C27 y un cobro referencia C28. Su reversión obtiene cuenta, importe y obligación o derecho del acto original. Si el medio informa otros datos, son evidencia de conciliación y deben distinguirse del efecto efectivo. Las dependencias identificadas tienen como determinantes las candidatas. El alcance de una obligación o derecho por movimiento sigue pendiente de validación. Agrupar varios exigiría diseñar sus aplicaciones.

## C27 — cuentas_por_pagar

**Grano y candidatas.** Una obligación reconocida. `id_cuenta_por_pagar` identifica la fila. `id_factura_proveedor` identifica la única obligación original en el subtipo de factura liberada.

**1FN y 2FN.** Una fila conserva un acto de reconocimiento y sus datos, con claves simples dentro de su alcance. Los pagos y notas se representan por separado.

**3FN y FNBC.** En el subtipo revisado, la factura determina el importe, la moneda y el vencimiento pactado preservado en B19. El saldo se calcula con pagos confirmados y créditos aplicados. El reconocimiento pertenece al acto C27. El origen y las dependencias de las demás obligaciones se revisarán con el módulo financiero.

## C28 — cuentas_por_cobrar

**Grano y candidatas.** Un derecho reconocido. `id_cuenta_por_cobrar` identifica la fila. En el subtipo de excedente, la nota B19 identifica a lo sumo un derecho original.

**1FN y 2FN.** Una fila conserva el importe original reconocido y el instante de reconocimiento. Los cobros son actos separados. Las candidatas son simples.

**3FN y FNBC.** El excedente se fija al confirmar la nota y corresponde a una situación histórica. Los cobros y ajustes posteriores cambian el saldo, pero el importe original del derecho sigue siendo el mismo. Para reconstruir cuánto redujo C27, se usa el importe de la nota menos el excedente reconocido, si lo hubo. Las dependencias identificadas tienen como determinantes las candidatas del subtipo. La demostración global exige contrastarlas con los demás derechos por cobrar.

## Reglas consolidadas en el borrador

| Decisión | Regla |
|---|---|
| Identidad documental B19 | Se propone una referencia documental completa y normalizada que incluye serie y folio cuando el comprobante los distingue. La clave de negocio es `(proveedor efectivo, clase documental, referencia completa)`. La factura guarda proveedor y moneda. Una nota guarda la FK a su factura original y los obtiene desde ella. La clase distingue factura y nota cuando sus numeraciones coinciden. Los valores declarados incompatibles se conservan como evidencia del comprobante y el documento queda en revisión. |
| Prevención de duplicados B19 | Al registrar, coordinar por proveedor efectivo B01 y consultar ambos orígenes de identificación. Si existe la misma clave y el contenido coincide, recuperar el documento anterior. Si el contenido difiere, conservarlo como discrepancia para revisión. Una restricción UNIQUE solo sobre el proveedor directo no cubre las notas. En el diseño técnico se debe garantizar que todos los puntos de escritura respeten la misma validación. |
| Cuenta e importe en reversión C26 | En el primer alcance, una reversión total usa la misma cuenta y el mismo importe efectivo que el pago o cobro original. C26 deriva ambos datos y la obligación o derecho. Cada acto tiene una referencia interna global, distinta de cualquier referencia externa del medio. El original identifica a lo sumo una reversión. Una respuesta externa con otra cuenta o importe queda en conciliación. |
| Vencimiento C27 | Antes de liberar, Finanzas confirma la fecha pactada y la conserva en B19. Para el subtipo de obligación por factura, C27 consulta esa fecha mediante su FK. Se propone proteger la fecha desde la liberación. Un cambio posterior requiere un acto trazable cuyo diseño queda pendiente. |

**Efecto sobre las dependencias.** En notas, se evita guardar proveedor o moneda junto con su factura de origen. En C26, la PK y la referencia global son candidatas simples. El movimiento original es candidato para su única reversión total. Los datos obtenidos del original quedan fuera de esa fila. En C27, la FK única a la factura identifica la obligación original y permite obtener su vencimiento. El próximo cotejo debe comprobar los demás orígenes de C26–C28 y si el trato de datos declarados en B19 introduce dependencias adicionales.

## Verificaciones

| Escenario | Resultado esperado |
|---|---|
| Dos notas distintas corrigen una misma factura. | Cada nota trae su propia referencia. El proveedor y la moneda efectivos coinciden con la factura de origen. |
| Se intenta registrar el mismo documento para el mismo proveedor por otra ruta. | La identidad de negocio y la regla de referencia permiten detectar el duplicado. |
| Se revierte íntegramente un pago. | La obligación y el importe efectivo se obtienen del acto original. No se aplica una segunda reversión. |
| Se confirma un cobro de 30 MXN sobre un excedente original de 50 MXN. | El importe original sigue siendo 50 y el saldo calculado queda en 20. |
| Una factura se libera con fecha pactada de vencimiento. | C27 obtiene la fecha de B19. Un cambio posterior no modifica el dato histórico en el primer alcance. |
| Dos documentos tienen el mismo folio en distintas series o clases. | Se conservan cuando la referencia completa y la clase los distinguen. Repetir la misma clave dentro del proveedor se detecta. |
| Se intenta confirmar una reversión en otra cuenta. | Se conserva la respuesta para conciliar. No se aplica como reversión total de ese acto. |

Resultado documental: cinco tablas cuentan con revisión individual para el tramo de compra y tesorería. Las reglas de identidad, reversión y vencimiento quedan consolidadas en el borrador. B19 y C26–C28 requieren contrastar sus demás orígenes y validar el alcance. No se ejecutaron pruebas en los gestores.
