# Facturas de proveedor y cuentas por pagar

Propuesta de Fundamentos de Base de Datos y AMSI para el flujo de compras. Complementa la [conciliación de compras](DISENO-CONCILIACION-COMPRAS.md). El alcance inicial usa documentos simulados en MXN y cubre facturas de mercancía. El cálculo fiscal real y las políticas de Finanzas requieren revisión separada.

## Qué se compara y cómo se resuelve una diferencia

| Diferencia | Regla propuesta | Resolución para revisión |
|---|---|---|
| Cantidad | B20 aplica unidades de un renglón B18 a lo aceptado en B17. En ambos lados se controla el acumulado. Un remanente cancelado, rechazado o pendiente de recepción queda fuera de lo elegible. | Mantener la diferencia pendiente. Si el proveedor corrige la factura, conservar el documento original y vincular la corrección. Si faltaba una recepción válida, conciliarla cuando se confirme. |
| Precio neto unitario | Comparar el precio facturado de B18 con el acordado en la partida emitida B14, tomando ambos en la misma unidad y moneda. Para la primera versión se propone coincidencia decimal exacta, sin tolerancia. | Si difieren, Finanzas revisa con Compras y el proveedor. Una sustitución de orden con otro precio solo aplica a lo recibido bajo esa nueva revisión. |
| Impuestos y total | Conservar el impuesto informado por renglón y los totales declarados en B19. Verificar que los importes calculados y declarados coincidan con la regla de redondeo elegida para el ejercicio. | Mantener en revisión cualquier diferencia. Para este alcance, cualquier exención o impuesto se representa con datos simulados y un código acordado. No se presupone una tasa fiscal vigente. |

### Regla monetaria de demostración

- B18 conserva cantidad entera positiva, precio unitario neto de hasta cuatro decimales e impuesto informado de hasta dos decimales. El precio neto incorpora descuentos de ese renglón. El ejercicio inicial deja fuera cargos, descuentos globales y conversión de moneda hasta acordar su representación.
- Para el cotejo de la base, multiplicar cantidad por precio en decimal exacto. Para el subtotal de la factura, redondear la base de cada renglón a centavos con la mitad hacia arriba para importes no negativos y sumar esas bases. Sumar aparte los impuestos monetarios de los renglones. El total calculado es subtotal más impuestos. Los límites de precisión y la equivalencia del cálculo deberán probarse en ambos gestores.
- Si una línea se divide entre recepciones, B20 guarda cantidades. El importe de la factura se obtiene por renglón, por lo que dividir una aplicación en varias no cambia el total ni repite el impuesto. La validación del precio se hace contra la revisión de compra de cada aplicación.
- El subtotal, el impuesto y el total declarados en el comprobante pueden conservarse en B19 para identificar discrepancias, sujetos a definir su procedencia exacta. El total calculado se deriva de B18. Los valores declarados representan lo que afirma el comprobante y se contrastan contra el cálculo antes de liberar la factura. Si el modelo final solo almacena totales conciliados, se debe revisar si corresponde derivarlos o si su conservación introduce dependencias.

Ejemplo de redondeo: dos unidades a 7.5025 MXN dan una base exacta de 15.0050 y una base del renglón de 15.01 MXN. Si se aplican a dos recepciones de una unidad, la base del renglón permanece en 15.01. Redondear cada aplicación de manera independiente alteraría el total.

## Condiciones para generar C27

Para el diseño inicial, B19 puede generar **a lo sumo una obligación original C27 por factura**. Una factura pasa a liberación cuando sus líneas están completamente conciliadas, los importes e impuestos simulados cuadran, las diferencias están resueltas y un usuario autorizado confirma el resultado. Una factura parcialmente conciliada queda en revisión. La conciliación de varias recepciones puede completarse antes de liberar y no crea una obligación por cada recepción.

