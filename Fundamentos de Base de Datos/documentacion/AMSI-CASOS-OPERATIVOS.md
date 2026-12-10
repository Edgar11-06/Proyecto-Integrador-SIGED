# AMSI — Casos operativos de Comercio, Logística y Administración

Fichas de diseño para revisión. Los IDs remiten al [inventario maestro](TABLAS.md). Las reglas específicas de autorización, contabilización y cierre se proponen y quedan sujetas a aprobación.

## CU-08 — Venta en caja

**Objetivo y actores.** El cajero cobra una venta en una terminal. El cliente presenta los artículos y el supervisor interviene en excepciones y cortes según los permisos acordados. Responsable de módulo asignado: integrante 1, con cruce a inventario del integrante 2. Referencia: RF-09, RN-04 a RN-07.

**Precondiciones.** Terminal A21 habilitada, sesión A22 abierta para la operación, roles vigentes y mercancía identificable por variante A12. Se admite una venta física anónima conforme al alcance documentado.

**Flujo principal.**

1. El cajero abre una sesión A22 en una terminal A21 y registra el fondo inicial según el procedimiento de caja.
2. Registra artículos y cantidades. SIGED obtiene el precio aplicable y fija en A24 los importes de la operación, con al menos una partida para confirmar A23.
3. SIGED comprueba disponibilidad. El cajero registra uno o varios pagos A25 con los medios A26 y solicita la confirmación.
4. SIGED valida que las aplicaciones de pago cubran el total y que la sesión siga abierta. Registra la venta, sus partidas, la salida B26–B27 y los efectos de caja que correspondan. El pago en efectivo se considera al conciliar la caja. Si también se representa como movimiento, se debe evitar contarlo dos veces.
5. SIGED deja disponible el comprobante simulado A29 y registra el cambio de estado en A30. Al terminar la operación de la caja, el cajero presenta un corte A28 que compara el efectivo contado con el esperado y conserva las diferencias para revisión.

**Flujos alternos.** Si falta stock, se corrige la cantidad antes de confirmar. Si un pago se rechaza, se permite corregir la forma de pago o cancelar según el estado de los demás pagos. Si un medio simulado ya confirmó un cobro y la venta no se puede cerrar, ese cobro se conserva para conciliar o restituir. Si se repite una confirmación con la misma referencia, se devuelve el resultado previo. Un cierre concurrente de sesión debe coordinarse con las ventas pendientes.

**Poscondiciones y verificación.** La venta confirmada conserva sus partidas, las aplicaciones de pago y la salida de inventario. Una venta de 1,000 con aplicaciones de 600 y 400 puede confirmarse si las dos son válidas. Repetir la confirmación conserva una sola salida y un solo resultado comercial. Las entradas y retiros de caja A27 deben estar respaldados por su motivo y sesión.

## CU-12 — Aprobación y emisión de una compra

**Objetivo y actores.** El solicitante pide mercancía, Compras prepara la orden y un aprobador autorizado decide su emisión. Finanzas puede conciliar la factura después de la recepción. Responsable de módulo asignado: integrante 2. Referencia: RF-13 y [CU-02](CASO-RECEPCION-PARCIAL.md).

**Precondiciones.** Existe un solicitante autorizado, una variante válida y un proveedor que puede surtir las partidas de la orden. Los umbrales, responsables y niveles de aprobación quedan por acordar.

**Flujo principal.**

1. El solicitante registra B11 y sus partidas B12 con cantidades requeridas.
2. Compras prepara B13 y sus partidas B14, identifica el proveedor y documenta las condiciones acordadas. Registra las partidas de solicitud que originaron la compra cuando corresponda.
3. El aprobador revisa proveedor, cantidades e importe y registra la decisión en B15. SIGED comprueba que la decisión cubra la versión de la orden sometida a revisión.
4. Compras emite la orden aprobada. La recepción posterior sigue CU-02. Finanzas registra B19 y usa B20 para rastrear qué se concilia contra la compra. La granularidad de esa conciliación queda abierta.

