# Conciliación de facturas de compra y revisión del flujo

Propuesta de AMSI y Fundamentos de Base de Datos para RF-13. Integra [aprobación y emisión](AMSI-CASOS-OPERATIVOS.md), [recepción parcial](CASO-RECEPCION-PARCIAL.md) y [sustitución de una orden emitida](DISENO-ORDEN-EMITIDA.md). El inventario vigente conserva 150 tablas.

## Procedimiento de conciliación

1. Finanzas registra la factura B19 con el proveedor B01 y su referencia documental, y conserva el comprobante original simulado. La identificación propuesta debe distinguir facturas distintas y reconocer el reenvío de la misma factura.
2. Revisa tres evidencias por partida: las condiciones de la revisión emitida en B13–B14, lo aceptado en recepciones confirmadas B16–B17 y lo cobrado en la factura. La cantidad elegible para conciliar procede de lo aceptado y se reduce por las aplicaciones anteriores vigentes.
3. Si coinciden proveedor, variante, cantidad e importes según las reglas aprobadas, registra la aplicación B20. El cotejo de importes usa la moneda, la base y el costo pactado de la partida. Quedan por definir impuestos, descuentos, redondeo y tolerancias. Para la revisión inicial se propone exigir coincidencia de las cantidades y de la base neta comparable.
4. Si existe diferencia, se conserva la factura y el motivo de revisión. La discrepancia no crea inventario ni se asigna a otra orden para cuadrar. La propuesta mantiene la factura fuera de liberación para pago mientras tenga una diferencia sin resolver. El registro formal de obligaciones C27 y la corrección con el proveedor requieren revisión con Finanzas.
5. Ante una corrección válida del proveedor, se preservan la factura y conciliación originales y se registra el documento o resolución que corresponda. El modelo de notas de crédito, ajustes y reversión de aplicaciones sigue pendiente de diseño.

## B19 y B20 — Procedencia y claves propuestas

| ID | Grano y cardinalidad | Claves, restricciones y límites |
|---|---|---|
| B19, integrante 2 | Una factura de proveedor. Cada factura corresponde a un proveedor. Un proveedor puede tener 0..N facturas. | PK `id_factura_proveedor`. FK obligatoria a B01. Candidata provisional por proveedor y referencia documental normalizada si esa pareja identifica el documento. Usar una referencia que distinga series u otros componentes cuando apliquen. La moneda se conserva como dato de la factura. |
| B20, integrante 2 | Un acto de aplicación de una línea de factura a una partida de recepción aceptada, o su reversión. Una línea B18 y una partida B17 pueden tener 0..N aplicaciones. | PK del acto. La aplicación tiene FKs a B18 y B17. La reversión referencia a la aplicación original B20. La partida de compra se recupera por B17 → B14. |

La conciliación tiene dos límites. El total aplicado por partida recibida no supera la cantidad aceptada elegible. El total aplicado por línea de factura no supera la cantidad cobrada. Al confirmar, ambas sumas se comprueban bajo control de concurrencia sobre la factura y las partidas de recepción afectadas, en un orden estable. La repetición de la solicitud debe reconocer el resultado previo y distinguir cambios de contenido.

Un renglón de factura puede abarcar varias recepciones y una recepción puede conciliarse con varias facturas. B20 registra las asignaciones N:M con una FK a la partida B18, que conserva la cantidad y el precio facturados.

## Cuándo afecta una sustitución de orden

Si la orden original autorizó diez unidades, se aceptaron seis y se cerraron las cuatro restantes, esas cuatro cerradas no son elegibles para conciliar. Una factura que cobra diez puede identificar las seis aceptadas y dejar cuatro discrepantes. Si posteriormente una orden sustituta recibe las cuatro, sus recepciones conservan el proveedor y costo de esa revisión. Una aplicación a la sustituta exige que la factura o su corrección documente esa compra y que coincidan las condiciones aplicables.

Cerrar una orden para nuevas recepciones conserva el derecho a revisar facturas de lo que se recibió válidamente antes del cierre. El cierre tampoco modifica los movimientos de inventario ya registrados ni el saldo de conciliaciones autorizadas.

## Revisión documental del flujo completo

| Paso | Cruce comprobado | Evidencia esperada |
|---|---|---|
| Aprobar y emitir | B13–B15 | Las decisiones corresponden a la revisión emitida y satisfacen la política aplicable a su presentación. |
| Recibir e inspeccionar | B13–B14 → B16–B17 → B26–B27 | La recepción corresponde a una revisión emitida. Solo las unidades aceptadas ingresan a inventario una vez. |
| Cerrar y sustituir | B13–B14 original → B13–B14 sustituta | La orden original conserva sus recepciones. La sustituta requiere sus propias aprobaciones y respeta el remanente cerrado. |
| Conciliar | B19 → B18 → B20 → B17 → B14 | La factura se compara con las condiciones pactadas y lo aceptado. El remanente cerrado no genera un derecho de aplicación. |
| Resolver discrepancia | B19–B20 → evaluación financiera | Se conserva la factura, la diferencia y la resolución. La representación de documentos correctivos, reversión y obligaciones queda pendiente. |