| Atributo o relación propuesta | Dominio y regla |
|---|---|
| C27 `id_cuenta_por_pagar` | PK BIGINT en SQL Server y PostgreSQL. Identifica la obligación. |
| Origen en B19 | `id_factura_proveedor`, FK BIGINT obligatoria para este subtipo y UNIQUE para la obligación original. Cada factura puede tener 0..1 obligaciones originales y cada obligación de factura tiene una factura como origen. |
| C27 `reconocida_en` | Instante UTC, DATETIMEOFFSET(6) / TIMESTAMP(6) WITH TIME ZONE, obligatorio. Registra el acto de reconocimiento. |
| Vencimiento de la obligación por factura | DATE en ambos gestores. Se propone conservar en B19 la fecha pactada antes de liberar y obtenerla por la FK desde C27. |
| Importe y moneda | Para la obligación de factura por el total conciliado, obtener ambos desde la factura liberada y preservar sus datos. El saldo pendiente depende de pagos y correcciones aplicados. El modelo de esos actos y de otros orígenes de C27 queda abierto. |

Los atributos almacenados del tramo carecen de valores por defecto. En el subconjunto de obligaciones originales por factura, el ID de la obligación y el ID de factura son candidatas simples y determinan el acto de reconocimiento. Proveedor, moneda, total y vencimiento pactado se obtienen de B19. Los cambios posteriores de vencimiento y los demás tipos de obligación quedan pendientes antes de cerrar 3FN y FNBC de C27.

### Confirmación y correcciones

1. Al liberar, coordinar la operación por factura con las aplicaciones B20. Verificar cantidades, precio, importes e incidencias antes de confirmar.
2. Crear C27 y registrar la liberación de la factura en la misma transacción. Si se repite la confirmación, devolver la obligación anterior. Si la validación falla, la factura permanece pendiente y el sistema conserva el motivo para revisión.
3. Para una corrección antes de liberar, preservar la factura original y su revisión. Liberar la factura corregida solo tras resolver las aplicaciones anteriores y verificar que sus cantidades no sigan comprometidas.
4. Para una corrección posterior a C27, preservar los datos que respaldan la obligación original y documentar el acto correctivo. La identidad de notas de crédito, la reversión de aplicaciones, los pagos y el ajuste al saldo se desarrollarán con Finanzas. El reconocimiento contable C22 y la autorización de pago son actos que requieren sus propias reglas.

## Escenarios de aceptación

| Escenario | Resultado esperado |
|---|---|
| Factura por diez unidades y solo seis aceptadas. | Se pueden identificar seis elegibles. La factura sigue en revisión y C27 no se genera. |
| Cantidades completas con precio facturado diferente al acordado. | La factura queda en revisión aunque las cantidades cuadren. |
| Base e impuesto por renglón no explican el total declarado. | La factura queda en revisión y se conserva la diferencia. |
| Factura completa con dos recepciones conciliadas y liberación autorizada. | Se registra una sola obligación por el total de la factura. |
| Dos usuarios liberan la misma factura o se repite la confirmación. | Se conserva una sola obligación original y se recupera su resultado. |
| Una corrección llega después de registrar C27. | Se conserva la obligación original y el caso pasa al flujo de corrección. |

## Saldo pendiente, pagos parciales y correcciones

La obligación C27 conserva el acto de reconocimiento. Su importe original se recupera de la factura liberada B19, cuyos importes se preservan. El saldo se calcula con los actos aplicados:

**Saldo pendiente = importe original − pagos confirmados netos − créditos aplicados netos.**

Los importes netos excluyen el efecto de las reversiones confirmadas mediante actos vinculados a su original. Los pagos en curso reducen el importe disponible para autorizar otro pago o aplicar un crédito, pero se muestran aparte del saldo pendiente hasta que se confirmen. Se propone mantener estos importes calculados al consultar. Un futuro saldo operativo almacenado requeriría conciliación con los actos de origen.

### Pagos parciales con C26

Para el alcance inicial se propone **un movimiento bancario simulado por cada pago, aplicado a una sola obligación**. Una obligación admite 0..N pagos parciales. No se presupone que un movimiento bancario pueda liquidar varias obligaciones. Si Finanzas requiere pagos agrupados, deberá definirse una entidad de aplicación con importe por obligación y revisar su impacto en el inventario maestro.

