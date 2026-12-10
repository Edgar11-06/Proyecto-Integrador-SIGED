# Revisión integrada del diseño de compras

Documento para revisión de AMSI y Fundamentos de Base de Datos. Reúne el alcance inicial desde la aprobación de compra hasta el pago o la recuperación de un crédito. El inventario conserva los IDs y el reparto de 50 tablas por integrante.

## Flujo y evidencia de cada confirmación

| Paso | Registros y vínculo | Regla que valida la confirmación |
|---|---|---|
| Presentar y emitir | B13–B15, con política C45–C46 obtenida por vigencia. | Las partidas y la fecha de presentación se preservan. Solo las decisiones de la revisión presentada habilitan su emisión. |
| Recibir e inspeccionar | B16–B17 → B14. B43 registra diferencias. B26–B27 explican la entrada a B24. | Lo aceptado pertenece a la revisión emitida, cabe en su pendiente e ingresa una vez. |
| Cerrar un remanente | B13–B14 originales y, cuando aplique, orden sustituta. | El cierre conserva las recepciones anteriores e impide recibir un remanente ya cerrado. La sustituta requiere sus propias aprobaciones. |
| Registrar y conciliar la factura | B19 → B18 → B20 → B17. | Cada aplicación cabe en la cantidad facturada efectiva y en la cantidad aceptada neta de devoluciones. Se contrastan proveedor, variante y precio. |
| Liberar la factura | B19 → C27. | La conciliación está completa, se resuelven las diferencias y se crea una sola obligación original. |
| Pagar parcial o totalmente | C27 → C26 → C25. | El pago cabe en el saldo disponible para autorizar. Una respuesta repetida aplica el movimiento una sola vez. |
| Devolver o corregir | B45–B46 → B17 y salida B26–B27. La nota B19/B18 y los actos B20 documentan el ajuste financiero. | La devolución física y la corrección se rastrean por separado. Se impide acreditar dos veces la cantidad de una devolución. |
| Aplicar y cobrar un excedente | La nota B19 reduce C27 y puede originar C28. C26 registra los cobros de C28. | C27 llega como máximo a cero. El excedente se reconoce como derecho por cobrar si está confirmado. Cada cobro cabe en el saldo de C28. |

Las reglas detalladas y sus supuestos están en [aprobaciones](DISENO-APROBACIONES-COMPRAS.md), [recepción](CASO-RECEPCION-PARCIAL.md), [sustitución](DISENO-ORDEN-EMITIDA.md), [conciliación](DISENO-CONCILIACION-COMPRAS.md) y [cuentas por pagar y cobrar](DISENO-CUENTAS-POR-PAGAR.md).

## Recorrido integrado con datos ficticios

Para aislar las cantidades y los saldos, el ejemplo usa MXN y un impuesto simulado de cero.

| Movimiento | Resultado esperado |
|---|---|
| Se aprueba una orden de diez unidades a 100 MXN. Se reciben y aceptan seis. | B17 conserva seis aceptadas y B26–B27 aplican una entrada de seis. |
| Se cierran las cuatro por surtir. Llega una factura por diez. | Las seis son elegibles y las cuatro restantes quedan en discrepancia. Esta factura no genera C27 mientras siga en revisión. |
| El proveedor sustituye el documento por una factura de seis. Se resuelven las aplicaciones anteriores y se concilia y libera la corregida. | C27 reconoce una obligación original de 600 MXN. Las aplicaciones anteriores quedan en el historial B20. |
| Se confirma un pago parcial de 450 MXN. | C27 queda con 150 MXN pendientes. |
| Se devuelven físicamente dos unidades. El proveedor valida una nota de crédito de 200 MXN y se confirma el derecho de recuperar el excedente. | La salida deja cuatro unidades netas de esa recepción. Se corrigen las aplicaciones hasta dejar cuatro conciliadas. C27 queda en cero y C28 reconoce 50 MXN. |
| Se confirma un cobro de 30 MXN. | C28 queda con 20 MXN pendientes. Repetir la confirmación conserva el mismo saldo. |

En el ejemplo, la elegibilidad adicional de la recepción al final es cero: seis aceptadas menos dos devueltas y cuatro conciliadas. La cantidad que vuelve a quedar libre por la corrección documental se contrasta contra las devoluciones físicas antes de permitir una nueva aplicación.

## Controles que atraviesan varios pasos