| Escenario de aceptación | Resultado esperado |
|---|---|
| Se autorizan diez, se aceptan seis, se cierran cuatro y se facturan diez. | Se pueden identificar seis elegibles y cuatro discrepantes. La factura queda en revisión y el inventario conserva la entrada de seis. |
| Se aceptan seis en la orden original. La factura por esas seis llega después del cierre. | Puede conciliarse si cumple las demás condiciones. |
| Se aceptan cuatro en la sustituta a otro costo. | Se cotejan contra su revisión emitida. Las condiciones originales no se trasladan automáticamente. |
| Dos facturas intentan aplicar las mismas últimas dos unidades aceptadas. | Solo se confirma el total elegible. La segunda confirmación debe volver a validar. |
| Una línea facturada cubre dos recepciones confirmadas. | Ambas asignaciones son trazables y su suma respeta la cantidad facturada. Este caso debe quedar cubierto al resolver la identidad relacional de las partidas de factura. |

## Propuesta para dar identidad al renglón facturado

La estructura objetivo separa tres hechos. B19 identifica una factura. Una tabla de partidas identifica lo que el proveedor cobra en cada renglón. B20 indica qué cantidad de ese renglón se aplica a cada partida aceptada B17. Así, la cantidad facturada se guarda una vez y puede compararse con la suma de varias aplicaciones.

| Entidad propuesta | Claves, atributos y cardinalidad |
|---|---|
| B19 `facturas_proveedor` | Cabecera con proveedor, referencia documental y moneda. Una factura registrada puede prepararse con cero partidas. Una factura lista para conciliación exige al menos una. |
| B18 `partidas_factura_proveedor` | Para el primer alcance, una línea de mercancía de una factura. PK `id_partida_factura`, FK obligatoria a B19 y candidata UNIQUE `(id_factura_proveedor, numero_linea)`. Si el proveedor identifica el SKU con su propio código, conservarlo como dato documental y validar su correspondencia con la variante antes de conciliar. Guardar cantidad facturada positiva y precio unitario neto no negativo. El tratamiento de fletes, servicios y descuentos globales queda abierto. |
| B20 `conciliaciones_factura_compra` | Historial de aplicaciones y reversiones. Cada aplicación identifica una partida facturada, B17 y una cantidad positiva. La factura se obtiene desde su partida y la orden desde B17. Cada reversión referencia el acto anterior. |