| Dato o referencia propuesta en C26 | Regla |
|---|---|
| `id_movimiento_bancario` | PK BIGINT en ambos gestores. Identifica el acto bancario simulado. |
| Cuenta de tesorería y referencia de operación | FK a C25 para pagos y cobros. Referencia interna estable y única en SIGED por acto. Una reversión obtiene la cuenta del acto original y conserva su propia referencia. |
| `id_cuenta_por_pagar` | FK BIGINT a C27, obligatoria para pagos de proveedor. Una reversión recupera la obligación desde su pago original. |
| Tipo, importe y estado | Tipo de acto, importe positivo DECIMAL(19,2) / NUMERIC(19,2) para pagos y cobros y estado que distingue pendiente, confirmado y fallido definitivo. La reversión total obtiene el importe original. El medio del ejercicio usa MXN. |
| Referencia a pago original | FK opcional a C26, obligatoria para reversión. Para el primer alcance se propone una sola reversión total por pago confirmado. La reversión no altera la fila original. |

Para iniciar un pago se serializan las operaciones por C27. Se verifica que el importe quepa en el saldo después de descontar los pagos que aún se pueden confirmar. Después se guarda el pendiente y se solicita el pago simulado usando la referencia estable. Un fallo definitivo libera lo comprometido. Un resultado incierto debe conciliarse antes de enviar otro pago para ese mismo intento. Una reversión se registra cuando se confirma el resultado del acto que la origina, y restituye al saldo el importe del pago revertido.

### Correcciones antes y después de reconocer la obligación

| Momento | Tratamiento propuesto |
|---|---|
| Antes de crear C27 | Conservar la factura original y documentar su sustitución o resolución. Resolver sus aplicaciones B20 dentro de la misma operación que libera las cantidades, antes de conciliar otra factura sobre ellas. El historial de las aplicaciones debe preservarse. |
| Después de crear C27, con reducción del importe | Registrar una nota de crédito simulada como documento correctivo en B19, vinculada por FK a la factura original. Sus renglones B18 conservan importes positivos y el tipo de documento indica que el efecto es una reducción. Para este alcance, una nota se aplica completa a una sola factura con C27, en la misma moneda. Una factura puede recibir varias notas. |
| Después de crear C27, con importe adicional | Conservar la obligación original y tramitar el documento adicional como otro acto sujeto a validación. El tratamiento de cargos adicionales queda pendiente de especificar. |
| Recuperación o anulación de un crédito ya aplicado | Preservar la nota original y registrar un acto correctivo diferente antes de aumentar el saldo. Su representación y autorización quedan pendientes. |

El crédito aplicado se distingue del documento capturado. Al confirmar su aplicación, se verifica que la factura de origen y el proveedor sean correctos, que exista C27 y que el importe quepa en el saldo disponible después de los compromisos de pago. Para el alcance inicial queda en revisión un crédito que exceda el saldo, incluida una obligación liquidada. Los saldos a favor del proveedor o las restituciones bancarias requieren otro flujo. Un crédito por diferencia de precio no cambia existencias ni libera por sí solo unidades para conciliar. Si cambia cantidades facturadas, se debe revisar la aplicación B20 y distinguir la corrección documental de una devolución física.

**Identidad y dependencias.** En C26 la clave del movimiento identifica el acto y su importe. En la ruta de reversión, la obligación se obtiene del pago original. En la ruta de nota de crédito, C27 se obtiene desde la factura original B19 y la regla de una obligación por factura. Los importes y el proveedor de origen se verifican sin agregar otra referencia a C27 en la nota. El alcance y la revisión de FNBC de C26 y B19 se cerrarán con sus demás operaciones y tipos de documento.

### Comprobaciones de diseño