**Flujos alternos.** Una orden rechazada vuelve a revisión con su motivo. Si cambian datos que afectan la decisión, como proveedor, cantidades o importe, la propuesta exige una nueva aprobación y conserva el historial previo. Una orden pendiente o rechazada queda fuera de emisión. Si existe una factura que no coincide con las cantidades o importes aceptados, la diferencia queda pendiente de resolución.

**Poscondiciones y verificación.** Una orden emitida conserva la decisión que autorizó sus condiciones. Modificar una cantidad después de aprobar debe invalidar su elegibilidad para emisión hasta que se revise de nuevo. Se validarán la relación entre B15 y C43–C44 y si una partida B12 puede dividirse entre varias B14 o si una partida de orden puede consolidar solicitudes.

## CU-20 — Registro y contabilización de una póliza

**Objetivo y actores.** Contabilidad registra una póliza, revisa sus movimientos y confirma su contabilización. Se propone autorización adicional cuando corresponda al control interno. Responsable de módulo asignado: integrante 3. Referencia: RF-21 y RN-18.

**Precondiciones.** Existe un período contable C24 abierto, cuentas C21 habilitadas para registrar operaciones y un usuario autorizado. Si el registro nace de una venta, compra u otro hecho de SIGED, la fuente debe quedar identificada de forma verificable.

**Flujo principal.**

1. Contabilidad prepara la cabecera C22 e identifica período, fecha, concepto y origen.
2. Registra en C23 los cargos y abonos por cuenta. Cada movimiento propone un importe positivo en un solo lado, con un criterio de moneda y precisión acordado.
3. Al contabilizar, SIGED comprueba el período y las cuentas aplicables, revisa el vínculo con el origen y compara la suma de cargos con la de abonos. La propuesta requiere al menos dos movimientos y coincidencia exacta en la precisión contable acordada.
4. SIGED confirma la póliza y registra quién y cuándo realizó la operación. Si se requiere corregir un asiento contabilizado, se propone una póliza de reversión vinculada al original.

**Flujos alternos.** Una póliza desbalanceada permanece en borrador y muestra la diferencia. Si el período se cerró durante la revisión, se detiene la contabilización. Una confirmación repetida devuelve el resultado ya registrado. La regla de unicidad por hecho de origen debe acordarse por proceso porque un hecho puede generar actos contables legítimos distintos.

**Poscondiciones y verificación.** Una póliza contabilizada tiene cargos iguales a abonos, está vinculada a un período y conserva su procedencia. Un cargo de 1,000 y abonos de 600 y 400 satisfacen el balance. Con un abono total de 999.99, no se contabiliza. Queda pendiente definir cuáles vínculos con C26–C28 pertenecen al subflujo contable y cuáles necesitan su propia ficha.

## Cruces que pasan al diseño relacional

| Caso | Regla que debe sostener el modelo |
|---|---|
| CU-08 | Confirmar con sesión abierta, validar pagos y existencias en concurrencia, y rastrear la salida por partida A24 sin duplicar su efecto al repetir la solicitud. |
| CU-12 | Rastrear la aprobación a las condiciones revisadas y vincular solicitudes, órdenes, recepciones y facturas con su granularidad acordada. |
| CU-20 | Garantizar el balance completo al contabilizar, coordinarlo con el cierre del período y preservar el vínculo con la operación que originó la póliza. |

Las fichas especifican los procesos principales de RF-09, RF-13 y RF-21. Quedan por detallar los subflujos de conciliación de facturas, movimientos bancarios, cuentas por pagar y cobrar, y presupuestos. Las verificaciones de este documento son criterios de aceptación de diseño.

Las claves, relaciones y restricciones propuestas para estos tres cruces se desarrollan en el [borrador relacional](DISENO-RELACIONAL-OPERATIVO.md).

El [diseño de corrección de una orden emitida](DISENO-ORDEN-EMITIDA.md) amplía CU-12 con la sustitución del remanente y su coordinación con CU-02.

La [revisión integrada de compras](REVISION-INTEGRADA-COMPRAS.md) conecta CU-12 con la recepción, la conciliación y el pago o cobro. Reúne los criterios de cierre del diseño.