Una partida facturada y una recibida pueden tener 0..N aplicaciones B20. El total vigente por línea facturada debe caber en su cantidad facturada y el total vigente por partida recibida debe caber en lo aceptado. El [diseño de correcciones](DISENO-CUENTAS-POR-PAGAR.md#correcciones-de-cantidad-e-historial-de-b20) distingue actos históricos y calcula el total vigente a partir de ellos.

La PK o el par factura–número de línea determinan las cantidades y el precio de la línea. Ninguno de los componentes del par por sí solo identifica esos valores. En B20 la cantidad depende del acto de aplicación. El monto facturado, la moneda y las condiciones de la orden se obtienen desde sus entidades de origen. Estas dependencias sustentan el borrador de 1FN a FNBC del tramo. Quedan por validar las reglas de precios, redondeo y correcciones posteriores a C27.

### Impacto en el inventario y alternativa

**Ajuste incorporado al diseño.** B43 `incidencias_inventario` registra también las diferencias y daños detectados en recepción. B18, antes `incidencias_recepcion`, corresponde ahora a `partidas_factura_proveedor`. El ajuste mantiene 150 tablas y 50 por integrante.

Para una incidencia de recepción, B43 tendría una FK al detalle B17 cuando se conoce la partida. Si se requieren incidencias generales de una entrega, se debe conservar también la posibilidad de vincularlas a B16 con una ruta excluyente. Al referenciar B17, la cabecera B16 se obtiene desde el detalle. Los orígenes de otras incidencias de inventario, incluidos los reportes de diferencias en tránsito, se conservan y requieren reglas de tipo y referencias propias. Una incidencia reportada se distingue de su resolución confirmada B44.


### Escenarios adicionales

| Escenario | Resultado esperado |
|---|---|
| Una línea cobra diez y se aplica a dos recepciones de seis y cuatro. | Una partida facturada, dos aplicaciones y un total aplicado de diez. El precio de la línea se conserva una sola vez. |
| La misma línea se intenta aplicar a una tercera recepción después de agotar las diez unidades. | Se rechaza la aplicación adicional. |
| Una recepción de seis se reparte entre dos facturas por cuatro y dos. | Se conservan ambas aplicaciones y queda cero elegible. |
| Una recepción registra dos unidades dañadas que no se aceptan. | El incidente conserva su vínculo con la recepción. Las dos unidades quedan fuera de la cantidad elegible para conciliar. |

## Cotejo académico y revisión de incidencias

La guía del integrador pide en §2.1 integridad referencial activa y tablas vinculadas. En §4.2 pide un E-R extendido, transformación relacional, diccionario de datos y demostración de normalización hasta FNBC. La reasignación de B18 y B43 es una decisión propia de SIGED para cubrir su flujo de compras. El [cotejo de requisitos](REQUISITOS.md) registra el alcance académico.

Se revisaron los escenarios de recepción parcial y diferencia en tránsito para definir qué tendría que conservar B43 con el ajuste.

| Escenario | Procedencia que debe conservar B43 | Efecto que conserva su propio registro |
|---|---|---|
| Dos unidades dañadas de una partida recibida | FK a B17. La recepción B16 se obtiene desde la partida. El reporte puede identificar cantidad afectada, motivo y autor. | La cantidad aceptada o rechazada queda en B17. Solo se contabiliza como entrada lo aceptado. |
| Incidencia sobre toda la recepción sin partida identificada | FK a B16. Si después se identifica la partida, se revisará cómo preservar la historia y el vínculo. | El caso se puede investigar antes de cerrar la recepción. |
| Diferencia detectada durante el traslado | FK al tramo B27 que abrió el tránsito, si se conoce. El reporte o investigación conserva fecha, autor y situación. | El tránsito se reduce cuando corresponde por una resolución confirmada B44, una recepción o un retorno. |

El grano común propuesto es **un caso de anomalía con una procedencia, un responsable de registro y un estado de revisión**. Para las rutas examinadas, se propone exigir exactamente una referencia a B16, B17 o al tramo B27 que corresponda. Esta revisión identifica cómo preservar la información que usa CU-02. Falta contrastar ese grano con las demás anomalías de inventario y verificar si recepción requiere un historial o autorizaciones propios. Si una incidencia guarda cantidad, esta describe la anomalía observada. B17 sigue siendo la fuente de la cantidad oficialmente aceptada.

### Contraste con otros orígenes de B43

| Caso | Referencia principal propuesta | Dato o efecto que conserva la operación de origen |
|---|---|---|
| Diferencia de conteo físico | B29, detalle del conteo. | B29 conserva el resultado observado. Una corrección de saldo requiere su propio acto autorizado B30 y el movimiento correspondiente. |
| Daño detectado en almacén fuera de un conteo o inspección | B24, posición afectada cuando se conoce. | B44 registra la merma confirmada, según la política aplicable. Al abrir la incidencia se preserva el saldo hasta que se confirme una operación que lo cambie. |
| Hallazgo de calidad documentado por artículo | B42, detalle de inspección. | B42 conserva el resultado técnico. Cualquier autorización, ajuste o devolución se registra en su propio flujo. |
| Daño de recepción o diferencia en tránsito | B16 o B17 para recepción. Tramo de salida B27 para tránsito. | B17 conserva la aceptación en recepción. La resolución confirmada de pérdida se registra en B44. |

En estos casos, B43 representa el **seguimiento de una anomalía**, con identificador, procedencia principal, descripción, autor, instante y estado. El ciclo mínimo propuesto es reportada, en investigación y cerrada. Varias incidencias pueden referirse al mismo origen. Una vez identificado, cada caso conserva una referencia principal válida. Se propone usar FKs explícitas y exigir que el tipo corresponda a la ruta elegida. Un reporte pendiente de identificar origen puede permanecer en borrador. Si el almacén necesita registrar un daño en una ubicación B23 antes de identificar la posición B24, se deberá validar esa ruta y cómo evoluciona sin perder evidencia.

La revisión documental encontró un grano común para los escenarios examinados. Se recomienda el ajuste si el equipo confirma que las incidencias de recepción pueden usar ese ciclo y que la resolución de cada caso sigue en su operación de origen. Si una incidencia debe tener varias procedencias simultáneas o un historial propio de decisiones, habrá que especificar esa necesidad antes de aprobar la consolidación.

El ajuste se incorporó al inventario y al E-R al interpretar la indicación de continuar como aprobación del cambio documental. El [diseño de cuentas por pagar](DISENO-CUENTAS-POR-PAGAR.md) desarrolla las reglas monetarias propuestas y las condiciones para reconocer C27. Las correcciones, el efecto en el saldo y las pruebas en gestores siguen pendientes.