| Escenario | Resultado esperado |
|---|---|
| Obligación de 1,000 MXN, pago confirmado de 400 y nota de crédito aplicada de 100. | Saldo pendiente de 500 MXN. Se conservan el importe original y ambos actos. |
| Con saldo de 500 hay un pago pendiente de 300. Se pide otro pago de 250. | El saldo pendiente sigue en 500. Quedan 200 disponibles para autorizar y se rechaza el nuevo pago por 250. |
| Repetición de la confirmación del pago de 400. | Un solo efecto de 400 sobre el saldo. |
| Se revierte íntegramente el pago de 400 tras aplicar el crédito de 100. | Saldo de 900 MXN. El pago y su reversión se conservan. |
| Dos créditos o pagos compiten por el mismo saldo restante. | La segunda operación revalida el saldo y los compromisos después de la primera. |
| Se captura una nota de crédito mayor al saldo disponible. | Queda en revisión. La obligación conserva su saldo y el documento correctivo queda identificado. |

## Correcciones de cantidad e historial de B20

Se propone registrar **un acto por fila en B20**. Una aplicación indica qué cantidad de B18 se concilia contra B17. Una reversión total referencia una aplicación anterior y libera exactamente su cantidad. Ambos actos se conservan. Para corregir solo una parte, se revierte la aplicación completa y, si procede, se registra una nueva por la cantidad que permanece válida. La rectificación y la reaplicación que correspondan se confirman juntas para evitar que otro proceso use las unidades durante el cambio.

| Acto | Datos almacenados | Efecto |
|---|---|---|
| Aplicación | Referencia estable, instante, autor, FKs a B18 y B17 y cantidad positiva. | Consume capacidad de la línea facturada y de la recepción aceptada. |
| Reversión | Referencia estable, instante, autor, motivo y FK a la aplicación original B20. | Recupera la línea, la recepción y la cantidad a partir de la aplicación. Libera su capacidad una vez. |

Una línea B18 y una recepción B17 pueden participar en 0..N aplicaciones. Una aplicación puede tener 0..1 reversiones. Se propone PK `id_acto_conciliacion`, UNIQUE sobre la referencia estable de cada acto en SIGED y UNIQUE sobre la FK a la aplicación original cuando exista. El par B18–B17 puede repetirse si representa actos distintos. Un CHECK diferencia las referencias exigidas para aplicación y reversión. Se verifica además que la fila referenciada sea una aplicación confirmada. Una repetición con igual referencia y contenido recupera el resultado anterior. Reutilizar la referencia con otros datos se rechaza.

Para calcular cantidades vigentes, se suman las aplicaciones confirmadas que carecen de reversión. Los límites se validan por renglón facturado B18 y recepción B17. Las operaciones se coordinan por factura, sus renglones y las recepciones afectadas, con un orden común para aplicación, reversión y liberación. El mecanismo final debe incluir la coordinación con pagos y créditos cuando exista C27.

### Antes y después de reconocer C27

- **Antes de liberar la factura.** Una corrección autorizada puede revertir aplicaciones y volver a conciliar la cantidad válida. Si se sustituye la factura entera, las aplicaciones de la original se revierten al cerrar su conciliación. Las cantidades así liberadas pueden conciliarse con el documento corregido si lo respaldan las recepciones.
- **Después de reconocer C27.** Se preservan la factura liberada y la obligación original. Se propone que una corrección de cantidad tenga un documento correctivo autorizado. Su aplicación monetaria y las reversiones o reaplicaciones de cantidad que correspondan deben validarse de manera coordinada. Si el documento correctivo queda en revisión por superar el saldo disponible o falta definir su tratamiento, la cantidad permanece comprometida. Una corrección documental por sí sola carece de efecto sobre lo que ingresó físicamente al almacén.

| Escenario | Resultado esperado |
|---|---|
| Una recepción de seis se concilia con una factura por seis. Antes de liberar, la cantidad correcta baja a cuatro. | Se conserva la aplicación de seis, se registra su reversión y se aplican cuatro al documento válido. Quedan dos unidades elegibles. |
| Se reenvía la orden de revertir la misma aplicación. | El historial contiene una sola reversión y la capacidad se libera una sola vez. |
| Dos usuarios intentan reasignar las mismas dos unidades liberadas. | Solo se confirman aplicaciones que quepan en el remanente elegible. |
| Después de reconocer C27 llega una nota solo por diferencia de precio. | Se evalúa el efecto monetario. Las cantidades conciliadas permanecen vigentes. |
| Una corrección de cantidad posterior al reconocimiento sigue en revisión. | Se conserva el saldo y la cantidad aplicada hasta resolver la corrección. |

