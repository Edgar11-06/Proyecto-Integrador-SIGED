# Corrección y sustitución de una orden de compra emitida

Propuesta para revisión de AMSI y Fundamentos de Base de Datos. Complementa [CU-12, aprobación y emisión de compras](AMSI-CASOS-OPERATIVOS.md) y [CU-02, recepción parcial](CASO-RECEPCION-PARCIAL.md). Conserva el inventario vigente de 150 tablas.

## Política propuesta

Una revisión emitida B13 y sus partidas B14 conservan las condiciones que se aprobaron. Si Compras necesita cambiar proveedor, costo o cantidad, puede cerrar el remanente no aceptado y tramitar otra orden con folio propio. La orden sustituta sigue el flujo de presentación, aprobación y emisión. La propuesta admite un sucesor directo emitido por orden para mantener una cadena inequívoca. Un cambio posterior puede continuar la cadena.

| Situación | Tratamiento propuesto |
|---|---|
| Orden emitida sin recepciones confirmadas ni entregas en curso | Cerrar el pendiente completo. Si todavía se requiere la mercancía, tramitar una orden sustituta. |
| Orden con recepciones parciales confirmadas | Conservar las recepciones B16–B17 y sus entradas B26–B27. Cerrar el remanente por surtir y emitir la sustituta únicamente por el remanente que se desea conservar. Un aumento se tramita como compra adicional con su propia justificación. |
| Mercancía entregada con inspección en curso | Resolver la recepción antes del cierre de la orden. Al intentar emitir una sustituta se usa el remanente que resulte al terminar la inspección. |
| Orden surtida por completo | La sustitución del remanente no aplica. Corregir el hecho posterior según su naturaleza, por ejemplo a través de devolución a proveedor o ajuste documentado de factura. |

Para cada partida B14, el remanente a cerrar se obtiene de la cantidad autorizada menos lo aceptado en las recepciones confirmadas, bajo la regla de CU-02. Una entrega rechazada conserva su incidencia y no incrementa lo aceptado. El cierre operativo deja el pendiente disponible para futuras recepciones en cero. El remanente que se cerró sigue consultable. Las facturas y su conciliación B19–B20 conservan los vínculos con la compra y las recepciones que las originaron. La política de obligaciones y discrepancias de facturación requiere revisión específica.

## Trazabilidad y cardinalidades

| Cruce | Diseño propuesto |
|---|---|
| B13 → B13 | La orden sustituta emitida guarda una FK `id_revision_sustituida` a la revisión emitida anterior. Una orden original puede carecer de sucesor. Se propone UNIQUE sobre la referencia cuando esté presente. La sustituta debe tener otro folio, la anterior debe estar cerrada para recepciones y debe haber quedado remanente. Vigilar que la cadena no tenga ciclos. |
| B14 → B14 | Se propone una FK opcional `id_partida_sustituida` por cada partida de reemplazo. Una partida original puede dividir su remanente en varias líneas de la orden sustituta. Para esta propuesta una línea de reemplazo tiene una sola partida de origen y conserva su variante. La suma reemplazada por partida no puede exceder el remanente cerrado. |
| B13 → B16 → B17 | La recepción conserva la revisión emitida bajo la que se recibió. B17 referencia una partida de esa revisión. Las recepciones confirmadas permanecen con su orden original. |
| B13 → B15 | Las aprobaciones se conservan por revisión. La sustituta tiene aprobaciones propias y usa la edición de política aplicable a su presentación. |

El equipo puede preparar la sustitución antes de su emisión. La referencia formal de B13 se registra al emitir la revisión sustituta. Si durante la revisión se necesita conservar la orden que motivó el borrador, se debe acordar cómo garantizar que la emisión conserve el alcance revisado. El contenido aprobado de las partidas, incluidas sus referencias de reemplazo cuando apliquen, debe quedar congelado desde la presentación. Antes de aprobar la ficha final se revisará si la relación de cabecera se puede derivar de las partidas para evitar una dependencia redundante. Si se conserva en ambos niveles, la emisión debe garantizar que todas las partidas de reemplazo correspondan al predecesor de la cabecera.

## Confirmación del cierre y emisión

1. Identificar la revisión original y resolver las recepciones en curso. El cierre y la confirmación de recepción se coordinan sobre la revisión y sus partidas.
2. Releer el total aceptado y el remanente. Registrar el cierre para nuevas recepciones, con responsable, instante y motivo trazables. La ubicación exacta de estos datos se cerrará en el diccionario de B13 y auditoría.
3. Al emitir la sustituta, verificar las decisiones B15, los vínculos entre partidas y el remanente que se cerró. Proteger la asignación de un único sucesor directo aunque dos usuarios intenten emitir sustituciones a la vez.
4. Conservar la trazabilidad de recepción, inventario y factura en la orden original. Habilitar recepciones en la sustituta únicamente después de su emisión.

## Criterios de aceptación

| Escenario | Resultado esperado |
|---|---|
| Se compraron diez unidades y se aceptaron seis. Se acuerda cambiar el costo de las cuatro restantes. | La orden original conserva seis aceptadas y cuatro cerradas. La sustituta puede incluir hasta cuatro unidades aprobadas a las nuevas condiciones. |
| Hay seis aceptadas y una entrega de dos bajo inspección cuando se solicita el cierre. | Se espera el resultado. Si se aceptan las dos, quedan dos para sustituir. |
| Una confirmación de recepción compite con el cierre. | La operación que actúe después verifica el estado actualizado. El cierre incluye lo que ya se aceptó y bloquea nuevas confirmaciones. |
| Se intenta usar la aprobación original o reemplazar cinco unidades cuando quedaron cuatro. | La emisión se rechaza. |
| Dos órdenes intentan sustituir el mismo remanente. | Una sola puede quedar emitida como sucesora directa. |

La revisión fue documental. Queda por aprobar si SIGED permite un solo sucesor, cómo formaliza el cierre con el proveedor y cuándo una devolución o un ajuste afecta obligaciones que ya se registraron. Las pruebas en ambos gestores siguen pendientes.

La [conciliación de compras](DISENO-CONCILIACION-COMPRAS.md) desarrolla el tratamiento de facturas que incluyen unidades cerradas y la revisión documental del flujo completo.