- **Un solo efecto por confirmación.** Identificar recepción, liberación de factura, aplicación o reversión B20, pago, nota y cobro. Una referencia repetida con el mismo contenido recupera el resultado. Con contenido diferente se rechaza.
- **Saldo y cantidades bajo concurrencia.** Coordinar cada operación con quienes pueden consumir el mismo pendiente de orden, recepción, devolución o saldo. El orden global de adquisición de recursos y la política de reintentos siguen pendientes de diseño técnico.
- **Respuesta financiera incierta.** Mantener separado el saldo pendiente del importe ya comprometido por un pago en curso. Según la propuesta para créditos excedentes, resolver primero ese pago para fijar de forma estable cuánto reduce C27 y cuánto origina C28.
- **Trazabilidad histórica.** Preservar las condiciones emitidas, los importes liberados y los actos confirmados. Las correcciones referencian el hecho original. Las consultas de saldos usan los actos vigentes.

## Puerta de revisión del diseño

| Decisión o verificación pendiente | Qué se necesita para cerrar |
|---|---|
| Política de compra y órdenes emitidas | Aprobar el alcance de política general, niveles y umbral, reglas de publicación y el límite de un sucesor directo. |
| Reglas monetarias | Validar moneda, tolerancias, descuentos, impuestos simulados, precisión y vencimiento. |
| Documentos correctivos | Especificar sustitución documental y reversión de crédito. Confirmar la regla inicial de un detalle B46 por renglón correctivo y el tratamiento de notas agrupadas. |
| Finanzas y contabilidad | Confirmar si el ejercicio admite un pago o cobro por movimiento, cuándo existe un derecho recuperable, cómo se compensa un excedente y qué actos originan póliza C22. |
| Modelo completo | Contrastar el tramo de compras de B19, B45–B46 y C25–C28 con los otros orígenes y completar las fichas globales de las tablas. |
| Verificación técnica | Después de aprobar el diseño, ejecutar integridad, concurrencia, reintentos, atomicidad y equivalencia en SQL Server y PostgreSQL. |

**Resultado de esta etapa.** El flujo principal y las excepciones aquí enumeradas tienen un recorrido de diseño listo para revisión. El ejemplo y las referencias se comprobaron documentalmente. Quedan pendientes las decisiones de negocio, las fichas completas y la ejecución en ambos gestores.

## Claves de trabajo y dependencias para el tramo de compras

Este cuadro centraliza el grano propuesto para revisar las fichas. Las claves por subtipo aplican cuando el origen indicado es obligatorio. Los tipos y el estado de su revisión se detallan en los documentos del flujo.

| ID y asignación | Grano, claves y datos que se derivan |
|---|---|
| B19, 2 | Una factura o documento correctivo. PK del documento. Candidata de negocio propuesta por proveedor y referencia documental completa, si también distingue serie y clase cuando el emisor las usa. La nota identifica su factura original. Si el proveedor y la moneda de la nota siempre se deducen de esa factura, revisar su duplicación antes de cerrar FNBC. |
| B45, 2 | Una devolución al proveedor. PK de devolución. La cabecera registra el acto y el proveedor; la partida explica la recepción. Validar si se admiten varias recepciones del mismo proveedor en una devolución y si el proveedor es un dato propio de la autorización o se puede deducir de las líneas. |
| B46, 2 | Una partida devuelta dentro de B45. PK de partida y candidata propuesta por devolución y número de línea. FK a B45 y a la recepción B17. La cantidad positiva corresponde a la línea. El SKU se recupera desde B17 y su partida de orden. |
| C25, 3 | Una cuenta bancaria empresarial simulada. PK de cuenta. La referencia de negocio debe identificar una cuenta dentro de su institución, si se utiliza. La moneda, vigencia y acceso se validarán con Finanzas. El flujo usa identificadores ficticios. |
| C26, 3 | Un acto bancario simulado. PK del movimiento y candidata propuesta por cuenta C25 y referencia de operación. El pago tiene FK a C27 y el cobro a C28 según su tipo. La reversión recupera la obligación o el derecho desde el acto original. La cantidad monetaria y el resultado corresponden al acto. |
| C27, 3 | Una obligación. PK de obligación. FK única B19 para una obligación original por factura liberada. El importe original y el proveedor se recuperan desde la factura. Las confirmaciones C26 y los créditos determinan el saldo. |
| C28, 3 | Un derecho por cobrar. PK del derecho. FK única a la nota B19 para el reconocimiento original de un excedente. El importe original registra la parte fijada al aplicar el crédito. El saldo se obtiene restando cobros netos. |

Los IDs y ordinales aquí descritos son valores individuales. En B46 el número de línea solo identifica la cantidad junto con su devolución. En C26 la referencia solo identifica el acto junto con la cuenta si se permite repetirla entre cuentas. El resto de candidatas descritas son simples o dependen de la política del documento. La revisión preliminar evita trasladar saldos y atributos derivados a las filas de origen. Las dependencias de B19 y B45 señaladas en el cuadro, y las de otros tipos de C26–C28, deben quedar resueltas antes de declarar FNBC global.