## Nota de crédito por cantidad después de reconocer C27

Se propone que la nota de crédito simulada B19 identifique una única factura original liberada y, a través de ella, la obligación C27. Para un crédito por cantidad, cada renglón correctivo B18 referencia el renglón B18 facturado que corrige y especifica cuántas unidades reduce. La línea original debe pertenecer a la factura que identifica la nota. Se preservan la factura, el reconocimiento y las recepciones originales.

| Tipo de corrección | Efecto propuesto |
|---|---|
| Diferencia de precio | Reduce el saldo de C27 al aplicar el crédito. Las cantidades de B20 permanecen vigentes. |
| Reducción de cantidad | Reduce el saldo de C27 y libera las unidades identificadas mediante reversiones y reaplicaciones B20. |
| Devolución física | Requiere su propio flujo de inventario. Antes de liberar unidades para una factura posterior, se verifica si la recepción original aún es elegible bajo la regla de devolución. |

### Confirmación coordinada

1. Registrar la nota y sus renglones sin afectar el saldo. Identificar las aplicaciones B20 que respalden las unidades a corregir. Si la factura se aplicó a varias recepciones, la corrección debe señalar cuáles se ajustan. Se propone conservar en B20 una FK opcional a la línea correctiva B18 para vincular los actos de reversión y reaplicación que pertenezcan a esa corrección.
2. Coordinar la confirmación con las aplicaciones y la cuenta por pagar. Las operaciones que tocan ambos tramos adquieren los recursos en el mismo orden: documentos y renglones, recepciones afectadas y obligación. En cada grupo se recorren identificadores en orden estable. Pagos y créditos que afecten solo el saldo se coordinan por C27.
3. Verificar que la nota no esté aplicada, que el importe se ajuste al saldo disponible después de los compromisos de pago y que cada reducción de cantidad quepa en las aplicaciones vigentes del renglón original. Las reversiones y reaplicaciones deben liberar exactamente la cantidad de la nota, por renglón original. Finanzas valida moneda, importes e impuestos del documento correctivo según la política que se apruebe.
4. Registrar en una transacción la reversión de cada aplicación elegida y la reaplicación de su fracción válida, cuando exista. Marcar la nota como aplicada una sola vez. Si algo falla, se mantienen tanto el saldo como las cantidades previas. Una repetición para la misma nota aplicada devuelve el resultado registrado.

La cantidad exigible para conciliar un renglón facturado se obtiene de su cantidad original menos los créditos por cantidad ya aplicados. La confirmación de una corrección compara el nuevo total de aplicaciones con esa cantidad efectiva, sin reducir la recepción B17. Así, el crédito que rebaja de seis a cuatro unidades pide liberar exactamente dos. Una redistribución entre recepciones por sí sola no autoriza conciliar más de cuatro en ese renglón corregido.

### Controles y escenarios

| Escenario | Resultado esperado |
|---|---|
| Importe original de 600 MXN por seis unidades de 100. Una nota autorizada reduce dos unidades por 200 MXN. | Con saldo disponible suficiente, se confirma el crédito y se liberan dos unidades. Quedan cuatro aplicadas y un saldo de 400 MXN si no hay pagos ni otros créditos. |
| Las seis unidades se aplicaron a dos recepciones y la nota solo corrige la segunda. | Se corrigen las aplicaciones de esa recepción. La primera conserva su historial y su cantidad vigente. |
| Quedan 150 MXN disponibles y el crédito es de 200 MXN. | La nota queda en revisión en el alcance inicial. El saldo y la conciliación permanecen como estaban. |
| Se repite la confirmación o falla antes de terminar. | Una repetición devuelve el resultado previo. Si la transacción falló, el crédito y las reversiones quedan sin aplicar. |
| Se registra un crédito por precio en una factura ya liberada. | Se reduce el saldo si procede. Las cantidades en B20 se conservan. |

**Decisiones de alcance pendientes.** La nota identifica una sola obligación de origen. Las secciones siguientes proponen cómo tratar la devolución física y el crédito excedente. La reversión posterior del crédito y la validación de las reglas monetarias siguen pendientes.

## Devolución física al proveedor

**B45** identifica la devolución y el proveedor. **B46** registra la cantidad que se devuelve contra una partida de recepción B17. Una partida aceptada puede originar varias devoluciones parciales. Para el alcance inicial se propone tramitar en este flujo mercancía previamente aceptada. La mercancía rechazada que nunca ingresó al saldo disponible conserva su tratamiento de custodia y salida física por definir.

| Acto | Efecto propuesto |
|---|---|
| Confirmar devolución física | B26–B27 registran la salida y vinculan los tramos con B46. La posición debe contener el SKU y, si aplica, el lote correspondiente. Se valida tanto el saldo de la posición como lo aceptado en B17 menos las devoluciones confirmadas. |
| Revisar la elegibilidad para conciliar | Para nuevas aplicaciones, el cupo de B17 es el mayor entre cero y la cantidad aceptada menos las devoluciones físicas confirmadas y las aplicaciones B20 vigentes. Se coordina por B17 con nuevas conciliaciones. |
| Resolver unidades devueltas que ya se habían facturado | Si las aplicaciones vigentes superan la cantidad neta elegible, se conserva esa diferencia como pendiente de corrección. El retorno físico se confirma por su propio hecho. La corrección financiera espera el documento del proveedor y preserva las aplicaciones históricas. |
| Aplicar la corrección | La nota de crédito y las reversiones B20 identifican las líneas facturadas afectadas. Se comprueba que la misma devolución o fracción no respalde dos reducciones. Queda pendiente definir el vínculo B18–B46 si una línea de crédito admite varias devoluciones. |

**Ejemplo.** B17 registra seis unidades aceptadas y B20 tiene seis conciliadas. Se devuelven dos en B46. Inventario registra la salida de dos y Finanzas conserva una diferencia de dos por corregir. Cuando se aplica el crédito correspondiente, quedan cuatro conciliadas sobre cuatro unidades netas elegibles. La reversión no vuelve a poner las dos unidades devueltas a disposición de otra factura.

## Crédito que supera el saldo por pagar

Esta es una ampliación propuesta al alcance inicial, en el que el crédito excedente quedaba en revisión. Si la nota de crédito está validada y existe un derecho de recuperación frente al proveedor, se propone aplicar hasta el saldo de C27 y reconocer el excedente como un derecho por cobrar en **C28**. No se presupone que el proveedor ya haya reembolsado el dinero. La compensación con otras facturas queda para revisión.

1. Coordinar la nota con la obligación C27 y, si afecta cantidades, con las aplicaciones B20. Si hay un pago en curso que puede cambiar el saldo, dejar la nota pendiente hasta conciliar ese pago. Si el proveedor aún no reconoce el derecho de recuperación, dejar el caso en revisión.
2. Calcular el tramo que reduce C27 como el menor entre el importe validado de la nota y el saldo pendiente. El excedente es la diferencia. Si C27 ya estaba liquidada, todo el importe validado es excedente.
3. Confirmar en una transacción el resultado de la nota, las correcciones de B20 que correspondan y el reconocimiento C28 si existe excedente. Se propone una FK explícita de C28 a la nota B19, obligatoria y única para el derecho original de este subtipo. El importe original de C28 es el excedente fijado al aplicar la nota. La parte de la nota que redujo C27 se puede reconstruir desde el total validado menos el importe original de C28. Mantener esos importes históricos al registrar cobros o ajustes posteriores.
4. Evitar que C27 quede con saldo negativo. La repetición de una confirmación aplicada devuelve su resultado previo. El cobro de C28, su aplicación a otras obligaciones y la reversión de una nota se modelarán como actos posteriores.

| Escenario | Resultado esperado de la revisión |
|---|---|
| C27 debe 150 MXN y la nota validada es por 200 MXN con derecho de recuperación confirmado. | C27 queda en cero. C28 reconoce 50 MXN, vinculados a la nota B19. |
| C27 está liquidada y llega una nota validada de 200 MXN. | Si existe el derecho de recuperación, C28 reconoce 200 MXN. |
| Se vuelve a confirmar la nota que generó un derecho de 50 MXN. | Se conserva un solo reconocimiento original en C28. |
| Existe un pago simulado en curso. | La nota espera la conciliación del pago antes de fijar la distribución. |

## Vínculo entre la devolución y el renglón de crédito

Para el alcance inicial se propone que cada renglón de crédito por devolución física B18 tenga una FK a **un detalle de devolución B46**. Un B46 puede respaldar varios renglones correctivos si se acredita en partes. Cada renglón conserva también su referencia al renglón facturado original. B46 explica qué mercancía salió y la partida original B18 identifica qué cobro se corrige.

Al aplicar el crédito, se verifica que B46 esté confirmado, corresponda al mismo proveedor y que su recepción B17 coincida con la aplicación B20 afectada. La variante debe coincidir con la partida facturada. La suma acreditada por B46 no supera lo devuelto y la suma corregida por línea facturada respeta lo facturado. Las operaciones se coordinan sobre B46, los renglones de factura, las recepciones, B20 y el saldo financiero. El orden de adquisición de recursos se debe conciliar con el definido para las demás confirmaciones.

Una devolución confirmada de dos unidades puede respaldar dos créditos de una unidad. Un tercer crédito sobre ese detalle se rechaza. Si el proveedor agrupa varios B46 en un mismo renglón, la aplicación queda pendiente hasta definir una asignación con cantidades o una desagregación trazable al documento original. La propuesta reutiliza las tablas del inventario vigente.

## Cobro del excedente registrado en C28

Se propone usar **C26, movimientos bancarios simulados**, para registrar un cobro de proveedor vinculado mediante FK a un solo derecho C28. El derecho admite 0..N cobros parciales. Cada cobro identifica la cuenta C25 y una referencia estable. Una reversión confirmada referencia el cobro original y, para este alcance, lo revierte íntegramente una sola vez. C28 se obtiene desde el cobro original para esa ruta.

**Saldo por cobrar = excedente reconocido − cobros confirmados netos de reversiones.**

El excedente original se conserva en C28. Los cobros en curso se muestran por separado y se consideran al validar nuevas solicitudes para que lo confirmado y lo que aún puede confirmarse quepan en el saldo. La operación se coordina por C28. Repetir la confirmación bancaria mantiene un solo efecto. El cobro conserva el historial de C27, que ya refleja la parte de la nota aplicada a la deuda. Compensar el excedente contra otra factura queda como acto pendiente de diseño.

| Escenario | Resultado esperado |
|---|---|
| C28 reconoce 50 MXN y se confirma un cobro de 30 MXN. | Quedan 20 MXN por cobrar. |
| Se repite la confirmación del cobro de 30 MXN. | Se conserva un solo cobro y siguen pendientes 20 MXN. |
| Se revierte el cobro de 30 MXN. | El saldo vuelve a 50 MXN y los dos actos quedan vinculados. |
| Dos créditos intentan usar la misma última unidad devuelta. | Solo uno confirma la aplicación. |

Revisión documental con cifras ficticias. Las propuestas de un B46 por renglón correctivo, un C28 por cobro y reversión total quedan pendientes de validación. Las pruebas en ambos gestores siguen pendientes.

La [regla de identificación y vencimiento](REVISION-NORMALIZACION-FINANZAS.md#reglas-consolidadas-en-el-borrador) precisa la identidad de B19, la referencia interna de cada C26 y la fecha pactada que C27 obtiene de B19.

La [revisión de normalización financiera](REVISION-NORMALIZACION-FINANZAS.md) distingue las candidatas y los datos almacenados o derivados para B19, B20 y C26–C28.
